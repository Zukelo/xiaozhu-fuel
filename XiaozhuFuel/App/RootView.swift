//  RootView.swift
//  小诸油耗
//
//  作者：吊儿郎当
//  职责：在数据库可用后显示首页、记录和车辆。

import SwiftData
import SwiftUI

struct RootView: View {
    @Environment(\.modelContext) private var context
    @State private var store: FuelLogStore?

    var body: some View {
        Group {
            if let store {
                MainTabView()
                    .environment(store)
            } else {
                ProgressView("正在打开记录")
            }
        }
        .tint(FuelStyle.ink)
        .task {
            if store == nil {
                store = FuelLogStore(context: context)
            }
        }
    }
}

private struct MainTabView: View {
    var body: some View {
        TabView {
            HomeView()
                .tabItem { Label("首页", systemImage: "gauge") }
            RecordListView()
                .tabItem { Label("记录", systemImage: "list.bullet") }
            GarageView()
                .tabItem { Label("车辆", systemImage: "car") }
        }
    }
}
