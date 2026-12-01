import Foundation

// Le anteprime del menu della scheda casa (`sectionPreview`/`sectionForError` di `ui/cases/CaseLogic.kt`).

/// Dove si corregge ciascuna voce della checklist "Mancano".
func sectionForMissing(_ label: String) -> CaseSection {
    if label == WizardLogic.missingCin { return .informazioni }
    if label.hasPrefix("Zona") { return .posizione }
    if label.hasPrefix("Almeno una foto") { return .foto }
    return .prezzi
}

extension CaseLogic {
    /// In quale sezione si corregge l'errore di campo `key` (chiavi di `SiteDraftLogic.fieldErrors`).
    static func sectionForError(_ key: String) -> CaseSection {
        switch key {
        case "price", "cleaningFee", "deposit", "freeCancelDays": return .prezzi
        case "zone", "lat", "lng", "address", "area": return .posizione
        default: return .infoOspiti
        }
    }

    /// Le informazioni più rilevanti di `section`, lette dalle BOZZE (le modifiche non salvate si vedono subito sul
    /// pulsante); foto e contenuti della pagina si salvano a parte e si leggono da `site`.
    static func sectionPreview(
        _ section: CaseSection, app: AppFieldsDraft, siteDraft: SiteDraft, site: PropertySiteContent,
        missing: [String], errors: [String: String],
        tvDevices: [TvDevice]? = nil, tvLoadFailed: Bool = false
    ) -> HubPreview {
        func filled(_ s: String) -> String? { s.trimmed.isEmpty ? nil : s.trimmed }
        func join(_ parts: [String?]) -> String {
            parts.compactMap { $0 }.filter { !$0.trimmed.isEmpty }.joined(separator: " · ")
        }
        func count(_ n: String, _ one: String, _ many: String) -> String? {
            filled(n).map { "\($0) \($0 == "1" ? one : many)" }
        }

        let nMissing = missing.filter { sectionForMissing($0) == section }.count
        let nErrors = errors.keys.filter { sectionForError($0) == section }.count
        let alert: String?
        if nErrors > 0 {
            alert = nErrors == 1 ? "1 campo da correggere" : "\(nErrors) campi da correggere"
        } else if section != .stato && nMissing > 0 {
            alert = nMissing == 1 ? "Manca 1 dato per l'invio" : "Mancano \(nMissing) dati per l'invio"
        } else {
            alert = nil
        }

        let lines: [String]
        switch section {
        case .stato:
            let state: String
            switch site.status {
            case .draft: state = "Bozza, non visibile sul sito"
            case .pending: state = "In attesa di approvazione"
            case .approved: state = site.publishedOnSite == true ? "Online sul sito" : "Approvato, nascosto dal sito"
            case .rejected: state = "Rifiutato: da correggere"
            }
            let next: String
            if site.status == .pending || site.status == .approved { next = "" }
            else if missing.isEmpty { next = "Pronto per l'invio" }
            else if missing.count == 1 { next = "Manca 1 dato per l'invio" }
            else { next = "Mancano \(missing.count) dati per l'invio" }
            lines = [state, next]
        case .informazioni:
            lines = [
                filled(app.name) ?? "Senza nome",
                join([count(app.maxGuests, "ospite", "ospiti"), count(app.bedrooms, "camera", "camere"),
                      count(app.bathrooms, "bagno", "bagni")]),
                filled(app.cin).map { "CIN \($0)" } ?? "CIN mancante",
            ]
        case .prezzi:
            lines = [
                filled(siteDraft.price).map { "\($0) € a notte" } ?? "Prezzo non impostato",
                join([filled(siteDraft.cleaningFee).map { "pulizie \($0) €" },
                      filled(siteDraft.depositPercentage).map { "caparra \($0)%" }]),
                filled(siteDraft.freeCancelDays).map { "Cancellazione gratuita fino a \($0) gg prima" } ?? "",
            ]
        case .foto:
            let n = site.photos.count
            lines = [n == 0 ? "Nessuna foto" : n == 1 ? "1 foto" : "\(n) foto"]
        case .contenuti:
            let services = site.services?.count ?? site.amenities.count
            let extra = join([
                site.rulesStructured != nil ? "regole" : nil,
                site.access != nil ? "accesso" : nil,
                !site.nearby.isEmpty ? "dintorni" : nil,
                site.host != nil ? "host" : nil,
            ])
            lines = [
                services == 0 ? "Nessun servizio" : "\(services) servizi",
                extra.isEmpty ? "Regole, accesso, dintorni: da compilare" : extra,
            ]
        case .posizione:
            lines = [
                filled(siteDraft.zone) ?? "Zona non impostata",
                filled(siteDraft.lat) != nil && filled(siteDraft.lng) != nil ? "Pin sulla mappa" : "Nessun pin sulla mappa",
            ]
        case .infoOspiti:
            // Mai la password del Wi-Fi in anteprima: solo il nome della rete.
            lines = [
                filled(siteDraft.wifiSsid).map { "Wi-Fi: \($0)" } ?? "Wi-Fi non impostato",
                filled(siteDraft.managerName).map { "Referente: \($0)" } ?? "Nessun referente",
            ]
        case .orari:
            let times = join([filled(app.checkInTime).map { "Check-in \($0)" },
                              filled(app.checkOutTime).map { "check-out \($0)" }])
            lines = [
                times.isEmpty ? "Orari non impostati" : times,
                filled(app.houseRules) == nil ? "Nessuna regola" : "Regole della casa scritte",
            ]
        case .tv:
            // Le TV non sono nella bozza: arrivano da `listTvDevices`. Finché non c'è una risposta non si dice "nessuna TV".
            if let devices = tvDevices {
                if devices.isEmpty {
                    lines = ["Nessuna TV collegata", "Collegala con il codice sullo schermo"]
                } else {
                    lines = [devices.count == 1 ? "1 TV collegata" : "\(devices.count) TV collegate",
                             join(devices.map(\.name))]
                }
            } else {
                lines = [tvLoadFailed ? "Elenco non disponibile" : "Collega la TV della casa con il codice"]
            }
        case .gestione:
            let calendars = join([filled(app.icalUrlAirbnb) != nil ? "iCal Airbnb" : nil,
                                  filled(app.icalUrlBooking) != nil ? "iCal Booking" : nil])
            lines = [
                calendars.isEmpty ? "Nessun calendario collegato" : calendars,
                filled(app.idAppartamento).map { "Alloggiati: ID \($0)" } ?? "Alloggiati: ID mancante",
            ]
        }
        return HubPreview(lines: lines.filter { !$0.trimmed.isEmpty }, alert: alert)
    }
}
