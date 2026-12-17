import Foundation

/// Um intervalo livre que já terminou.
public struct Periodo: Codable, Equatable {
    public var inicio: Date
    public var fim: Date

    public var duracao: TimeInterval { max(0, fim.timeIntervalSince(inicio)) }
}

/// Contagem de um hábito. Só guarda datas, por isso o tempo segue certo com o app fechado.
public struct Contagem: Codable, Equatable {
    public private(set) var inicio: Date
    public private(set) var periodos: [Periodo] = []

    public init(inicio: Date) {
        self.inicio = inicio
    }

    public func atual(em agora: Date) -> TimeInterval {
        max(0, agora.timeIntervalSince(inicio))
    }

    public func recorde(em agora: Date) -> TimeInterval {
        max(atual(em: agora), periodos.map(\.duracao).max() ?? 0)
    }

    /// Soma de tudo: uma recaída nunca apaga o que já foi vivido.
    public func total(em agora: Date) -> TimeInterval {
        periodos.reduce(atual(em: agora)) { $0 + $1.duracao }
    }

    public mutating func recair(em agora: Date) {
        let momento = max(agora, inicio)
        periodos.append(Periodo(inicio: inicio, fim: momento))
        inicio = momento
    }

    public var podeDesfazer: Bool { periodos.last?.fim == inicio }

    public mutating func desfazer() {
        guard podeDesfazer, let ultimo = periodos.popLast() else { return }
        inicio = ultimo.inicio
    }
}

public struct Marco: Equatable {
    public let segundos: TimeInterval
    public let nome: String
}

public enum Marcos {
    private static let dia: TimeInterval = 86_400

    /// Perto no começo, quando é mais difícil; cada vez mais longe depois.
    public static let todos: [Marco] =
        [Marco(segundos: 3_600, nome: "1 hora"),
         Marco(segundos: 10_800, nome: "3 horas"),
         Marco(segundos: 21_600, nome: "6 horas"),
         Marco(segundos: 43_200, nome: "12 horas")]
        + [1, 2, 3, 5, 7, 10, 14, 21, 30, 45, 60, 90, 120, 180, 270].map {
            Marco(segundos: TimeInterval($0) * dia, nome: $0 == 1 ? "1 dia" : "\($0) dias")
        }
        + [Marco(segundos: 365 * dia, nome: "1 ano"),
           Marco(segundos: 548 * dia, nome: "1 ano e meio"),
           Marco(segundos: 730 * dia, nome: "2 anos")]

    /// Próximo marco ainda não alcançado; nil depois do último.
    public static func proximo(depoisDe segundos: TimeInterval) -> Marco? {
        todos.first { $0.segundos > segundos }
    }

    public static func falta(para marco: Marco, desde segundos: TimeInterval) -> String {
        let resto = max(0, marco.segundos - segundos)
        if resto >= 172_800 { return "faltam \(Int((resto / dia).rounded(.up))) dias para \(marco.nome)" }
        if resto >= 3_600 { return "faltam \(Int((resto / 3_600).rounded(.up))) h para \(marco.nome)" }
        return "faltam \(max(1, Int((resto / 60).rounded(.up)))) min para \(marco.nome)"
    }
}

public enum Duracao {
    /// "12 dias", "1 dia", "5 h", "8 min".
    public static func curta(_ segundos: TimeInterval) -> String {
        let s = Int(max(0, segundos))
        if s >= 86_400 { return s / 86_400 == 1 ? "1 dia" : "\(s / 86_400) dias" }
        if s >= 3_600 { return "\(s / 3_600) h" }
        return "\(s / 60) min"
    }

    /// Horas, minutos e segundos dentro do dia: "07:12:05".
    public static func relogio(_ segundos: TimeInterval) -> String {
        let s = Int(max(0, segundos))
        return String(format: "%02d:%02d:%02d", s / 3_600 % 24, s / 60 % 60, s % 60)
    }
}
