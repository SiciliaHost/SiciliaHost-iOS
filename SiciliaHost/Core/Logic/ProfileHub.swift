import Foundation

// Le sezioni del menu delle Impostazioni e la loro anteprima (`ui/profile/ProfileHub.kt`). Il widget di Cactus
// dell'Android non esiste su iPhone.

enum ProfileSection: String, CaseIterable, Identifiable {
    case cases, calendari, notifiche, guida, privacy, account

    var id: String { rawValue }

    var title: String {
        switch self {
        case .cases: return "Le mie case"
        case .calendari: return "Calendari"
        case .notifiche: return "Notifiche"
        case .guida: return "Guida"
        case .privacy: return "Privacy e sicurezza"
        case .account: return "Account"
        }
    }

    /// «Calendari» solo per chi gestisce almeno una casa (il link iCal da esportare è per casa gestita).
    static func visible(managedCount: Int) -> [ProfileSection] {
        allCases.filter { $0 != .calendari || managedCount > 0 }
    }
}

func profilePreview(
    _ section: ProfileSection, houseNames: [String], managedCount: Int, notificationsOn: Bool, email: String
) -> HubPreview {
    switch section {
    case .cases:
        switch houseNames.count {
        case 0: return HubPreview(lines: ["Nessuna casa"])
        case 1: return HubPreview(lines: ["1 casa", houseNames[0]])
        default:
            let names = houseNames.prefix(2).joined(separator: ", ") + (houseNames.count > 2 ? "…" : "")
            return HubPreview(lines: ["\(houseNames.count) case", names])
        }
    case .calendari:
        return HubPreview(lines: [managedCount == 1 ? "1 calendario" : "\(managedCount) calendari",
                                  "Da incollare su Airbnb e Booking"])
    case .notifiche:
        return notificationsOn
            ? HubPreview(lines: ["Attive", "Prenotazioni, avvisi, promemoria Booking"])
            : HubPreview(lines: ["Disattivate"], alert: "Attivale per non perdere prenotazioni")
    case .guida: return HubPreview(lines: ["Presentazione e tour"])
    case .privacy: return HubPreview(lines: ["Come proteggiamo i tuoi dati", "Schede del check-in sul telefono"])
    case .account: return HubPreview(lines: [email, "Esci o elimina l'account"])
    }
}
