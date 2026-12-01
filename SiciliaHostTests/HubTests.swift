import XCTest
@testable import SiciliaHost

// `FinanceHubTest` e `ProfileHubTest` dell'Android.

final class FinanceHubTests: XCTestCase {
    private let now: Int64 = 1_800_000_000_000
    private let day: Int64 = 86_400_000

    private func view(_ expenses: [Expense] = []) -> FinanceViewData {
        buildFinanceView(
            allReservations: [FinReservation(id: "r1", propertyId: "p1", guestName: "Ospite", checkIn: now - 10 * day,
                                             checkOut: now - 8 * day, platform: "AIRBNB", grossAmount: 200)],
            allExpenses: expenses, properties: [Property(id: "p1", name: "Casa")], importCounts: [:],
            period: .all, propertyId: nil, now: now)
    }

    private func preview(_ section: FinanceSection, _ data: FinanceViewData? = nil, pending: Int = 0,
                         recurring: [RecurringExpense] = []) -> HubPreview {
        let v = data ?? view()
        return financePreview(section, view: v, pendingCount: pending, recurring: recurring,
                              platforms: FinanceStats.perPlatform(v.reservations))
    }

    func testPendingAmountsRaiseAnAlertOnlyWhenThereAreSome() {
        XCTAssertNil(preview(.importi).alert)
        let result = preview(.importi, pending: 3)
        XCTAssertEqual(result.lines, ["3 prenotazioni senza importo"])
        XCTAssertEqual(result.alert, "Da inserire")
    }

    func testExpensesShowTotalAndTopCategory() {
        XCTAssertEqual(preview(.spese).lines, ["Nessuna spesa nel periodo"])
        let lines = preview(.spese, view([Expense(id: "e1", propertyId: "p1", description: "Pulizie", amount: 50,
                                                  timestamp: now - day)])).lines
        XCTAssertEqual(lines.first, "Totale €50 · 1 spesa")
        XCTAssertEqual(lines.last?.hasPrefix("La più alta: "), true)
    }

    func testRecurringSumsMonthlyAmounts() {
        let recurring = [RecurringExpense(id: "a", propertyId: "p1", amount: 30),
                         RecurringExpense(id: "b", propertyId: "p1", amount: 20)]
        XCTAssertEqual(preview(.speseFisse, recurring: recurring).lines, ["2 spese · €50 al mese"])
    }

    func testInsightsSectionHiddenWithoutInsights() {
        XCTAssertFalse(FinanceSection.visible(insightCount: 0).contains(.daMigliorare))
        XCTAssertEqual(FinanceSection.visible(insightCount: 2).last, .daMigliorare)
        for section in FinanceSection.allCases { XCTAssertFalse(preview(section).lines.isEmpty, section.rawValue) }
    }
}

final class ProfileHubTests: XCTestCase {
    private func preview(_ section: ProfileSection, houses: [String] = [], notifications: Bool = true) -> HubPreview {
        profilePreview(section, houseNames: houses, managedCount: 0, notificationsOn: notifications, email: "a@b.it")
    }

    func testHousesListCountAndFirstNames() {
        XCTAssertEqual(preview(.cases).lines, ["Nessuna casa"])
        XCTAssertEqual(preview(.cases, houses: ["Uno", "Due", "Tre"]).lines, ["3 case", "Uno, Due…"])
    }

    func testDisabledNotificationsRaiseAnAlert() {
        XCTAssertNil(preview(.notifiche).alert)
        XCTAssertEqual(preview(.notifiche, notifications: false).alert, "Attivale per non perdere prenotazioni")
    }

    func testCalendarsOnlyForManagedHouses() {
        XCTAssertFalse(ProfileSection.visible(managedCount: 0).contains(.calendari))
        XCTAssertTrue(ProfileSection.visible(managedCount: 1).contains(.calendari))
    }
}
