import Foundation

// Logica pura della sezione «TV» della scheda casa (`ui/cases/TvLogic.kt`, `data/repository/TvDevices.kt`).

/// Una TV collegata a una casa (risposta di `listTvDevices`). Le date sono in millisecondi.
struct TvDevice: Equatable, Identifiable {
    let tvId: String
    var name: String
    let createdAt: Int64
    /// Nil finché la TV non ha completato l'abbinamento.
    let lastSeenAt: Int64?
    let deviceModel: String?

    var id: String { tvId }
}

/// Le TV delle case: Cloud Functions del sito (`functions/src/tv/`), solo per chi gestisce la casa.
protocol TvAPI {
    func listTvDevices(propertyId: String) async throws -> [TvDevice]
    /// Collega alla casa la TV che sta mostrando `code`.
    func claimTvPairing(propertyId: String, code: String, name: String) async throws
    func renameTvDevice(tvId: String, name: String) async throws
    /// La TV perde la sessione e torna alla schermata del codice.
    func revokeTvDevice(tvId: String) async throws
}

struct TvResponseError: Error {}

/// Una risposta non valida è un errore: un elenco vuoto direbbe «nessuna TV collegata».
func parseTvDevices(_ data: Any?) throws -> [TvDevice] {
    guard let list = (data as? [String: Any])?["devices"] as? [Any] else { throw TvResponseError() }
    return list.compactMap { item in
        guard let m = item as? [String: Any], let tvId = m["tvId"] as? String else { return nil }
        return TvDevice(
            tvId: tvId,
            name: m["name"] as? String ?? "",
            createdAt: (m["createdAt"] as? NSNumber)?.int64Value ?? 0,
            lastSeenAt: (m["lastSeenAt"] as? NSNumber)?.int64Value,
            deviceModel: m["deviceModel"] as? String
        )
    }
}

enum TvLogic {
    /// Senza 0, O, 1, I. Lo stesso alfabeto di `functions/src/tv/pairingLogic.ts` (repo del sito): cambiarli insieme.
    static let codeAlphabet = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
    static let codeLength = 6
    static let nameMax = 40
    static let genericError = "Operazione non riuscita. Controlla la connessione e riprova."

    /// Maiuscole, solo lettere e cifre ASCII, al massimo 6: spazi e trattini si ignorano. I caratteri esclusi (0, O, 1, I)
    /// restano visibili: sparire mentre si scrive confonderebbe, lo spiega `codeError`.
    static func normalizeCode(_ input: String) -> String {
        String(input.uppercased().filter { $0.isASCII && ($0.isLetter || $0.isNumber) }.prefix(codeLength))
    }

    static func codeError(_ code: String) -> String? {
        code.contains { !codeAlphabet.contains($0) } ? "Il codice della TV non contiene 0, O, 1 né I: ricontrolla" : nil
    }

    static func isCodeComplete(_ code: String) -> Bool {
        code.count == codeLength && codeError(code) == nil
    }

    /// Come il server: spazi ripetuti e a capo diventano uno spazio, niente spazi ai lati.
    static func cleanName(_ input: String) -> String {
        input.split(whereSeparator: \.isWhitespace).joined(separator: " ")
    }

    /// Lunghezza in unità UTF-16, come il server (JavaScript) e l'Android.
    static func isNameValid(_ input: String) -> Bool {
        (1...nameMax).contains(cleanName(input).utf16.count)
    }

    /// Messaggio per un errore delle callable delle TV. `code` è il nome del codice, `details` i suoi dettagli
    /// (`{ reason: … }`). Il testo del server è in inglese e non si mostra mai.
    static func errorMessage(code: String?, message: String?, details: Any?) -> String {
        switch code {
        case "NOT_FOUND":
            switch (details as? [String: Any])?["reason"] as? String {
            case "pairing-code":
                return "Codice non valido o scaduto. Controlla quello sullo schermo della TV: cambia ogni 10 minuti."
            case "tv": return "Questa TV non è più collegata."
            default:
                return message == "Property not found"
                    ? "Casa non trovata."
                    : "Le funzioni per le TV non sono ancora disponibili: riprova più tardi."
            }
        case "RESOURCE_EXHAUSTED": return "Troppi codici sbagliati: aspetta un minuto e riprova."
        case "PERMISSION_DENIED": return "Solo chi gestisce la casa può gestire le sue TV."
        case "UNAUTHENTICATED": return "Accedi di nuovo per continuare."
        case "UNAVAILABLE", "DEADLINE_EXCEEDED": return "Connessione assente o lenta: riprova."
        case "INVALID_ARGUMENT": return "Controlla il codice e il nome della TV."
        default: return genericError
        }
    }

    static func lastSeenLabel(_ lastSeenAt: Int64?, now: Int64, timeZone: TimeZone = .current) -> String {
        guard let lastSeenAt else { return "Non ancora connessa" }
        func format(_ pattern: String, _ millis: Int64) -> String {
            let formatter = DateFormatter()
            formatter.locale = Locale(identifier: "en_US_POSIX")
            formatter.timeZone = timeZone
            formatter.dateFormat = pattern
            return formatter.string(from: Date(timeIntervalSince1970: Double(millis) / 1000))
        }
        let day = format("dd/MM/yyyy", lastSeenAt)
        let prefix = day == format("dd/MM/yyyy", now) ? "oggi" : day
        return "Ultima connessione: \(prefix) \(format("HH:mm", lastSeenAt))"
    }
}
