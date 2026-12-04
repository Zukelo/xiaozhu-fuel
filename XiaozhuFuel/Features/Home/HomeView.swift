//  HomeView.swift
//  小诸油耗
//
//  作者：吊儿郎当
//  职责：展示最近一次油耗，以及按全部、月、年或自定义日期汇总的统计。

import SwiftUI
import XiaozhuFuelDomain

struct HomeView: View {
    @Environment(FuelLogStore.self) private var store
    @State private var period = PeriodChoice.all
    @State private var monthDate = Date()
    @State private var year = Calendar.current.component(.year, from: Date())
    @State private var customStart = Calendar.current.date(byAdding: .month, value: -1, to: Date()) ?? Date()
    @State private var customEnd = Date()
    @State private var showingEditor = false
    @State private var showingVehicleEditor = false

    var body: some View {
        NavigationStack {
            Group {
                if store.vehicles.isEmpty {
                    ContentUnavailableView {
                        Label("还没有车辆", systemImage: "car")
                    } description: {
                        Text("先添加车辆，再开始记加油。")
                    } actions: {
                        Button("添加车辆") { showingVehicleEditor = true }
                            .buttonStyle(.borderedProminent)
                    }
                } else {
                    dashboard
                }
            }
            .navigationTitle("小诸油耗")
            .sheet(isPresented: $showingEditor) {
                if let vehicle = store.selectedVehicle {
                    RecordEditorView(vehicleID: vehicle.id, existing: nil)
                }
            }
            .sheet(isPresented: $showingVehicleEditor) {
                VehicleEditorView(existing: nil)
            }
        }
    }

    private var dashboard: some View {
        let vehicle = store.selectedVehicle
        let vehicleRecords = vehicle.map { store.records(for: $0.id) } ?? []
        let stats = makeStats(records: vehicleRecords, scope: currentScope, calendar: .current)
        let intervals = makeIntervals(from: vehicleRecords)
        return List {
            if vehicle != nil {
                Section {
                    Picker("车辆", selection: vehicleBinding) {
                        ForEach(store.vehicles) { item in
                            Text(item.name).tag(item.id)
                        }
                    }
                    .pickerStyle(.menu)
                }
            }
            Section {
                recentBlock(stats.latestInterval)
            }
            Section {
                periodControls
                statRow("平均油耗", value: stats.averageLitersPer100km.map { "\(consumptionText($0)) L/100km" } ?? "加满两次后计算", caption: "全部有效区间的总油量 / 总里程")
                statRow("油费", value: "\(yuanText(stats.totalCostYuan)) 元", caption: periodCaption)
                statRow("每公里成本", value: stats.costPerKm.map { "\(yuanText($0)) 元" } ?? "金额不完整", caption: "只统计金额完整的区间")
                statRow("加油次数", value: "\(stats.recordCount)", caption: stats.missingCostCount > 0 ? "有 \(stats.missingCostCount) 笔未填金额" : "按加油日期计入")
            }
            Section {
                Button("记一笔") { showingEditor = true }
                    .frame(maxWidth: .infinity, alignment: .center)
            }
            Section("最近记录") {
                if vehicleRecords.isEmpty {
                    Text("还没有加油记录")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(vehicleRecords.prefix(3)) { record in
                        RecordRow(record: record, status: recentStatus(record, intervals: intervals))
                    }
                }
            }
        }
    }

    private func recentBlock(_ interval: FuelInterval?) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("最近油耗")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            if let interval {
                Text("\(consumptionText(interval.litersPer100km)) L/100km")
                    .font(.system(size: 36, weight: .semibold, design: .rounded))
                Text("加满到加满 · \(distanceText(interval.distanceKm)) km")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } else {
                Text("加满两次后计算")
                    .font(.title3)
            }
        }
        .padding(.vertical, 6)
    }

    @ViewBuilder
    private var periodControls: some View {
        Picker("统计范围", selection: $period) {
            ForEach(PeriodChoice.allCases) { choice in
                Text(choice.title).tag(choice)
            }
        }
        .pickerStyle(.segmented)
        switch period {
        case .all:
            EmptyView()
        case .month:
            DatePicker("月份", selection: $monthDate, displayedComponents: [.date])
        case .year:
            Stepper("年份 \(year)", value: $year, in: 1990...2100)
        case .custom:
            DatePicker("开始", selection: $customStart, displayedComponents: [.date])
            DatePicker("结束", selection: $customEnd, displayedComponents: [.date])
        }
    }

    private func statRow(_ title: String, value: String, caption: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.subheadline).foregroundStyle(.secondary)
            Text(value).font(.title3.weight(.semibold))
            Text(caption).font(.footnote).foregroundStyle(.secondary)
        }
        .padding(.vertical, 2)
    }

    private var currentScope: StatsScope {
        let calendar = Calendar.current
        switch period {
        case .all:
            return .all
        case .month:
            let parts = calendar.dateComponents([.year, .month], from: monthDate)
            return .month(year: parts.year ?? year, month: parts.month ?? 1)
        case .year:
            return .year(year)
        case .custom:
            return .custom(start: customStart, end: customEnd)
        }
    }

    private var periodCaption: String {
        switch period {
        case .all: return "按加油日期汇总全部记录"
        case .month: return "按加油日期汇总该月"
        case .year: return "按加油日期汇总该年"
        case .custom: return "按加油日期汇总所选日期"
        }
    }

    private func recentStatus(_ record: FuelRecord, intervals: [FuelInterval]) -> String {
        guard record.isFull else { return "未加满" }
        guard let interval = intervals.first(where: { $0.closingRecordId == record.id }) else {
            return "等待下次加满"
        }
        return "\(consumptionText(interval.litersPer100km)) L/100km"
    }

    private var vehicleBinding: Binding<UUID> {
        Binding(
            get: { store.selectedVehicle?.id ?? UUID() },
            set: { store.selectedVehicleID = $0 }
        )
    }
}

private enum PeriodChoice: String, CaseIterable, Identifiable {
    case all, month, year, custom
    var id: String { rawValue }
    var title: String {
        switch self {
        case .all: return "全部"
        case .month: return "月"
        case .year: return "年"
        case .custom: return "自定义"
        }
    }
}
