//  GarageView.swift
//  小诸油耗
//
//  作者：吊儿郎当
//  职责：列出车辆，并进入新增、编辑、删除和默认车设置。

import SwiftUI
import XiaozhuFuelDomain

struct GarageView: View {
    @Environment(FuelLogStore.self) private var store
    @State private var editing: Vehicle?
    @State private var showingNew = false

    var body: some View {
        NavigationStack {
            Group {
                if store.vehicles.isEmpty {
                    ContentUnavailableView {
                        Label("还没有车辆", systemImage: "car")
                    } description: {
                        Text("添加第一辆车后，它会成为默认车辆。")
                    } actions: {
                        Button("添加车辆") { showingNew = true }
                            .buttonStyle(.borderedProminent)
                    }
                } else {
                    List {
                        ForEach(store.vehicles) { vehicle in
                            Button {
                                editing = vehicle
                            } label: {
                                VStack(alignment: .leading, spacing: 4) {
                                    HStack {
                                        Text(vehicle.name)
                                        if vehicle.isDefault {
                                            Text("默认")
                                                .font(.caption)
                                                .padding(.horizontal, 6)
                                                .padding(.vertical, 2)
                                                .background(FuelStyle.ink.opacity(0.12), in: Capsule())
                                        }
                                    }
                                    if let plate = vehicle.plateNumber {
                                        Text(plate).font(.subheadline).foregroundStyle(.secondary)
                                    }
                                }
                            }
                            .buttonStyle(.plain)
                        }
                        .onDelete { offsets in
                            for index in offsets {
                                store.deleteVehicle(id: store.vehicles[index].id)
                            }
                        }
                    }
                }
            }
            .navigationTitle("车辆")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingNew = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel("添加车辆")
                }
            }
            .sheet(isPresented: $showingNew) {
                VehicleEditorView(existing: nil)
            }
            .sheet(item: $editing) { vehicle in
                VehicleEditorView(existing: vehicle)
            }
        }
    }
}

struct VehicleEditorView: View {
    @Environment(FuelLogStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let existing: Vehicle?

    @State private var name = ""
    @State private var plate = ""
    @State private var fuelType: FuelType?
    @State private var tankText = ""
    @State private var isDefault = true
    @State private var alertText = ""
    @State private var showingAlert = false

    var body: some View {
        NavigationStack {
            Form {
                TextField("名称", text: $name)
                TextField("车牌", text: $plate)
                Picker("油品", selection: $fuelType) {
                    Text("不填").tag(FuelType?.none)
                    ForEach(FuelType.allCases, id: \.self) { type in
                        Text(type.title).tag(Optional(type))
                    }
                }
                TextField("油箱容量 L", text: $tankText)
                    .keyboardType(.decimalPad)
                Toggle("默认车辆", isOn: $isDefault)
            }
            .navigationTitle(existing == nil ? "添加车辆" : "编辑车辆")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存", action: save)
                }
            }
            .alert("还不能保存", isPresented: $showingAlert) {
                Button("知道了", role: .cancel) {}
            } message: {
                Text(alertText)
            }
            .onAppear {
                guard let existing else {
                    isDefault = store.vehicles.isEmpty
                    return
                }
                name = existing.name
                plate = existing.plateNumber ?? ""
                fuelType = existing.fuelType
                tankText = existing.tankCapacityLiters.map { NSDecimalNumber(decimal: $0).stringValue } ?? ""
                isDefault = existing.isDefault
            }
        }
    }

    private func save() {
        let now = Date()
        let vehicle = Vehicle(
            id: existing?.id ?? UUID(),
            name: name,
            plateNumber: plate,
            fuelType: fuelType,
            tankCapacityLiters: parse(tankText),
            isDefault: isDefault,
            createdAt: existing?.createdAt ?? now,
            updatedAt: now
        )
        let outcome = store.save(vehicle: vehicle)
        if outcome.isRejected {
            alertText = outcome.rejections.joined(separator: "\n")
            showingAlert = true
        } else {
            dismiss()
        }
    }

    private func parse(_ text: String) -> Decimal? {
        let trimmed = text.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return nil }
        let normalized = trimmed.replacingOccurrences(of: "，", with: ".").replacingOccurrences(of: ",", with: ".")
        return Decimal(string: normalized, locale: Locale(identifier: "en_US_POSIX"))
    }
}
