import Foundation

/// Anteprima di un pulsante dei menu a griglia (`ui/common/Hub.kt`): righe brevi e, se serve attenzione, un avviso.
struct HubPreview: Equatable {
    let lines: [String]
    var alert: String? = nil
}
