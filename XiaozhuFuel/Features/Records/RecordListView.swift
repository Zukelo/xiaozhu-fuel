//  RecordListView.swift
//  小诸油耗
//
//  作者：吊儿郎当
//  职责：按日期倒序展示当前车辆的加油记录，并进入编辑。

import SwiftUI
import XiaozhuFuelDomain

struct RecordListView: View {
    @Environment(FuelLogStore.self) private var store
    @State private var editing: FuelRecord?
    @State private var showingNew = false

    var body: some View {
        NavigationStack {
            Group {
                if store.selectedVehicle == nil {
                    ContentUnavailableView("先添加车辆", systemImage: "car", description: Text("有车辆之后才能记加油。"))
                } else if listed.isEmpty {
                    ContentUnavailableView("还没有加油记录", systemImage: "fuelpump", description: Text("记下一笔加油后，这里会按时间排列。"))
                } else {
                    let rows = listed
                    let intervals = makeIntervals(from: rows)
                    List {
                        ForEach(rows) { record in
                            Button {
                                editing = record
                            } label: {
                                RecordRow(record: record, status: status(for: record, intervals: intervals))
                            }
                            .buttonStyle(.plain)
                        }
                        .onDelete { offsets in
                            offsets.map { rows[$0].id }.forEach(store.deleteRecord)
                        }
                    }
                }
            }
            .navigationTitle("记录")
            .toolbar {
                if store.selectedVehicle != nil {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            showingNew = true
                        } label: {
                            Image(systemName: "plus")
                        }
                        .accessibilityLabel("记一笔")
                    }
                }
            }
            .sheet(isPresented: $showingNew) {
                if let vehicle = store.selectedVehicle {
                    RecordEditorView(vehicleID: vehicle.id, existing: nil)
                }
            }
            .sheet(item: $editing) { record in
                RecordEditorView(vehicleID: record.vehicleId, existing: record)
            }
        }
    }

    private var listed: [FuelRecord] {
        guard let vehicle = store.selectedVehicle else { return [] }
        return store.records(for: vehicle.id)
    }

    /// 列表状态用同一次扫描的区间，不在每一行里重新计算。
    private func status(for record: FuelRecord, intervals: [FuelInterval]) -> String {
        guard record.isFull else { return "未加满" }
        guard let interval = intervals.first(where: { $0.closingRecordId == record.id }) else {
            return "等待下次加满"
        }
        return "\(consumptionText(interval.litersPer100km)) L/100km"
    }
}

struct RecordRow: View {
    let record: FuelRecord
    let status: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(record.date.formatted(date: .abbreviated, time: .omitted))
                Spacer()
                Text("\(distanceText(record.odometerKm)) km")
                    .foregroundStyle(.secondary)
            }
            HStack {
                Text("\(formatScaled(record.fuelLiters, fractionDigits: 2)) L")
                if let cost = record.totalCostYuan {
                    Text("· \(yuanText(cost)) 元")
                }
                Spacer()
                Text(status)
                    .foregroundStyle(.secondary)
            }
            if record.fuelWarningLightOn {
                Text("油量警告灯亮")
                    .font(.footnote)
                    .foregroundStyle(.orange)
            }
        }
        .padding(.vertical, 2)
    }
}
