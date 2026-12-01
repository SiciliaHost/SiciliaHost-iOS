import SwiftUI

// Menu a griglia delle schermate lunghe (scheda casa, Finanze, Impostazioni), `ui/common/Hub.kt`: pulsanti grandi,
// ognuno con l'anteprima dei dati più rilevanti della sua sezione, che apre la sezione a tutta pagina. L'app è solo
// per iPhone: niente disposizione a due pannelli.

/// Un pulsante grande del menu.
struct HubTile: View {
    let title: String
    let systemImage: String
    let preview: HubPreview
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 8) {
                    Image(systemName: systemImage)
                        .font(.system(size: Dimens.iconSmall, weight: .semibold))
                        .foregroundStyle(Theme.primary)
                        .frame(width: 36, height: 36)
                        .background(Circle().fill(Theme.primary.opacity(0.14)))
                        .accessibilityHidden(true)
                    Text(title).appStyle(.titleSmall).foregroundStyle(Theme.onSurface)
                        .lineLimit(2)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                ForEach(Array(preview.lines.enumerated()), id: \.offset) { _, line in
                    Text(line).appStyle(.bodySmall).foregroundStyle(Theme.onSurfaceVariant).lineLimit(2)
                }
                if let alert = preview.alert {
                    Text(alert).appStyle(.labelMedium).foregroundStyle(Theme.secondary).lineLimit(2)
                }
            }
            .multilineTextAlignment(.leading)
            .padding(Dimens.cardPadding)
            // Le due colonne di una riga hanno la stessa altezza.
            .frame(maxWidth: .infinity, minHeight: 128, maxHeight: .infinity, alignment: .topLeading)
            .appCard()
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }
}

/// La griglia dei pulsanti. Colonne adattive, più larghe coi caratteri grandi: al massimo resta una colonna leggibile.
struct HubGrid<Entry: Hashable>: View {
    let entries: [Entry]
    let title: (Entry) -> String
    let systemImage: (Entry) -> String
    let preview: (Entry) -> HubPreview
    let onOpen: (Entry) -> Void

    @ScaledMetric(relativeTo: .body) private var scaledWidth: CGFloat = 150

    var body: some View {
        LazyVGrid(
            columns: [GridItem(.adaptive(minimum: min(max(scaledWidth, 150), 300)), spacing: Dimens.itemSpacing, alignment: .top)],
            alignment: .leading, spacing: Dimens.itemSpacing
        ) {
            ForEach(entries, id: \.self) { entry in
                HubTile(title: title(entry), systemImage: systemImage(entry), preview: preview(entry)) { onOpen(entry) }
            }
        }
    }
}
