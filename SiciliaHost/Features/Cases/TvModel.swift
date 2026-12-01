import Foundation
import Observation

/// La sezione «TV» di una casa (`TvViewModel.kt`). Sta fuori dal flusso bozza/Salva della scheda: ogni azione scrive
/// subito. I dialoghi stanno qui, così l'esito di una richiesta li chiude o ci scrive l'errore.
@MainActor
@Observable
final class TvModel {
    private var api: TvAPI?
    private var isPreview = false
    private var propertyId: String?
    /// Cresce a ogni nuova lettura o modifica locale: una lettura più vecchia non sovrascrive l'elenco.
    private var listVersion = 0

    /// Nil finché non c'è una risposta valida (diverso da «nessuna TV»).
    private(set) var devices: [TvDevice]?
    private(set) var loading = false
    private(set) var loadError: String?
    private(set) var busy = false

    private(set) var code = ""
    private(set) var name = ""
    private(set) var pairError: String?
    private(set) var message: String?

    private(set) var renaming: TvDevice?
    private(set) var renameDraft = ""
    private(set) var removing: TvDevice?
    private(set) var dialogError: String?

    /// `api` nil = le callable vere, create al primo uso (Firebase non è configurato nelle anteprime e nei test).
    init(api: TvAPI? = nil) {
        self.api = api
    }

    /// Solo per le anteprime dell'interfaccia: elenco già pronto, senza server.
    init(preview: [TvDevice]) {
        devices = preview
        isPreview = true
    }

    var canPair: Bool { !busy && TvLogic.isCodeComplete(code) && TvLogic.isNameValid(name) }

    private func server() -> TvAPI {
        if let api { return api }
        let created = HostFunctionsService()
        api = created
        return created
    }

    func load(_ propertyId: String) async {
        if self.propertyId != propertyId {
            self.propertyId = propertyId
            if !isPreview { devices = nil }
        }
        await refresh()
    }

    func codeChanged(_ input: String) {
        code = TvLogic.normalizeCode(input)
        pairError = nil
        message = nil
    }

    func nameChanged(_ input: String) {
        name = String(input.prefix(TvLogic.nameMax))
        pairError = nil
    }

    func pair() async {
        guard let house = propertyId, canPair else { return }
        let sentCode = code
        let sentName = TvLogic.cleanName(name)
        busy = true
        pairError = nil
        message = nil
        do {
            try await server().claimTvPairing(propertyId: house, code: sentCode, name: sentName)
        } catch {
            pairError = describe(error)
            busy = false
            return
        }
        busy = false
        code = ""
        name = ""
        message = "TV collegata: tra pochi secondi lascia la schermata del codice."
        await refresh()
    }

    func askRename(_ device: TvDevice) {
        renaming = device
        renameDraft = device.name
        dialogError = nil
    }

    func renameDraftChanged(_ input: String) {
        renameDraft = String(input.prefix(TvLogic.nameMax))
        dialogError = nil
    }

    func askRemove(_ device: TvDevice) {
        removing = device
        dialogError = nil
    }

    func dismissDialog() {
        if busy { return }
        renaming = nil
        removing = nil
        dialogError = nil
    }

    func confirmRename() async {
        guard let device = renaming, TvLogic.isNameValid(renameDraft), !busy else { return }
        let newName = TvLogic.cleanName(renameDraft)
        beginAction()
        do {
            try await server().renameTvDevice(tvId: device.tvId, name: newName)
            replaceDevices { list in
                list.map { item in
                    var copy = item
                    if copy.tvId == device.tvId { copy.name = newName }
                    return copy
                }
            }
            renaming = nil
        } catch {
            dialogError = describe(error)
        }
        busy = false
    }

    func confirmRemove() async {
        guard let device = removing, !busy else { return }
        beginAction()
        do {
            try await server().revokeTvDevice(tvId: device.tvId)
            replaceDevices { list in list.filter { $0.tvId != device.tvId } }
            removing = nil
        } catch {
            dialogError = describe(error)
        }
        busy = false
    }

    private func beginAction() {
        busy = true
        dialogError = nil
        message = nil
    }

    private func replaceDevices(_ change: ([TvDevice]) -> [TvDevice]) {
        listVersion += 1
        loading = false
        devices = devices.map(change)
    }

    private func refresh() async {
        guard let house = propertyId else { return }
        // Le anteprime non hanno un server: l'elenco resta quello dato.
        if isPreview { return }
        listVersion += 1
        let version = listVersion
        loading = true
        loadError = nil
        do {
            let result = try await server().listTvDevices(propertyId: house)
            if version == listVersion { devices = result }
        } catch is CancellationError {
            // La vista è uscita: niente errore da mostrare.
        } catch {
            if version == listVersion { loadError = describe(error) }
        }
        if version == listVersion { loading = false }
    }

    private func describe(_ error: Error) -> String {
        guard let code = functionsErrorCodeName(error) else { return TvLogic.genericError }
        return TvLogic.errorMessage(
            code: code, message: (error as NSError).localizedDescription, details: functionsErrorDetails(error))
    }
}
