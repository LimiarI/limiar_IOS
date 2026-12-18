import AppIntents

/// Toque na pílula SOS do widget pequeno: abre o app já no SOS.
/// O widget pequeno só aceita um link; o botão com ação resolve.
struct AbrirSOSIntent: AppIntent {
    static var title: LocalizedStringResource = "SOS: Enfrentando um impulso"
    static var openAppWhenRun: Bool = true

    static let grupo = "group.app.limiar"
    static let chave = "destinoPendente"

    func perform() async throws -> some IntentResult {
        UserDefaults(suiteName: Self.grupo)?.set("sos", forKey: Self.chave)
        return .result()
    }
}
