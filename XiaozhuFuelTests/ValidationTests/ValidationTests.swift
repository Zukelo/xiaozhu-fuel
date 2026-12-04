import XCTest
import XiaozhuFuelDomain

final class ValidationTests: XCTestCase {
    private var now: Date { Fixture.day("2026-03-20") }

    func testV01_blankNameIsRejected() {
        let outcome = validateVehicle(Fixture.vehicle("  ", createdAt: now), among: [])
        XCTAssertTrue(outcome.isRejected)
        XCTAssertTrue(outcome.rejections.contains("请填写车辆名称"))
    }

    func testV02_firstVehicleBecomesDefault() {
        let draft = Fixture.vehicle("小诸", isDefault: false, createdAt: now)
        let saved = vehiclesAfterSaving(draft, into: [])
        XCTAssertEqual(saved?.map(\.isDefault), [true])
    }

    func testV03_newDefaultClearsPrevious() {
        let older = Fixture.vehicle("甲", isDefault: true, createdAt: Fixture.day("2026-01-01"))
        let newer = Fixture.vehicle("乙", id: Fixture.vehicleB, isDefault: true, createdAt: Fixture.day("2026-02-01"))
        let saved = vehiclesAfterSaving(newer, into: [older])
        XCTAssertEqual(saved?.first { $0.id == older.id }?.isDefault, false)
        XCTAssertEqual(saved?.first { $0.id == newer.id }?.isDefault, true)
    }

    func testV04_onlyDefaultCannotBeCleared() {
        let vehicle = Fixture.vehicle("甲", isDefault: true, createdAt: now)
        var turnedOff = vehicle
        turnedOff.isDefault = false
        let outcome = validateVehicle(turnedOff, among: [vehicle])
        XCTAssertTrue(outcome.isRejected)
        XCTAssertTrue(outcome.rejections.contains("需要有一辆默认车辆"))
    }

    func testV05_deletingDefaultPromotesEarliestRemaining() {
        let older = Fixture.vehicle("甲", isDefault: true, createdAt: Fixture.day("2026-01-01"))
        let newer = Fixture.vehicle("乙", id: Fixture.vehicleB, createdAt: Fixture.day("2026-02-01"))
        let afterFirst = vehiclesAfterDeleting(older.id, from: [older, newer])
        XCTAssertEqual(afterFirst.map(\.id), [newer.id])
        XCTAssertEqual(afterFirst.first?.isDefault, true)
        XCTAssertTrue(vehiclesAfterDeleting(newer.id, from: afterFirst).isEmpty)
    }

    func testV06_missingVolumeIsRejected() {
        let outcome = validateRecord(input(km: "10", liters: nil), existing: [], vehicle: sampleVehicle(), now: now)
        XCTAssertTrue(outcome.rejections.contains("请填写加油量"))
    }

    func testV07_nonPositiveNumbersAreRejected() {
        XCTAssertTrue(validateRecord(input(km: "0", liters: "10"), existing: [], vehicle: sampleVehicle(), now: now).rejections.contains("里程必须大于 0"))
        XCTAssertTrue(validateRecord(input(km: "10", liters: "0"), existing: [], vehicle: sampleVehicle(), now: now).rejections.contains("请填写加油量"))
        XCTAssertTrue(validateRecord(input(km: "10000000", liters: "10"), existing: [], vehicle: sampleVehicle(), now: now).isRejected)
        XCTAssertTrue(validateRecord(input(km: "10", liters: "1000"), existing: [], vehicle: sampleVehicle(), now: now).isRejected)
    }

    func testV08AndV10_odometerMustAdvanceOrFitAGap() {
        let existing = [
            Fixture.record("10000000-0000-0000-0000-000000000001", day: "2026-03-01", km: "10000", liters: "40", cost: "320", full: true),
            Fixture.record("10000000-0000-0000-0000-000000000002", day: "2026-03-10", km: "11000", liters: "40", cost: "320", full: true)
        ]
        XCTAssertFalse(validateRecord(input(km: "12000", liters: "10"), existing: existing, vehicle: sampleVehicle(), now: now).isRejected)
        XCTAssertFalse(validateRecord(input(km: "10500", liters: "10"), existing: existing, vehicle: sampleVehicle(), now: now).isRejected)
        XCTAssertTrue(validateRecord(input(km: "9000", liters: "10"), existing: existing, vehicle: sampleVehicle(), now: now).rejections.contains("里程必须大于上一条"))
        XCTAssertTrue(validateRecord(input(km: "10000", liters: "10"), existing: existing, vehicle: sampleVehicle(), now: now).rejections.contains("这条里程已经有记录"))
    }

    func testV11AndV13_priceDerivationAndTolerance() {
        let derived = validateRecord(input(km: "10", liters: "40.50", unit: "8.12"), existing: [], vehicle: sampleVehicle(), now: now)
        XCTAssertEqual(derived.record?.totalCostYuan, Fixture.decimal("328.86"))
        XCTAssertEqual(derived.record?.unitPriceYuan, Fixture.decimal("8.12"))

        let fromTotal = validateRecord(input(km: "10", liters: "40.50", total: "328.86"), existing: [], vehicle: sampleVehicle(), now: now)
        XCTAssertEqual(fromTotal.record?.unitPriceYuan, Fixture.decimal("8.12"))

        let close = validateRecord(input(km: "10", liters: "40.50", unit: "8.12", total: "328.90"), existing: [], vehicle: sampleVehicle(), now: now)
        XCTAssertFalse(close.isRejected)
        XCTAssertEqual(close.record?.totalCostYuan, Fixture.decimal("328.90"))

        let far = validateRecord(input(km: "10", liters: "40.50", unit: "8.12", total: "328.92"), existing: [], vehicle: sampleVehicle(), now: now)
        XCTAssertTrue(far.rejections.contains("单价和总价对不上"))

        let rounded = validateRecord(input(km: "10", liters: "33.33", unit: "7.89"), existing: [], vehicle: sampleVehicle(), now: now)
        XCTAssertEqual(rounded.record?.totalCostYuan, Fixture.decimal("262.97"))
    }

    func testV14_missingMoneyCanSave() {
        let outcome = validateRecord(input(km: "10", liters: "20"), existing: [], vehicle: sampleVehicle(), now: now)
        XCTAssertFalse(outcome.isRejected)
        XCTAssertNil(outcome.record?.totalCostYuan)
    }

    func testV15_volumeAboveTankWarns() {
        var vehicle = sampleVehicle()
        vehicle.tankCapacityLiters = Fixture.decimal("50")
        let outcome = validateRecord(input(km: "10", liters: "55"), existing: [], vehicle: vehicle, now: now)
        XCTAssertFalse(outcome.isRejected)
        XCTAssertTrue(outcome.warnings.contains("加油量大于油箱容量"))
    }

    func testV16_abnormalConsumptionWarnsAndSaves() {
        let existing = [Fixture.record("10000000-0000-0000-0000-000000000001", day: "2026-03-01", km: "10000", liters: "40", cost: "320", full: true)]
        let high = validateRecord(input(day: "2026-03-02", km: "10010", liters: "40", total: "320"), existing: existing, vehicle: sampleVehicle(), now: now)
        XCTAssertFalse(high.isRejected)
        XCTAssertTrue(high.warnings.contains("这次区间油耗异常"))

        let lowExisting = [Fixture.record("10000000-0000-0000-0000-000000000001", day: "2026-03-01", km: "10000", liters: "40", cost: "320", full: true)]
        let low = validateRecord(input(day: "2026-03-18", km: "11000", liters: "10", total: "80"), existing: lowExisting, vehicle: sampleVehicle(), now: now)
        XCTAssertTrue(low.warnings.contains("这次区间油耗异常"))
    }

    func testV17_futureDateAndOrderMismatchWarn() {
        let future = validateRecord(input(day: "2026-03-21", km: "10", liters: "10"), existing: [], vehicle: sampleVehicle(), now: now)
        XCTAssertTrue(future.warnings.contains("日期晚于当前时间"))
        let existing = [Fixture.record("10000000-0000-0000-0000-000000000001", day: "2026-03-20", km: "10000", liters: "40", cost: "320", full: true)]
        let mismatch = validateRecord(input(day: "2026-03-01", km: "11000", liters: "10"), existing: existing, vehicle: sampleVehicle(), now: Fixture.day("2026-03-25"))
        XCTAssertFalse(mismatch.isRejected)
        XCTAssertTrue(mismatch.warnings.contains("日期顺序和里程顺序不一致"))
    }

    func testV18_newRecordDefaultsToFull() {
        let input = RecordInput(vehicleId: Fixture.vehicleA, date: now)
        XCTAssertTrue(input.isFull)
        XCTAssertFalse(input.fuelWarningLightOn)
    }

    func testV19_tankCapacityBounds() {
        var zero = sampleVehicle()
        zero.tankCapacityLiters = Fixture.decimal("0")
        XCTAssertTrue(validateVehicle(zero, among: []).rejections.contains("油箱容量必须大于 0"))
        var huge = sampleVehicle()
        huge.tankCapacityLiters = Fixture.decimal("500.01")
        XCTAssertTrue(validateVehicle(huge, among: []).isRejected)
        XCTAssertFalse(validateVehicle(sampleVehicle(), among: []).isRejected)
    }

    func testV20_editingOdometerRespectsNeighbors() {
        let first = Fixture.record("10000000-0000-0000-0000-000000000001", day: "2026-03-01", km: "10000", liters: "40", cost: "320", full: true)
        let second = Fixture.record("10000000-0000-0000-0000-000000000002", day: "2026-03-10", km: "10600", liters: "30", cost: "240", full: true)
        let existing = [first, second]
        XCTAssertFalse(validateRecord(input(id: second.id, km: "10500", liters: "30"), existing: existing, vehicle: sampleVehicle(), now: now).isRejected)
        XCTAssertTrue(validateRecord(input(id: second.id, km: "10000", liters: "30"), existing: existing, vehicle: sampleVehicle(), now: now).rejections.contains("这条里程已经有记录"))
        XCTAssertFalse(validateRecord(input(id: first.id, km: "9000", liters: "40"), existing: existing, vehicle: sampleVehicle(), now: now).isRejected)
        XCTAssertTrue(validateRecord(input(id: first.id, km: "10700", liters: "40"), existing: existing, vehicle: sampleVehicle(), now: now).rejections.contains("里程必须大于上一条"))
    }

    func testTC06_lowerThanEarliestNewRecordIsRejectedAndCalculationStays() {
        let existing = [
            Fixture.record("10000000-0000-0000-0000-000000000001", day: "2026-03-01", km: "10000", liters: "45", cost: "360", full: true),
            Fixture.record("10000000-0000-0000-0000-000000000002", day: "2026-03-20", km: "10600", liters: "42", cost: "336", full: true)
        ]
        let outcome = validateRecord(input(km: "9000", liters: "10"), existing: existing, vehicle: sampleVehicle(), now: now)
        XCTAssertTrue(outcome.isRejected)
        XCTAssertEqual(makeIntervals(from: existing)[0].litersPer100km, Fixture.decimal("7"))
    }

    private func sampleVehicle() -> Vehicle {
        Fixture.vehicle("小诸", isDefault: true, createdAt: Fixture.day("2026-01-01"))
    }

    private func input(
        id: UUID? = nil,
        day: String = "2026-03-20",
        km: String?,
        liters: String?,
        unit: String? = nil,
        total: String? = nil
    ) -> RecordInput {
        RecordInput(
            id: id,
            vehicleId: Fixture.vehicleA,
            date: Fixture.day(day),
            odometerKm: km.map(Fixture.decimal),
            fuelLiters: liters.map(Fixture.decimal),
            unitPriceYuan: unit.map(Fixture.decimal),
            totalCostYuan: total.map(Fixture.decimal)
        )
    }
}
