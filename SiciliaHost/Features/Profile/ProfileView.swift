import FirebaseAuth
import SwiftUI
import UserNotifications

/// Impostazioni (ex «Profilo», `ProfileScreen.kt`): intestazione con nome modificabile, Collaboratori in evidenza (apre il
/// suo sottomenù), poi un pulsante grande per categoria (Le mie case, Calendari, Notifiche, Guida, Privacy e sicurezza,
/// Account) che apre le sue voci, e in fondo la versione.
/// Non portati perché non esistono su iPhone: la riga diagnostica del Fold e il widget Cactus.
struct ProfileView: View {
    let roleLabel: String
    let scope: AccessScope?
    let onBack: () -> Void
    let onHouse: (String) -> Void
    let onPrivacy: () -> Void
    let onCollaborators: () -> Void
    let onReplayTour: () -> Void
    let onLogout: () -> Void
    /// Falso nell'anteprima con dati dimostrativi: lì non c'è un account da eliminare.
    var showsAccountActions = true

    @State private var model = ProfileModel()
    /// Nil = il menu.
    @State private var openSection: ProfileSection?
    @State private var editingName = false
    @State private var calendarHouse: CalendarHouse?
    @State private var notificationsDenied = false
    @State private var leaving = false
    @State private var confirmLogout = false
    @State private var confirmClearRecords = false
    @State private var clearFailed = false
    @Environment(\.openURL) private var openURL

    private var email: String { Auth.auth().currentUser?.email ?? "Account sconosciuto" }

    var body: some View {
        let sections = ProfileSection.visible(managedCount: calendarItems.count)
        let shown = openSection.flatMap { sections.contains($0) ? $0 : nil }
        VStack(spacing: 0) {
            // Dentro una categoria la freccia torna al menu, non esce dalle impostazioni.
            CompactTopBar(title: shown?.title ?? "Impostazioni", onBack: {
                if shown != nil { openSection = nil } else { onBack() }
            })
            ScrollView {
                VStack(alignment: .leading, spacing: Dimens.itemSpacing) {
                    if let shown {
                        sectionContent(shown)
                    } else {
                        header

                        // Collaboratori in primo piano, subito sotto l'intestazione.
                        CollaboratorsCard(summary: collaboratorsSummary(collaboratorsOverview(scope)), action: onCollaborators)

                        HubGrid(
                            entries: sections, title: { $0.title }, systemImage: { $0.systemImage },
                            preview: {
                                profilePreview($0, houseNames: houseItems.map(\.title), managedCount: calendarItems.count,
                                               notificationsOn: !notificationsDenied, email: email)
                            },
                            onOpen: { openSection = $0 })

                        Text("SiciliaHost \(appVersion)")
                            .appStyle(.labelSmall).foregroundStyle(Theme.onSurfaceVariant)
                            .padding(.top, Dimens.sectionSpacing)
                    }
                }
                .frame(maxWidth: 400, alignment: .leading)
                .padding(Dimens.screenPadding)
                .frame(maxWidth: .infinity)
            }
            .id(shown?.rawValue ?? "menu")
        }
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
        .task { await refreshNotificationState() }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.willEnterForegroundNotification)) { _ in
            Task { await refreshNotificationState() }
        }
        .confirmationDialog("Schede non inviate", isPresented: $confirmLogout, titleVisibility: .visible) {
            Button("Esci e cancella", role: .destructive) { logout() }
            Button("Annulla", role: .cancel) {}
        } message: {
            Text("Su questo telefono ci sono schede del check-in mai inviate. Uscendo verranno cancellate.")
        }
        .confirmationDialog("Cancellare le schede?", isPresented: $confirmClearRecords, titleVisibility: .visible) {
            Button("Cancella", role: .destructive) {
                ReceiptFiles.clear()
                do {
                    try GuestRecordStore.shared.clear()
                } catch {
                    clearFailed = true
                }
            }
            Button("Annulla", role: .cancel) {}
        } message: {
            Text("Cancelliamo da questo telefono tutte le schede del check-in, anche quelle mai inviate. Le credenziali restano.")
        }
        .alert("Non sono riuscito a cancellare le schede. Riprova.", isPresented: $clearFailed) {
            Button("OK", role: .cancel) {}
        }
        .sheet(item: $calendarHouse) { house in
            IcalExportSheet(house: house) { calendarHouse = nil }
        }
        .sheet(isPresented: $editingName, onDismiss: { model.error = nil }) {
            EditNameSheet(model: model) { editingName = false }
        }
    }

    @ViewBuilder
    private func sectionContent(_ section: ProfileSection) -> some View {
        switch section {
        case .cases:
            SettingsGroup(items: houseItems, emptyText: "Nessuna casa.")
        case .calendari:
            // Il calendario da incollare su Airbnb e Booking, uno per casa che l'utente gestisce.
            SettingsGroup(items: calendarItems)
        case .notifiche:
            SettingsGroup(items: notificationItems)
        case .guida:
            SettingsGroup(items: [
                SettingsItem(systemImage: "play.rectangle", title: "Rivedi la presentazione") {
                    OnboardingController.shared.introRequested = true
                },
                SettingsItem(systemImage: "safari", title: "Rivedi il tour", action: onReplayTour),
            ])
        case .privacy:
            SettingsGroup(items: [
                SettingsItem(systemImage: "lock.shield", title: "Come proteggiamo i tuoi dati", action: onPrivacy),
                SettingsItem(
                    systemImage: "trash", title: "Schede del check-in su questo telefono",
                    subtitle: "Le schede degli ospiti restano solo qui. Tocca per cancellarle tutte."
                ) { confirmClearRecords = true },
            ])
        case .account:
            SettingsGroup(items: [
                SettingsItem(systemImage: "rectangle.portrait.and.arrow.right", title: "Esci", enabled: !leaving) {
                    guard !leaving else { return }
                    // Nel dubbio (archivio illeggibile) si chiede conferma: uscendo le schede si cancellano.
                    if GuestRecordStore.shared.hasUnsent() {
                        confirmLogout = true
                    } else {
                        logout()
                    }
                },
            ])
            if showsAccountActions {
                AccountActionsSection(scope: scope, onDeleted: onLogout)
            }
        }
    }

    /// Uscita confermata (o senza schede da inviare): le schede del check-in si cancellano tutte, poi si esce
    /// (`signOutDiscardingAssistant(wipeUnsentCheckin = true)` dell'Android).
    private func logout() {
        guard !leaving else { return }
        leaving = true
        ReceiptFiles.clear()
        try? GuestRecordStore.shared.clear()
        onLogout()
    }

    private var header: some View {
        HStack(spacing: 12) {
            Text(String((model.displayName.trimmed.isEmpty ? email : model.displayName).prefix(1)).uppercased())
                .appStyle(.titleLarge)
                .foregroundStyle(Theme.onPrimaryContainer)
                .frame(width: 56, height: 56)
                .background(Circle().fill(Theme.primaryContainer))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 1) {
                Text(model.displayName.trimmed.isEmpty ? "Aggiungi il tuo nome" : model.displayName)
                    .appStyle(.titleMedium).foregroundStyle(Theme.onSurface).lineLimit(2)
                Text(email).appStyle(.bodySmall).foregroundStyle(Theme.onSurface).lineLimit(2)
                if !roleLabel.isEmpty {
                    Text(roleLabel).appStyle(.labelSmall).foregroundStyle(Theme.onSurfaceVariant).lineLimit(2)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Button {
                model.error = nil
                editingName = true
            } label: {
                Image(systemName: "pencil").frame(width: Dimens.controlHeight, height: Dimens.controlHeight)
            }
            .buttonStyle(.appIcon)
            .accessibilityLabel("Modifica il nome")
        }
    }

    private var houseItems: [SettingsItem] {
        (scope.map(houseRows) ?? []).map { row in
            SettingsItem(
                systemImage: "building.2", title: row.name,
                subtitle: [row.roleLabel, row.permissionsText].compactMap { $0 }.joined(separator: " · ")
            ) { onHouse(row.propertyId) }
        }
    }

    private var calendarItems: [SettingsItem] {
        (scope?.managed ?? [])
            .sorted { $0.name.lowercased() < $1.name.lowercased() }
            .map { property in
                let name = property.name.trimmed.isEmpty ? "Casa senza nome" : property.name
                return SettingsItem(
                    systemImage: "calendar", title: "Calendario di \(name)",
                    subtitle: "Per Airbnb e Booking: prenotazioni del sito e date bloccate"
                ) { calendarHouse = CalendarHouse(id: property.id, name: name) }
            }
    }

    private var notificationItems: [SettingsItem] {
        var items: [SettingsItem] = []
        if notificationsDenied {
            items.append(SettingsItem(
                systemImage: "bell.slash", title: "Le notifiche sono disattivate",
                subtitle: "Attivale dalle impostazioni del telefono per non perdere prenotazioni e avvisi."
            ) { openNotificationSettings() })
        }
        items.append(SettingsItem(
            systemImage: "bell", title: "Impostazioni notifiche",
            subtitle: "Nuove prenotazioni, importi da inserire, avvisi dal sito e promemoria Booking"
        ) { openNotificationSettings() })
        return items
    }

    private var appVersion: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
    }

    private func refreshNotificationState() async {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        notificationsDenied = settings.authorizationStatus == .denied
    }

    private func openNotificationSettings() {
        if let url = URL(string: UIApplication.openNotificationSettingsURLString) { openURL(url) }
    }
}

private extension ProfileSection {
    /// L'icona di ogni categoria nel menu.
    var systemImage: String {
        switch self {
        case .cases: return "building.2"
        case .calendari: return "calendar"
        case .notifiche: return "bell"
        case .guida: return "safari"
        case .privacy: return "lock.shield"
        case .account: return "person.crop.circle"
        }
    }
}

/// Riga toccabile con titolo e sottotitolo (`NavRow` dell'Android).
struct NavRow: View {
    let title: String
    let subtitle: String?
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 1) {
                Text(title).appStyle(.bodyLarge).foregroundStyle(Theme.onSurface).lineLimit(2)
                if let subtitle, !subtitle.isEmpty {
                    Text(subtitle).appStyle(.bodySmall).foregroundStyle(Theme.onSurfaceVariant).lineLimit(3)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(Dimens.cardPadding)
            .appCard()
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

private struct EditNameSheet: View {
    let model: ProfileModel
    let onClose: () -> Void
    @State private var text = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Il tuo nome").appStyle(.titleLarge).foregroundStyle(Theme.onSurface)
            Text("Lo vedono i collaboratori delle tue case al posto dell'email.")
                .appStyle(.bodySmall).foregroundStyle(Theme.onSurfaceVariant)
            AppTextField(
                label: "Nome", text: $text,
                supporting: "\(cleanDisplayName(text).count)/\(displayNameMax)",
                error: model.error, capitalization: .words
            )
            .disabled(model.isSaving)
            .onChange(of: text) { _, _ in model.error = nil }
            HStack {
                Button("Annulla", action: onClose).buttonStyle(.appText).disabled(model.isSaving)
                Spacer()
                Button(model.isSaving ? "Salvataggio…" : "Salva") {
                    Task { if await model.saveDisplayName(text) { onClose() } }
                }
                .buttonStyle(.appPrimary)
                .disabled(model.isSaving)
            }
            Spacer(minLength: 0)
        }
        .padding(Dimens.screenPadding + 4)
        .presentationDetents([.medium])
        .onAppear { text = model.displayName }
    }
}
