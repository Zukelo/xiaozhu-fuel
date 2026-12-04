import Foundation
import XiaozhuFuelDomain

enum Fixture {
    static let vehicleA = UUID(uuidString: "AAAAAAAA-AAAA-AAAA-AAAA-AAAAAAAAAAAA")!
    static let vehicleB = UUID(uuidString: "BBBBBBBB-BBBB-BBBB-BBBB-BBBBBBBBBBBB")!

    static let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 8 * 3600)!
        return calendar
    }()

    static func decimal(_ text: String) -> Decimal {
        Decimal(string: text, locale: Locale(identifier: "en_US_POSIX"))!
    }

    static func day(_ text: String, hour: Int = 12) -> Date {
        let parts = text.split(separator: "-").map { Int($0)! }
        var components = DateComponents()
        components.calendar = calendar
        components.timeZone = calendar.timeZone
        components.year = parts[0]
        components.month = parts[1]
        components.day = parts[2]
        components.hour = hour
        return calendar.date(from: components)!
    }

    static func record(
        _ id: String,
        vehicle: UUID = vehicleA,
        day text: String,
        km: String,
        liters: String,
        cost: String? = nil,
        full: Bool,
        warning: Bool = false
    ) -> FuelRecord {
        FuelRecord(
            id: UUID(uuidString: id) ?? UUID(),
            vehicleId: vehicle,
            date: day(text),
            odometerKm: decimal(km),
            fuelLiters: decimal(liters),
            totalCostYuan: cost.map(decimal),
            isFull: full,
            fuelWarningLightOn: warning
        )
    }

    static func vehicle(
        _ name: String,
        id: UUID = vehicleA,
        tank: String? = nil,
        isDefault: Bool = false,
        createdAt: Date
    ) -> Vehicle {
        Vehicle(
            id: id,
            name: name,
            tankCapacityLiters: tank.map(decimal),
            isDefault: isDefault,
            createdAt: createdAt,
            updatedAt: createdAt
        )
    }
}
