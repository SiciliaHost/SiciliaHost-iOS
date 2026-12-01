import XCTest
@testable import SiciliaHost

// `TvLogicTest`, `TvDevicesParseTest` e `TvViewModelTest` dell'Android.

private struct FakeTvError: Error {}

@MainActor
private final class FakeTvAPI: TvAPI {
    var devices: [TvDevice] = []
    var failList = false
    var failAction = false
    var calls: [String] = []
    /// Eseguita una sola volta dentro la chiamata, prima di rispondere: simula ciò che accade a richiesta in corso.
    var duringAction: (@MainActor () async -> Void)?
    var duringList: (@MainActor () async -> Void)?

    func listTvDevices(propertyId: String) async throws -> [TvDevice] {
        calls.append("list \(propertyId)")
        let snapshot = devices
        if let hook = duringList {
            duringList = nil
            await hook()
        }
        if failList { throw FakeTvError() }
        return snapshot
    }

    func claimTvPairing(propertyId: String, code: String, name: String) async throws {
        calls.append("claim \(propertyId) \(code) \(name)")
        try await act()
        devices.append(tv("t9", name))
    }

    func renameTvDevice(tvId: String, name: String) async throws {
        calls.append("rename \(tvId) \(name)")
        try await act()
        for i in devices.indices where devices[i].tvId == tvId { devices[i].name = name }
    }

    func revokeTvDevice(tvId: String) async throws {
        calls.append("revoke \(tvId)")
        try await act()
        devices.removeAll { $0.tvId == tvId }
    }

    private func act() async throws {
        if let hook = duringAction {
            duringAction = nil
            await hook()
        }
        if failAction { throw FakeTvError() }
    }
}

private func tv(_ id: String, _ name: String) -> TvDevice {
    TvDevice(tvId: id, name: name, createdAt: 1000, lastSeenAt: nil, deviceModel: nil)
}

final class TvLogicTests: XCTestCase {
    func testCode() {
        XCTAssertEqual(TvLogic.normalizeCode("abc-d23"), "ABCD23")
        XCTAssertEqual(TvLogic.normalizeCode(" ab cd 2345 "), "ABCD23")
        XCTAssertEqual(TvLogic.normalizeCode("o0i1"), "O0I1")
        XCTAssertNotNil(TvLogic.codeError("ABCDO2"))
        XCTAssertNil(TvLogic.codeError("ABCD23"))
        XCTAssertTrue(TvLogic.isCodeComplete("ABCD23"))
        XCTAssertFalse(TvLogic.isCodeComplete("ABCD2"))
        XCTAssertFalse(TvLogic.isCodeComplete("ABCD20"))
    }

    func testName() {
        XCTAssertEqual(TvLogic.cleanName("  Sala \n  grande "), "Sala grande")
        XCTAssertFalse(TvLogic.isNameValid("   "))
        XCTAssertTrue(TvLogic.isNameValid(String(repeating: "x", count: 40)))
        XCTAssertFalse(TvLogic.isNameValid(String(repeating: "x", count: 41)))
    }

    func testErrorMessages() {
        func message(_ code: String?, _ text: String? = nil, _ reason: String? = nil) -> String {
            TvLogic.errorMessage(code: code, message: text, details: reason.map { ["reason": $0] })
        }
        XCTAssertTrue(message("NOT_FOUND", nil, "pairing-code").hasPrefix("Codice non valido o scaduto"))
        XCTAssertEqual(message("NOT_FOUND", nil, "tv"), "Questa TV non è più collegata.")
        XCTAssertEqual(message("NOT_FOUND", "Property not found"), "Casa non trovata.")
        XCTAssertTrue(message("NOT_FOUND", "NOT FOUND").hasPrefix("Le funzioni per le TV"))
        XCTAssertEqual(message("PERMISSION_DENIED", "denied"), "Solo chi gestisce la casa può gestire le sue TV.")
        XCTAssertEqual(message("INTERNAL", "server text"), TvLogic.genericError)
        XCTAssertEqual(message(nil), TvLogic.genericError)
    }

    func testLastSeenLabel() {
        let rome = TimeZone(identifier: "Europe/Rome")!
        // 2026-11-28 15:05 UTC = 16:05 a Roma.
        let seen: Int64 = 1_795_878_300_000
        XCTAssertEqual(TvLogic.lastSeenLabel(nil, now: seen, timeZone: rome), "Non ancora connessa")
        XCTAssertEqual(TvLogic.lastSeenLabel(seen, now: seen + 60_000, timeZone: rome), "Ultima connessione: oggi 16:05")
        XCTAssertEqual(TvLogic.lastSeenLabel(seen, now: seen + 86_400_000, timeZone: rome),
                       "Ultima connessione: 28/11/2026 16:05")
    }

    func testParsingDevices() throws {
        let data: [String: Any] = ["devices": [
            ["tvId": "t1", "name": "Soggiorno", "createdAt": 5, "lastSeenAt": 9, "deviceModel": "TCL"] as [String: Any],
            ["name": "senza id"],
            ["tvId": "t2", "lastSeenAt": NSNull()] as [String: Any],
        ] as [Any]]
        XCTAssertEqual(try parseTvDevices(data), [
            TvDevice(tvId: "t1", name: "Soggiorno", createdAt: 5, lastSeenAt: 9, deviceModel: "TCL"),
            TvDevice(tvId: "t2", name: "", createdAt: 0, lastSeenAt: nil, deviceModel: nil),
        ])
        XCTAssertEqual(try parseTvDevices(["devices": [Any]()]), [])
        XCTAssertThrowsError(try parseTvDevices(["altro": 1]))
        XCTAssertThrowsError(try parseTvDevices(nil))
    }

    // MARK: Anteprime del menu della scheda casa

    private func preview(
        _ section: CaseSection, app: AppFieldsDraft = AppFieldsDraft(), siteDraft: SiteDraft = SiteDraft(),
        missing: [String] = [], errors: [String: String] = [:], devices: [TvDevice]? = nil, failed: Bool = false
    ) -> HubPreview {
        CaseLogic.sectionPreview(section, app: app, siteDraft: siteDraft, site: PropertySiteContent(),
                                 missing: missing, errors: errors, tvDevices: devices, tvLoadFailed: failed)
    }

    func testPreviewReadsUnsavedDrafts() {
        var app = AppFieldsDraft()
        app.name = "Villa Mare"
        app.maxGuests = "4"
        app.bedrooms = "1"
        XCTAssertEqual(preview(.informazioni, app: app).lines, ["Villa Mare", "4 ospiti · 1 camera", "CIN mancante"])
    }

    func testPreviewNeverShowsWifiPassword() {
        var site = SiteDraft()
        site.wifiSsid = "Casa"
        site.wifiPassword = "segreta"
        let result = preview(.infoOspiti, siteDraft: site)
        XCTAssertFalse(result.lines.contains { $0.contains("segreta") })
        XCTAssertEqual(result.lines.first, "Wi-Fi: Casa")
    }

    func testTvPreview() {
        XCTAssertEqual(preview(.tv, devices: [tv("1", "Soggiorno")]).lines, ["1 TV collegata", "Soggiorno"])
        XCTAssertEqual(preview(.tv, devices: [tv("1", "Camera"), tv("2", "Soggiorno")]).lines,
                       ["2 TV collegate", "Camera · Soggiorno"])
        XCTAssertEqual(preview(.tv, devices: []).lines, ["Nessuna TV collegata", "Collegala con il codice sullo schermo"])
        // Prima della risposta del server non si dice mai che non ci sono TV.
        XCTAssertEqual(preview(.tv).lines, ["Collega la TV della casa con il codice"])
        XCTAssertEqual(preview(.tv, failed: true).lines, ["Elenco non disponibile"])
        XCTAssertEqual(preview(.tv, devices: [tv("1", "Soggiorno")], failed: true).lines.first, "1 TV collegata")
        XCTAssertNil(preview(.tv, failed: true).alert)
    }

    func testAlertCountsMissingAndErrorsOfItsSectionOnly() {
        let missing = ["Zona", "Prezzo a notte (maggiore di 0)", "Costo pulizie", "Almeno una foto"]
        XCTAssertEqual(preview(.prezzi, missing: missing).alert, "Mancano 2 dati per l'invio")
        XCTAssertEqual(preview(.foto, missing: missing).alert, "Manca 1 dato per l'invio")
        XCTAssertNil(preview(.orari, missing: missing).alert)
        XCTAssertEqual(preview(.posizione, missing: missing, errors: ["lat": "x"]).alert, "1 campo da correggere")
        let stato = preview(.stato, missing: missing)
        XCTAssertNil(stato.alert)
        XCTAssertEqual(stato.lines, ["Bozza, non visibile sul sito", "Mancano 4 dati per l'invio"])
    }

    func testEverySectionHasAtLeastOneLine() {
        for section in CaseSection.allCases { XCTAssertFalse(preview(section).lines.isEmpty, section.rawValue) }
    }
}

@MainActor
final class TvModelTests: XCTestCase {
    private func loaded(_ api: FakeTvAPI, _ devices: [TvDevice] = []) async -> TvModel {
        api.devices = devices
        let model = TvModel(api: api)
        await model.load("p1")
        return model
    }

    private func fill(_ model: TvModel, code: String = "ABCD23", name: String = "Soggiorno") {
        model.codeChanged(code)
        model.nameChanged(name)
    }

    func testLoadShowsTheDevicesOfTheHouse() async {
        let model = await loaded(FakeTvAPI(), [tv("t1", "Soggiorno")])
        XCTAssertEqual(model.devices?.map(\.name), ["Soggiorno"])
        XCTAssertFalse(model.loading)
        XCTAssertNil(model.loadError)
    }

    func testAFailedLoadShowsAnErrorAndNotAnEmptyList() async {
        let api = FakeTvAPI()
        api.failList = true
        let model = await loaded(api)
        XCTAssertNil(model.devices)
        XCTAssertEqual(model.loadError, TvLogic.genericError)
        XCTAssertFalse(model.loading)
    }

    func testTheFormNormalisesTheCodeAndNeedsBothFields() async {
        let model = await loaded(FakeTvAPI())
        model.codeChanged("abc-d23")
        XCTAssertEqual(model.code, "ABCD23")
        XCTAssertFalse(model.canPair)
        model.nameChanged("Soggiorno")
        XCTAssertTrue(model.canPair)
        model.nameChanged(String(repeating: "x", count: 60))
        XCTAssertEqual(model.name.count, TvLogic.nameMax)
    }

    func testPairingSendsTheCleanValuesClearsTheFormAndReloads() async {
        let api = FakeTvAPI()
        let model = await loaded(api)
        fill(model, code: "abcd23", name: "  Soggiorno  ")
        await model.pair()
        XCTAssertTrue(api.calls.contains("claim p1 ABCD23 Soggiorno"))
        XCTAssertEqual(model.code, "")
        XCTAssertEqual(model.name, "")
        XCTAssertNotNil(model.message)
        XCTAssertNil(model.pairError)
        XCTAssertEqual(model.devices?.map(\.name), ["Soggiorno"])
    }

    func testAFailedPairingKeepsWhatWasTyped() async {
        let api = FakeTvAPI()
        let model = await loaded(api)
        api.failAction = true
        fill(model)
        await model.pair()
        XCTAssertEqual(model.code, "ABCD23")
        XCTAssertEqual(model.name, "Soggiorno")
        XCTAssertEqual(model.pairError, TvLogic.genericError)
        XCTAssertNil(model.message)
        XCTAssertFalse(model.busy)
    }

    func testASecondTapWhilePairingDoesNothing() async {
        let api = FakeTvAPI()
        let model = await loaded(api)
        fill(model)
        api.duringAction = {
            XCTAssertTrue(model.busy)
            XCTAssertFalse(model.canPair)
            await model.pair()
        }
        await model.pair()
        XCTAssertEqual(api.calls.filter { $0.hasPrefix("claim") }.count, 1)
    }

    func testAFailedReloadAfterPairingDoesNotLookLikeAFailedPairing() async {
        let api = FakeTvAPI()
        let model = await loaded(api)
        fill(model)
        api.failList = true
        await model.pair()
        XCTAssertNil(model.pairError)
        XCTAssertNotNil(model.message)
        XCTAssertEqual(model.loadError, TvLogic.genericError)
    }

    func testRenameUpdatesTheListAndClosesTheDialog() async {
        let api = FakeTvAPI()
        let model = await loaded(api, [tv("t1", "Soggiorno")])
        model.askRename(model.devices![0])
        XCTAssertEqual(model.renameDraft, "Soggiorno")
        model.renameDraftChanged("  Salotto ")
        await model.confirmRename()
        XCTAssertTrue(api.calls.contains("rename t1 Salotto"))
        XCTAssertNil(model.renaming)
        XCTAssertEqual(model.devices?.map(\.name), ["Salotto"])
    }

    func testAnEmptyNameIsNotSent() async {
        let api = FakeTvAPI()
        let model = await loaded(api, [tv("t1", "Soggiorno")])
        model.askRename(model.devices![0])
        model.renameDraftChanged("   ")
        await model.confirmRename()
        XCTAssertFalse(api.calls.contains { $0.hasPrefix("rename") })
        XCTAssertNotNil(model.renaming)
    }

    func testRemovalNeedsConfirmationAndRemovesTheTv() async {
        let api = FakeTvAPI()
        let model = await loaded(api, [tv("t1", "Soggiorno"), tv("t2", "Camera")])
        model.askRemove(model.devices![0])
        XCTAssertFalse(api.calls.contains { $0.hasPrefix("revoke") })
        await model.confirmRemove()
        XCTAssertTrue(api.calls.contains("revoke t1"))
        XCTAssertNil(model.removing)
        XCTAssertEqual(model.devices?.map(\.name), ["Camera"])
    }

    func testAFailedRemovalKeepsTheDialogWithTheError() async {
        let api = FakeTvAPI()
        let model = await loaded(api, [tv("t1", "Soggiorno")])
        api.failAction = true
        model.askRemove(model.devices![0])
        await model.confirmRemove()
        XCTAssertNotNil(model.removing)
        XCTAssertEqual(model.dialogError, TvLogic.genericError)
        XCTAssertEqual(model.devices?.count, 1)
        model.dismissDialog()
        XCTAssertNil(model.removing)
        XCTAssertNil(model.dialogError)
    }

    func testTheDialogCannotBeClosedWhileTheRequestIsRunning() async {
        let api = FakeTvAPI()
        let model = await loaded(api, [tv("t1", "Soggiorno")])
        model.askRemove(model.devices![0])
        api.duringAction = {
            model.dismissDialog()
            XCTAssertNotNil(model.removing)
        }
        await model.confirmRemove()
        XCTAssertNil(model.removing)
    }

    func testAnOlderSlowLoadNeverOverwritesANewerList() async {
        let api = FakeTvAPI()
        api.devices = [tv("t1", "Soggiorno")]
        let model = TvModel(api: api)
        // La prima lettura fotografa l'elenco con t1; mentre aspetta ne parte una più recente con l'elenco vuoto.
        api.duringList = {
            api.devices = []
            await model.load("p1")
        }
        await model.load("p1")
        XCTAssertEqual(model.devices, [])
        XCTAssertFalse(model.loading)
    }

    func testChangingHouseDropsThePreviousList() async {
        let api = FakeTvAPI()
        let model = await loaded(api, [tv("t1", "Soggiorno")])
        api.failList = true
        await model.load("p2")
        XCTAssertNil(model.devices)
    }
}
