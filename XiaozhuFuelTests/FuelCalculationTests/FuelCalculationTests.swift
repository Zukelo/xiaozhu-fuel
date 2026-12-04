import XCTest
import XiaozhuFuelDomain

final class FuelCalculationTests: XCTestCase {
    func testTC01_firstRecordDoesNotCreateInterval() {
        let records = [Fixture.record("10000000-0000-0000-0000-000000000001", day: "2026-03-01", km: "10000", liters: "45", cost: "360", full: true)]
        XCTAssertEqual(makeIntervals(from: records).count, 0)
        let stats = makeStats(records: records, scope: .all, calendar: Fixture.calendar)
        XCTAssertNil(stats.latestInterval)
        XCTAssertNil(stats.averageLitersPer100km)
        XCTAssertEqual(stats.totalCostYuan, Fixture.decimal("360"))
    }

    func testTC02_twoFullFillsUseOnlyTheSecondVolume() {
        let records = [
            Fixture.record("10000000-0000-0000-0000-000000000001", day: "2026-03-01", km: "10000", liters: "45", cost: "360", full: true),
            Fixture.record("10000000-0000-0000-0000-000000000002", day: "2026-03-20", km: "10600", liters: "42", cost: "336", full: true, warning: true)
        ]
        let interval = makeIntervals(from: records)[0]
        XCTAssertEqual(interval.fuelLiters, Fixture.decimal("42"))
        XCTAssertEqual(interval.distanceKm, Fixture.decimal("600"))
        XCTAssertEqual(interval.litersPer100km, Fixture.decimal("7"))
        XCTAssertEqual(interval.costPerKm, Fixture.decimal("0.56"))
        XCTAssertEqual(formatScaled(interval.litersPer100km, fractionDigits: 2), "7.00")
        XCTAssertTrue(records[1].fuelWarningLightOn)
    }

    func testTC03_partialFillIsIncluded() {
        let records = [
            Fixture.record("10000000-0000-0000-0000-000000000001", day: "2026-03-01", km: "10000", liters: "40", cost: "320", full: true),
            Fixture.record("10000000-0000-0000-0000-000000000002", day: "2026-03-10", km: "10300", liters: "10", cost: "80", full: false),
            Fixture.record("10000000-0000-0000-0000-000000000003", day: "2026-03-20", km: "10600", liters: "35", cost: "280", full: true)
        ]
        let interval = makeIntervals(from: records)[0]
        XCTAssertEqual(interval.fuelLiters, Fixture.decimal("45"))
        XCTAssertEqual(interval.litersPer100km, Fixture.decimal("7.5"))
        XCTAssertEqual(interval.totalCostYuan, Fixture.decimal("360"))
        XCTAssertEqual(interval.costPerKm, Fixture.decimal("0.6"))
        XCTAssertEqual(formatScaled(interval.litersPer100km, fractionDigits: 2), "7.50")
        XCTAssertEqual(formatScaled(interval.costPerKm!, fractionDigits: 2), "0.60")
    }

    func testTC04_partialsAfterFullDoNotCloseInterval() {
        let records = [
            Fixture.record("10000000-0000-0000-0000-000000000001", day: "2026-03-01", km: "10000", liters: "40", cost: "320", full: true),
            Fixture.record("10000000-0000-0000-0000-000000000002", day: "2026-03-10", km: "10300", liters: "10", cost: "80", full: false),
            Fixture.record("10000000-0000-0000-0000-000000000003", day: "2026-03-16", km: "10450", liters: "8", cost: "64", full: false)
        ]
        XCTAssertTrue(makeIntervals(from: records).isEmpty)
        XCTAssertEqual(makeStats(records: records, scope: .all, calendar: Fixture.calendar).totalCostYuan, Fixture.decimal("464"))
    }

    func testTC05_fullWithoutOpeningFullDoesNotCount() {
        let records = [
            Fixture.record("10000000-0000-0000-0000-000000000001", day: "2026-03-01", km: "10000", liters: "20", cost: "160", full: false),
            Fixture.record("10000000-0000-0000-0000-000000000002", day: "2026-03-20", km: "10500", liters: "40", cost: "320", full: true)
        ]
        XCTAssertTrue(makeIntervals(from: records).isEmpty)
    }

    func testTC08_vehiclesStaySeparate() {
        let carA = [
            Fixture.record("10000000-0000-0000-0000-000000000001", day: "2026-03-01", km: "1000", liters: "40", cost: "320", full: true),
            Fixture.record("10000000-0000-0000-0000-000000000002", day: "2026-03-02", km: "1500", liters: "30", cost: "240", full: true)
        ]
        let carB = [
            Fixture.record("20000000-0000-0000-0000-000000000001", vehicle: Fixture.vehicleB, day: "2026-03-01", km: "1000", liters: "50", cost: "400", full: true),
            Fixture.record("20000000-0000-0000-0000-000000000002", vehicle: Fixture.vehicleB, day: "2026-03-02", km: "1200", liters: "20", cost: "160", full: true)
        ]
        XCTAssertEqual(makeIntervals(from: carA)[0].litersPer100km, Fixture.decimal("6"))
        XCTAssertEqual(makeIntervals(from: carB)[0].litersPer100km, Fixture.decimal("10"))
    }

    func testTC09_missingCostKeepsConsumption() {
        let records = [
            Fixture.record("10000000-0000-0000-0000-000000000001", day: "2026-03-01", km: "10000", liters: "40", cost: "320", full: true),
            Fixture.record("10000000-0000-0000-0000-000000000002", day: "2026-03-10", km: "10300", liters: "10", cost: nil, full: false),
            Fixture.record("10000000-0000-0000-0000-000000000003", day: "2026-03-20", km: "10600", liters: "35", cost: "280", full: true)
        ]
        let interval = makeIntervals(from: records)[0]
        XCTAssertEqual(interval.litersPer100km, Fixture.decimal("7.5"))
        XCTAssertNil(interval.totalCostYuan)
        XCTAssertNil(interval.costPerKm)
        let stats = makeStats(records: records, scope: .all, calendar: Fixture.calendar)
        XCTAssertEqual(stats.totalCostYuan, Fixture.decimal("600"))
        XCTAssertEqual(stats.missingCostCount, 1)
    }

    func testTC10_editingMiddleVolumeRecalculates() {
        let records = [
            Fixture.record("10000000-0000-0000-0000-000000000001", day: "2026-03-01", km: "10000", liters: "40", cost: "320", full: true),
            Fixture.record("10000000-0000-0000-0000-000000000002", day: "2026-03-10", km: "10300", liters: "15", cost: "120", full: false),
            Fixture.record("10000000-0000-0000-0000-000000000003", day: "2026-03-20", km: "10600", liters: "35", cost: "280", full: true)
        ]
        let interval = makeIntervals(from: records)[0]
        XCTAssertEqual(interval.fuelLiters, Fixture.decimal("50"))
        XCTAssertEqual(interval.litersPer100km, Fixture.decimal("50") / Fixture.decimal("600") * 100)
        XCTAssertEqual(formatScaled(interval.litersPer100km, fractionDigits: 2), "8.33")
        XCTAssertEqual(formatScaled(interval.costPerKm!, fractionDigits: 2), "0.67")
    }

    func testTC11_deletingFullFillRebuildsBoundary() {
        let before = [
            Fixture.record("10000000-0000-0000-0000-000000000001", day: "2026-04-01", km: "10000", liters: "40", cost: "320", full: true),
            Fixture.record("10000000-0000-0000-0000-000000000002", day: "2026-04-10", km: "10500", liters: "30", cost: "240", full: true),
            Fixture.record("10000000-0000-0000-0000-000000000003", day: "2026-04-20", km: "11000", liters: "36", cost: "288", full: true)
        ]
        let original = makeIntervals(from: before)
        XCTAssertEqual(formatScaled(original[0].litersPer100km, fractionDigits: 2), "6.00")
        XCTAssertEqual(formatScaled(original[0].costPerKm!, fractionDigits: 2), "0.48")
        XCTAssertEqual(formatScaled(original[1].litersPer100km, fractionDigits: 2), "7.20")
        XCTAssertEqual(formatScaled(original[1].costPerKm!, fractionDigits: 2), "0.58")

        let afterDeleteMiddle = [before[0], before[2]]
        let merged = makeIntervals(from: afterDeleteMiddle)[0]
        XCTAssertEqual(merged.fuelLiters, Fixture.decimal("36"))
        XCTAssertEqual(formatScaled(merged.litersPer100km, fractionDigits: 2), "3.60")
        XCTAssertEqual(formatScaled(merged.costPerKm!, fractionDigits: 2), "0.29")

        XCTAssertEqual(makeIntervals(from: [before[0], before[1]]).count, 1)
        XCTAssertTrue(makeIntervals(from: [before[0]]).isEmpty)
    }

    func testTC12_averageIsWeighted() {
        let records = [
            Fixture.record("10000000-0000-0000-0000-000000000001", day: "2026-05-01", km: "10000", liters: "50", cost: "400", full: true),
            Fixture.record("10000000-0000-0000-0000-000000000002", day: "2026-05-10", km: "10600", liters: "42", cost: "336", full: true),
            Fixture.record("10000000-0000-0000-0000-000000000003", day: "2026-05-20", km: "10800", liters: "20", cost: "180", full: true)
        ]
        let stats = makeStats(records: records, scope: .all, calendar: Fixture.calendar)
        XCTAssertEqual(stats.averageLitersPer100km, Fixture.decimal("62") / Fixture.decimal("800") * 100)
        XCTAssertEqual(formatScaled(stats.averageLitersPer100km!, fractionDigits: 2), "7.75")
        XCTAssertNotEqual(formatScaled(stats.averageLitersPer100km!, fractionDigits: 2), "8.50")
        XCTAssertEqual(formatScaled(stats.costPerKm!, fractionDigits: 2), "0.65")
    }

    func testTC13_monthlyCostUsesRecordDates() {
        let records = [
            Fixture.record("10000000-0000-0000-0000-000000000001", day: "2026-02-28", km: "10000", liters: "50", cost: "400", full: true),
            Fixture.record("10000000-0000-0000-0000-000000000002", day: "2026-03-02", km: "10600", liters: "42", cost: "336", full: true),
            Fixture.record("10000000-0000-0000-0000-000000000003", day: "2026-03-18", km: "10800", liters: "10", cost: "80", full: false)
        ]
        let february = makeStats(records: records, scope: .month(year: 2026, month: 2), calendar: Fixture.calendar)
        let march = makeStats(records: records, scope: .month(year: 2026, month: 3), calendar: Fixture.calendar)
        let year = makeStats(records: records, scope: .year(2026), calendar: Fixture.calendar)
        XCTAssertEqual(february.totalCostYuan, Fixture.decimal("400"))
        XCTAssertNil(february.averageLitersPer100km)
        XCTAssertEqual(march.totalCostYuan, Fixture.decimal("416"))
        XCTAssertEqual(march.recordCount, 2)
        XCTAssertEqual(march.averageLitersPer100km, Fixture.decimal("7"))
        XCTAssertEqual(year.totalCostYuan, Fixture.decimal("816"))
        XCTAssertEqual(makeStats(records: records, scope: .all, calendar: Fixture.calendar).totalCostYuan, Fixture.decimal("816"))
    }

    func testTC14_unitConversionIsDisplayOnly() {
        XCTAssertEqual(formatScaled(kilometersPerLiter(from: Fixture.decimal("7")), fractionDigits: 2), "14.29")
        XCTAssertEqual(formatScaled(kilometersPerLiter(from: Fixture.decimal("7.5")), fractionDigits: 2), "13.33")
    }

    func testTC15_backfillBetweenFullFillsRewritesIntervals() {
        let original = [
            Fixture.record("10000000-0000-0000-0000-000000000001", day: "2026-06-01", km: "10000", liters: "40", cost: "320", full: true),
            Fixture.record("10000000-0000-0000-0000-000000000002", day: "2026-06-20", km: "11000", liters: "50", cost: "400", full: true)
        ]
        XCTAssertEqual(formatScaled(makeIntervals(from: original)[0].litersPer100km, fractionDigits: 2), "5.00")
        let inserted = original + [
            Fixture.record("10000000-0000-0000-0000-000000000003", day: "2026-06-10", km: "10500", liters: "20", cost: "160", full: true)
        ]
        let intervals = makeIntervals(from: inserted)
        XCTAssertEqual(intervals.count, 2)
        XCTAssertEqual(formatScaled(intervals[0].litersPer100km, fractionDigits: 2), "4.00")
        XCTAssertEqual(formatScaled(intervals[0].costPerKm!, fractionDigits: 2), "0.32")
        XCTAssertEqual(formatScaled(intervals[1].litersPer100km, fractionDigits: 2), "10.00")
        XCTAssertEqual(formatScaled(intervals[1].costPerKm!, fractionDigits: 2), "0.80")
    }

    func testCustomRangeIncludesClosingDay() {
        let records = [
            Fixture.record("10000000-0000-0000-0000-000000000001", day: "2026-03-01", km: "10000", liters: "40", cost: "320", full: true),
            Fixture.record("10000000-0000-0000-0000-000000000002", day: "2026-03-20", km: "10600", liters: "42", cost: "336", full: true)
        ]
        let inside = makeStats(
            records: records,
            scope: .custom(start: Fixture.day("2026-03-20", hour: 0), end: Fixture.day("2026-03-20", hour: 0)),
            calendar: Fixture.calendar
        )
        XCTAssertEqual(inside.recordCount, 1)
        XCTAssertEqual(inside.totalCostYuan, Fixture.decimal("336"))
        XCTAssertEqual(inside.averageLitersPer100km, Fixture.decimal("7"))
    }

    func testUnsortedInputStillUsesOdometerOrder() {
        let later = Fixture.record("10000000-0000-0000-0000-000000000002", day: "2026-03-20", km: "10600", liters: "42", cost: "336", full: true)
        let earlier = Fixture.record("10000000-0000-0000-0000-000000000001", day: "2026-03-01", km: "10000", liters: "45", cost: "360", full: true)
        XCTAssertEqual(makeIntervals(from: [later, earlier])[0].fuelLiters, Fixture.decimal("42"))
    }
}
