//  XiaozhuFuelApp.swift
//  小诸油耗
//
//  作者：吊儿郎当
//  职责：创建本地数据库并挂上三个主页面。

import SwiftData
import SwiftUI

@main
struct XiaozhuFuelApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
        }
        .modelContainer(for: [VehicleEntity.self, FuelEntryEntity.self])
    }
}
