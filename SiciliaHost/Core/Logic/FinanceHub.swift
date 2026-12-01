import Foundation

// Le sezioni del menu delle Finanze e la loro anteprima (`ui/finance/FinanceHub.kt`).

enum FinanceSection: String, CaseIterable, Identifiable {
    case prenotazioni, andamento, spese, importi, speseFisse
    /// Ultima: compare solo quando i dati sono arrivati, e in fondo non sposta gli altri pulsanti sotto il dito.
    case daMigliorare

    var id: String { rawValue }

    var title: String {
        switch self {
        case .prenotazioni: return "Prenotazioni"
        case .andamento: return "Andamento e grafici"
        case .spese: return "Spese"
        case .importi: return "Importi da inserire"
        case .speseFisse: return "Spese fisse mensili"
        case .daMigliorare: return "Da migliorare"
        }
    }

    /// "Da migliorare" solo quando c'è almeno un suggerimento; le altre sempre (anche vuote: si aggiunge da lì).
    static func visible(insightCount: Int) -> [FinanceSection] {
        allCases.filter { $0 != .daMigliorare || insightCount > 0 }
    }
}

/// I dati più rilevanti di `section` per il periodo e la casa scelti (`view`).
func financePreview(
    _ section: FinanceSection, view: FinanceViewData, pendingCount: Int,
    recurring: [RecurringExpense], platforms: [FinanceStats.PlatformTotal]
) -> HubPreview {
    typealias F = FinanceFormat
    switch section {
    case .prenotazioni:
        let s = view.stats
        let first = "\(s.reservationCount) \(s.reservationCount == 1 ? "prenotazione" : "prenotazioni") · \(s.nightsSold) notti"
        let second = [s.occupancy.map { "occupazione \(F.pct($0))" }, s.adr.map { "\(F.euro0($0)) a notte" }]
            .compactMap { $0 }.joined(separator: " · ")
        return HubPreview(lines: [first, second].filter { !$0.isEmpty })
    case .daMigliorare:
        let count = view.insights.count
        return HubPreview(lines: [count == 1 ? "1 suggerimento" : "\(count) suggerimenti", view.insights.first?.title]
            .compactMap { $0 })
    case .andamento:
        let top = platforms.count > 1 ? platforms.max { $0.gross < $1.gross } : nil
        return HubPreview(lines: ["Lordo \(F.euro0(view.totals.gross)) nel periodo",
                                  top.map { "Più incassi da \(F.platformName($0.platform))" }].compactMap { $0 })
    case .spese:
        if view.expenses.isEmpty { return HubPreview(lines: ["Nessuna spesa nel periodo"]) }
        let count = view.expenses.count
        return HubPreview(lines: [
            "Totale \(F.euro0(view.totals.expenses)) · \(count) \(count == 1 ? "spesa" : "spese")",
            view.byCategory.first.map { "La più alta: \($0.category.label) \(F.euro0($0.amount))" },
        ].compactMap { $0 })
    case .importi:
        if pendingCount == 0 { return HubPreview(lines: ["Tutti gli importi inseriti"]) }
        let line = pendingCount == 1 ? "1 prenotazione senza importo" : "\(pendingCount) prenotazioni senza importo"
        return HubPreview(lines: [line], alert: "Da inserire")
    case .speseFisse:
        if recurring.isEmpty { return HubPreview(lines: ["Nessuna spesa fissa"]) }
        let total = recurring.reduce(0) { $0 + $1.amount }
        return HubPreview(lines: ["\(recurring.count) \(recurring.count == 1 ? "spesa" : "spese") · \(F.euro0(total)) al mese"])
    }
}
