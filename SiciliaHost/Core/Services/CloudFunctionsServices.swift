import FirebaseFunctions
import Foundation

/// Chiamata a una Cloud Function callable; ritorna il `data` della risposta.
/// L'autenticazione è il token Firebase dell'utente (aggiunto dall'SDK).
private func callCloud(_ functions: Functions, _ name: String, _ payload: [String: Any?]) async throws -> Any? {
    let args: [String: Any] = payload.mapValues { (value: Any?) -> Any in value ?? NSNull() }
    let result = try await functions.httpsCallable(name).call(args)
    return result.data
}

struct ServiceError: LocalizedError {
    let message: String
    var errorDescription: String? { message }
}

// MARK: Inviti, membri, trasferimenti, Alloggiati

/// Le operazioni che le firestore.rules negano al client e che vivono nelle Cloud Functions del sito:
/// inviti, membri, trasferimento di proprietà e Alloggiati (le credenziali non lasciano mai il server).
protocol InviteAPI {
    func getInvite(code: String) async throws -> InvitePreview
    func declineInvite(code: String) async throws
    func redeemInvite(code: String) async throws -> [String]
}

struct HostFunctionsService: InviteAPI {
    private let functions = Functions.functions()

    func createInvite(grants: [InviteGrant]) async throws -> Invite {
        guard let invite = parseInvite(try await call("createInvite", inviteGrantsPayload(grants))) else {
            throw ServiceError(message: "Risposta non valida dal server")
        }
        return invite
    }

    /// Anteprima dell'invito (chi invita, quali case e permessi) senza riscattarlo.
    func getInvite(code: String) async throws -> InvitePreview {
        guard let preview = parseInvitePreview(try await call("getInvite", ["code": code])) else {
            throw ServiceError(message: "Risposta non valida dal server")
        }
        return preview
    }

    func declineInvite(code: String) async throws {
        _ = try await call("declineInvite", ["code": code])
    }

    /// Ritorna gli id delle case a cui si è entrati come collaboratore.
    func redeemInvite(code: String) async throws -> [String] {
        let ids = parseRedeemResult(try await call("redeemInvite", ["code": code]))
        if ids.isEmpty { throw ServiceError(message: "Risposta non valida dal server") }
        return ids
    }

    func removeMember(propertyId: String, uid: String) async throws {
        _ = try await call("removeMember", ["propertyId": propertyId, "uid": uid])
    }

    func listMembers(propertyId: String) async throws -> [MemberInfo] {
        parseMembers(try await call("listMembers", ["propertyId": propertyId]))
    }

    /// Solo l'OWNER; insieme vuoto = toglie tutti i permessi al collaboratore.
    func setMemberPermissions(propertyId: String, uid: String, permissions: Set<PropertyPermission>) async throws {
        _ = try await call("setMemberPermissions", [
            "propertyId": propertyId, "uid": uid, "permissions": permissions.map(\.rawValue).sorted(),
        ])
    }

    func transferOwnership(propertyId: String, newOwnerEmail: String, keepPreviousOwner: Bool) async throws -> TransferResult {
        parseTransferResult(try await call("transferOwnership", [
            "propertyId": propertyId, "newOwnerEmail": newOwnerEmail, "keepPreviousOwner": keepPreviousOwner,
        ]))
    }

    /// Completa i trasferimenti in sospeso indirizzati all'email dell'utente. Ritorna le case ricevute.
    func claimPendingTransfers() async throws -> [String] {
        parseClaimed(try await call("claimPendingTransfers", [:]))
    }

    /// Importi delle prenotazioni dirette del sito per le case di cui si è OWNER (risponde solo al proprietario).
    func getSiteBookingAmounts(propertyIds: [String]) async throws -> [SiteBookingAmount] {
        parseSiteBookingAmounts(try await call("getSiteBookingAmounts", ["propertyIds": propertyIds]))
    }

    private func call(_ name: String, _ payload: [String: Any?]) async throws -> Any? {
        try await callCloud(functions, name, payload)
    }
}

// MARK: TV delle case

extension HostFunctionsService: TvAPI {
    func listTvDevices(propertyId: String) async throws -> [TvDevice] {
        try parseTvDevices(try await callCloud(functions, "listTvDevices", ["propertyId": propertyId]))
    }

    func claimTvPairing(propertyId: String, code: String, name: String) async throws {
        _ = try await callCloud(functions, "claimTvPairing", ["code": code, "propertyId": propertyId, "name": name])
    }

    func renameTvDevice(tvId: String, name: String) async throws {
        _ = try await callCloud(functions, "updateTvDevice", ["tvId": tvId, "name": name])
    }

    func revokeTvDevice(tvId: String) async throws {
        _ = try await callCloud(functions, "revokeTvDevice", ["tvId": tvId])
    }
}

// MARK: Ciclo di vita dell'annuncio e anagrafica host

/// Lo stato (`listingStatus`) lo cambiano solo queste callable: il client non lo scrive mai.
struct ListingService {
    private let functions = Functions.functions()

    /// `termsVersion` = versione delle condizioni d'uso accettata (il server la confronta con la sua).
    func submit(propertyId: String, termsVersion: String) async throws {
        _ = try await call("submitListing", ["propertyId": propertyId, "termsVersion": termsVersion])
    }

    func withdraw(propertyId: String) async throws {
        _ = try await call("withdrawListing", ["propertyId": propertyId])
    }

    /// L'host sceglie di pubblicare la casa sul sito: il server scrive il marcatore `siteTrack`.
    func startSitePublication(propertyId: String) async throws {
        _ = try await call("startSitePublication", ["propertyId": propertyId])
    }

    /// Solo il super-admin. `reasons` è obbligatorio quando si rifiuta.
    func review(propertyId: String, approve: Bool, reasons: String?) async throws {
        _ = try await call("reviewListing", [
            "propertyId": propertyId, "decision": approve ? "approve" : "reject", "reasons": reasons,
        ])
    }

    /// Solo il super-admin: correzione della scheda (campi dell'app) di una casa altrui.
    func adminUpsert(propertyId: String, patch: [String: Any?]) async throws {
        let cleaned: [String: Any] = patch.mapValues { (value: Any?) -> Any in value ?? NSNull() }
        _ = try await call("adminUpsertListing", ["propertyId": propertyId, "patch": cleaned])
    }

    /// Elimina per sempre la casa (solo il proprietario). `confirmName` = nome della casa riscritto dall'utente: il server
    /// lo ricontrolla. Rifiuta con `FAILED_PRECONDITION` (`details.activeBookings`) se ci sono soggiorni del sito attivi.
    func deleteProperty(propertyId: String, confirmName: String) async throws {
        _ = try await call("deleteProperty", ["propertyId": propertyId, "confirmName": confirmName])
    }

    func listHosts() async throws -> [HostRow] {
        parseHosts(try await call("listHosts", [:]))
    }

    private func call(_ name: String, _ payload: [String: Any?]) async throws -> Any? {
        try await callCloud(functions, name, payload)
    }
}

// MARK: Prezzi

/// Tariffe stagionali di `properties/{id}/seasonalRates` e promozioni: collezioni "solo sito", le regole
/// Firestore le negano al client, quindi lettura e scrittura passano dalle callable (solo chi gestisce la casa).
struct PriceService {
    private let functions = Functions.functions()

    func getSeasonalRates(propertyId: String) async throws -> [SeasonalRateEntry] {
        parseSeasonalRates(try await call("getSeasonalRates", ["propertyId": propertyId]))
    }

    /// `pricePerNight` nil = riporta le date al prezzo base. Ritorna l'elenco aggiornato.
    func setSeasonalRates(propertyId: String, ranges: [IsoRange], pricePerNight: Double?) async throws -> [SeasonalRateEntry] {
        parseSeasonalRates(try await call("setSeasonalRates", [
            "propertyId": propertyId, "ranges": ranges.map(\.payload), "pricePerNight": pricePerNight,
        ]))
    }

    /// Promozioni automatiche (senza codice) della casa.
    func listPromotions(propertyId: String) async throws -> [PromoEntry] {
        parsePromotions(try await call("listAutoPromotions", ["propertyId": propertyId]))
    }

    /// Una promozione per ogni intervallo continuo di `ranges`; ritorna quelle create.
    func createPromotions(propertyId: String, ranges: [IsoRange], discountType: String, discountValue: Double) async throws -> [PromoEntry] {
        parsePromotions(try await call("createAutoPromotions", [
            "propertyId": propertyId, "ranges": ranges.map(\.payload),
            "discountType": discountType, "discountValue": discountValue,
        ]))
    }

    func deletePromotion(id: String) async throws {
        _ = try await call("deleteAutoPromotion", ["id": id])
    }

    /// Sostituisce l'intera mappa degli extra (numero di ospiti -> euro a notte). Ritorna quella salvata.
    func setGuestSurcharges(propertyId: String, surcharges: [Int: Double]) async throws -> [Int: Double] {
        let wire = Dictionary(uniqueKeysWithValues: surcharges.map { (String($0.key), $0.value) })
        return parseSurcharges(try await call("setGuestSurcharges", ["propertyId": propertyId, "surcharges": wire]))
    }

    private func call(_ name: String, _ payload: [String: Any?]) async throws -> Any? {
        try await callCloud(functions, name, payload)
    }
}

// MARK: Messaggi degli ospiti

/// Callable della messaggistica interna (sito, `functions/src/messaging/messagingApi.ts`), sempre come host
/// (`role = "host"`): il server controlla a ogni chiamata che l'utente gestisca la casa della conversazione.
/// Le collezioni `conversations` e `hostContactDetails` sono chiuse ai client: niente listener, la chat si rilegge.
struct MessagingService {
    private let functions = Functions.functions()

    func status() async throws -> MessagingStatus {
        parseMessagingStatus(try await call("getMessagingStatus", [:]))
    }

    func list() async throws -> [Conversation] {
        parseConversations(try await call("listConversations", ["role": "host"]))
    }

    /// `after` = istante dell'ultimo messaggio già mostrato: tornano solo i nuovi.
    func open(_ conversationId: String, after: Int64? = nil) async throws -> (conversation: Conversation, messages: [ChatMessage]) {
        var payload: [String: Any?] = ["role": "host", "conversationId": conversationId]
        if let after { payload["after"] = after }
        guard let detail = parseConversationDetail(try await call("getConversation", payload)) else {
            throw ServiceError(message: "Risposta non valida dal server")
        }
        return detail
    }

    func send(_ conversationId: String, text: String) async throws -> ChatMessage {
        let data = try await call("sendMessage", ["role": "host", "conversationId": conversationId, "text": text])
        guard let message = parseChatMessage((data as? [String: Any])?["message"]) else {
            throw ServiceError(message: "Risposta non valida dal server")
        }
        return message
    }

    func contactDetails() async throws -> HostContactDetails? {
        parseContactDetails((try await call("getMyContactDetails", [:]) as? [String: Any])?["details"])
    }

    /// Numeri vuoti = nessun recapito. Il server rifiuta un numero non valido (`invalid-argument`).
    func setContactDetails(_ details: HostContactDetails) async throws -> HostContactDetails? {
        // nil → NSNull: un Optional vuoto dentro un dizionario annidato non lo converte l'SDK.
        let payload: [String: Any] = [
            "phone": details.phone.map { $0 as Any } ?? NSNull(),
            "whatsapp": details.whatsapp.map { $0 as Any } ?? NSNull(),
        ]
        let data = try await call("setMyContactDetails", ["details": payload])
        return parseContactDetails((data as? [String: Any])?["details"])
    }

    private func call(_ name: String, _ payload: [String: Any?]) async throws -> Any? {
        try await callCloud(functions, name, payload)
    }
}
