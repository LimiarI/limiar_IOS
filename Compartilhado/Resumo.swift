import Foundation

/// Textos que o app e o widget dividem. Trocar aqui troca nos dois.
enum Rotulos {
    static let contador = "Seu progresso"
    static let semRecaida = "sem recaída"
    static let semRecaidaTitulo = "Sem recaída"
}

/// O mínimo que o widget precisa saber. Nada de hábitos, diário ou planos.
struct Resumo: Codable, Equatable {
    var inicio: Date?
    var tema: String
    var luz: String

    static let grupo = "group.app.limiar"
    private static let chave = "resumo"

    static func ler() -> Resumo {
        guard let bytes = UserDefaults(suiteName: grupo)?.data(forKey: chave),
              let resumo = try? JSONDecoder().decode(Resumo.self, from: bytes)
        else { return Resumo(inicio: nil, tema: "mare", luz: "claro") }
        return resumo
    }

    /// Devolve verdadeiro se algo mudou (para redesenhar o widget só quando preciso).
    @discardableResult
    func gravar() -> Bool {
        guard self != Resumo.ler(), let bytes = try? JSONEncoder().encode(self) else { return false }
        UserDefaults(suiteName: Resumo.grupo)?.set(bytes, forKey: Resumo.chave)
        return true
    }
}
