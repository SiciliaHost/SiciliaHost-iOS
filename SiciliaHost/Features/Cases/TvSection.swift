import SwiftUI

/// Le TV della casa (`TvSection.kt`): collegarne una con il codice che mostra, rinominarla, rimuoverla. Solo per chi
/// gestisce la casa (la sezione non compare agli altri, e le callable lo ricontrollano).
struct TvSection: View {
    let propertyId: String
    let model: TvModel

    var body: some View {
        SectionNote(text: "Sulla TV con il launcher SiciliaHost compare un codice di 6 caratteri: scrivilo qui per collegarla a questa casa.")
            // Si rilegge a ogni ingresso nella sezione (l'ultima connessione cambia).
            .task(id: propertyId) { await model.load(propertyId) }
            .sheet(item: Binding(get: { model.renaming }, set: { if $0 == nil { model.dismissDialog() } })) { _ in
                RenameTvSheet(model: model)
            }
        AppTextField(
            label: "Codice sulla TV",
            text: Binding(get: { model.code }, set: { model.codeChanged($0) }),
            error: TvLogic.codeError(model.code), keyboard: .asciiCapable, capitalization: .characters)
            .autocorrectionDisabled()
            .disabled(model.busy)
        AppTextField(
            label: "Nome della TV (es. Soggiorno)",
            text: Binding(get: { model.name }, set: { model.nameChanged($0) }))
            .disabled(model.busy)
        if let error = model.pairError { errorText(error) }
        Button {
            Task { await model.pair() }
        } label: {
            Text("Collega TV").frame(maxWidth: .infinity)
        }
        .buttonStyle(.appPrimary)
        .disabled(!model.canPair)
        if let message = model.message { Text(message).appStyle(.bodySmall).foregroundStyle(Theme.primary) }

        SubsectionTitle(text: "TV di questa casa")
            .sheet(item: Binding(get: { model.removing }, set: { if $0 == nil { model.dismissDialog() } })) { device in
                RemoveTvSheet(model: model, device: device)
            }
        if let error = model.loadError { errorText(error) }
        if let devices = model.devices {
            if devices.isEmpty {
                SectionNote(text: "Nessuna TV collegata.")
            } else {
                ForEach(devices) { device in
                    if device.id != devices.first?.id { Divider() }
                    row(device)
                }
            }
        } else if model.loading {
            ProgressView()
        }
        if model.devices != nil || model.loadError != nil {
            Button(model.loading ? "Aggiornamento…" : "Aggiorna elenco") {
                Task { await model.load(propertyId) }
            }
            .buttonStyle(.appText)
            .disabled(model.loading || model.busy)
        }
    }

    private func row(_ device: TvDevice) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(device.name.trimmed.isEmpty ? "TV" : device.name)
                .appStyle(.titleSmall).foregroundStyle(Theme.onSurface).lineLimit(2)
            Text([TvLogic.lastSeenLabel(device.lastSeenAt, now: millisFromDate(Date())), device.deviceModel]
                .compactMap { $0 }.joined(separator: " · "))
                .appStyle(.bodySmall).foregroundStyle(Theme.onSurfaceVariant)
            HStack(spacing: 8) {
                Button("Rinomina") { model.askRename(device) }.buttonStyle(.appText)
                Button("Rimuovi TV") { model.askRemove(device) }.buttonStyle(.appText(color: Theme.error))
            }
            .disabled(model.busy)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func errorText(_ text: String) -> some View {
        Text(text).appStyle(.bodySmall).foregroundStyle(Theme.error)
    }
}

private struct RenameTvSheet: View {
    let model: TvModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                Text("Rinomina TV").appStyle(.headlineSmall).foregroundStyle(Theme.onSurface)
                AppTextField(label: "Nome della TV",
                             text: Binding(get: { model.renameDraft }, set: { model.renameDraftChanged($0) }))
                    .disabled(model.busy)
                if let error = model.dialogError { Text(error).appStyle(.bodySmall).foregroundStyle(Theme.error) }
                HStack {
                    Spacer()
                    Button("Annulla") { model.dismissDialog() }.buttonStyle(.appText).disabled(model.busy)
                    Button(model.busy ? "Salvataggio…" : "Salva") { Task { await model.confirmRename() } }
                        .buttonStyle(.appText)
                        .disabled(model.busy || !TvLogic.isNameValid(model.renameDraft))
                }
            }
            .padding(20)
        }
        .presentationDetents([.medium, .large])
        .interactiveDismissDisabled(model.busy)
    }
}

private struct RemoveTvSheet: View {
    let model: TvModel
    let device: TvDevice

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                Text("Rimuovere la TV?").appStyle(.headlineSmall).foregroundStyle(Theme.onSurface)
                Text("«\(device.name.trimmed.isEmpty ? "TV" : device.name)» non sarà più collegata a questa casa. Per usarla di nuovo servirà un nuovo codice.")
                    .appStyle(.bodyMedium).foregroundStyle(Theme.onSurface)
                if let error = model.dialogError { Text(error).appStyle(.bodySmall).foregroundStyle(Theme.error) }
                HStack {
                    Spacer()
                    Button("Annulla") { model.dismissDialog() }.buttonStyle(.appText).disabled(model.busy)
                    Button(model.busy ? "Rimozione…" : "Rimuovi TV") { Task { await model.confirmRemove() } }
                        .buttonStyle(.appText(color: Theme.error))
                        .disabled(model.busy)
                }
            }
            .padding(20)
        }
        .presentationDetents([.medium])
        .interactiveDismissDisabled(model.busy)
    }
}
