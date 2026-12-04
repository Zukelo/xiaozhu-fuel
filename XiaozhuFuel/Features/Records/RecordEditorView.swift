//  RecordEditorView.swift
//  小诸油耗
//
//  作者：吊儿郎当
//  职责：收集一次加油的时间、里程、金额、油量、单价、加满状态和油量警告灯。

import SwiftUI
import XiaozhuFuelDomain

struct RecordEditorView: View {
    @Environment(FuelLogStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    let vehicleID: UUID
    let existing: FuelRecord?

    @State private var date = Date()
    @State private var odometerText = ""
    @State private var volumeText = ""
    @State private var unitText = ""
    @State private var totalText = ""
    @State private var unitTouched = false
    @State private var totalTouched = false
    @State private var isFull = true
    @State private var warningLight = false
    @State private var fuelType: FuelType?
    @State private var station = ""
    @State private var note = ""
    @State private var alertText = ""
    @State private var showingRejection = false
    @State private var showingWarning = false

    var body: some View {
        NavigationStack {
            Form {
                DatePicker("加油时间", selection: $date)
                decimalField("当前总里程 km", text: $odometerText)
                decimalField("加油量 L", text: volumeBinding)
                decimalField("单价 元/L", text: unitBinding)
                decimalField("总价 元", text: totalBinding)
                Toggle("加满", isOn: $isFull)
                Toggle("油量警告灯", isOn: $warningLight)
                Picker("油品", selection: $fuelType) {
                    Text("不填").tag(FuelType?.none)
                    ForEach(FuelType.allCases, id: \.self) { type in
                        Text(type.title).tag(Optional(type))
                    }
                }
                TextField("加油站", text: $station)
                TextField("备注", text: $note, axis: .vertical)
            }
            .navigationTitle(existing == nil ? "记一笔" : "编辑记录")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") { save() }
                }
            }
            .alert("还不能保存", isPresented: $showingRejection) {
                Button("知道了", role: .cancel) {}
            } message: {
                Text(alertText)
            }
            .alert("已保存", isPresented: $showingWarning) {
                Button("好") { dismiss() }
            } message: {
                Text(alertText)
            }
            .onAppear(perform: loadExisting)
        }
    }

    private var volumeBinding: Binding<String> {
        Binding(get: { volumeText }, set: { volumeText = $0; rebalancePrices(changed: .volume) })
    }

    private var unitBinding: Binding<String> {
        Binding(get: { unitText }, set: { unitText = $0; unitTouched = true; rebalancePrices(changed: .unit) })
    }

    private var totalBinding: Binding<String> {
        Binding(get: { totalText }, set: { totalText = $0; totalTouched = true; rebalancePrices(changed: .total) })
    }

    private func decimalField(_ title: String, text: Binding<String>) -> some View {
        TextField(title, text: text)
            .keyboardType(.decimalPad)
    }

    private func loadExisting() {
        guard let existing else { return }
        date = existing.date
        odometerText = plain(existing.odometerKm)
        volumeText = plain(existing.fuelLiters)
        unitText = existing.unitPriceYuan.map(plain) ?? ""
        totalText = existing.totalCostYuan.map(plain) ?? ""
        unitTouched = existing.unitPriceYuan != nil
        totalTouched = existing.totalCostYuan != nil
        isFull = existing.isFull
        warningLight = existing.fuelWarningLightOn
        fuelType = existing.fuelType
        station = existing.station ?? ""
        note = existing.note ?? ""
    }

    private func save() {
        let input = RecordInput(
            id: existing?.id,
            vehicleId: vehicleID,
            date: date,
            odometerKm: parse(odometerText),
            fuelLiters: parse(volumeText),
            unitPriceYuan: parse(unitText),
            totalCostYuan: parse(totalText),
            isFull: isFull,
            fuelWarningLightOn: warningLight,
            fuelType: fuelType,
            station: station,
            note: note
        )
        let outcome = store.save(input: input)
        if outcome.isRejected {
            alertText = outcome.rejections.joined(separator: "\n")
            showingRejection = true
            return
        }
        if outcome.warnings.isEmpty {
            dismiss()
        } else {
            alertText = outcome.warnings.joined(separator: "\n")
            showingWarning = true
        }
    }

    private enum PriceField { case volume, unit, total }

    private func rebalancePrices(changed: PriceField) {
        guard let volume = parse(volumeText), volume > 0 else { return }
        if changed == .unit, !totalTouched, let unit = parse(unitText) {
            totalText = plain(roundedDecimal(unit * volume, scale: 2))
        } else if changed == .total, !unitTouched, let total = parse(totalText) {
            unitText = plain(total / volume)
        } else if changed == .volume {
            if unitTouched, !totalTouched, let unit = parse(unitText) {
                totalText = plain(roundedDecimal(unit * volume, scale: 2))
            } else if totalTouched, !unitTouched, let total = parse(totalText) {
                unitText = plain(total / volume)
            }
        }
    }

    private func parse(_ text: String) -> Decimal? {
        let trimmed = text.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return nil }
        let normalized = trimmed.replacingOccurrences(of: "，", with: ".").replacingOccurrences(of: ",", with: ".")
        return Decimal(string: normalized, locale: Locale(identifier: "en_US_POSIX"))
    }

    private func plain(_ value: Decimal) -> String {
        NSDecimalNumber(decimal: value).stringValue
    }
}
