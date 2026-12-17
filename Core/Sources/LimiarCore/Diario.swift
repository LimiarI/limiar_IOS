import Foundation

public struct Registro: Codable, Equatable, Identifiable {
    public enum Tipo: String, Codable {
        case recaida, vitoria, novo
    }

    public var id: UUID
    public var data: Date
    public var tipo: Tipo
    public var habito: String
    public var emocao: [String]
    public var onde: [String]
    public var quem: [String]
    public var precisa: [String]
    public var pensamento: String
    // Opcionais: registros antigos continuam abrindo.
    /// Intensidade da vontade no SOS (0 = calma, 4 = demais).
    public var antes: Int?
    public var depois: Int?
    /// O que a pessoa fez naquela onda.
    public var ajudou: [String]?
    /// O que a pessoa responderia ao pensamento.
    public var resposta: String?

    /// Só registros com alguma informação entram nos padrões.
    /// Quando foi alterado, para sincronizar no futuro.
    public var atualizado: Date?

    public var informa: Bool { !emocao.isEmpty || !onde.isEmpty || tipo == .recaida }

    public init(id: UUID = UUID(), data: Date, tipo: Tipo, habito: String, emocao: [String] = [],
                onde: [String] = [], quem: [String] = [], precisa: [String] = [], pensamento: String = "",
                antes: Int? = nil, depois: Int? = nil, ajudou: [String]? = nil, resposta: String? = nil) {
        self.id = id
        self.data = data
        self.tipo = tipo
        self.habito = habito
        self.emocao = emocao
        self.onde = onde
        self.quem = quem
        self.precisa = precisa
        self.pensamento = pensamento
        self.antes = antes
        self.depois = depois
        self.ajudou = ajudou
        self.resposta = resposta
    }
}

public struct Plano: Codable, Equatable, Identifiable {
    public var id: UUID
    public var se: String
    public var entao: String
    public var ativo: Bool

    public init(id: UUID = UUID(), se: String, entao: String, ativo: Bool = true) {
        self.id = id
        self.se = se
        self.entao = entao
        self.ativo = ativo
    }
}

/// O que se repete nos registros. Só aparece a partir de três.
public struct Padroes: Equatable {
    public static let minimo = 3
    public static let faixas = ["6h", "10h", "14h", "18h", "22h", "2h"]

    /// Quantos registros caíram em cada faixa de quatro horas.
    public let porHorario: [Int]
    public let emocoes: [(nome: String, vezes: Int)]
    public let lugares: [(nome: String, vezes: Int)]

    public var pico: Int { porHorario.indices.max { porHorario[$0] < porHorario[$1] } ?? 0 }

    /// Só há horário de destaque quando ele se repete e pesa bastante no total.
    public var temPico: Bool {
        let maior = porHorario.max() ?? 0
        let soma = porHorario.reduce(0, +)
        return maior >= 2 && maior * 10 >= soma * 4
    }

    public init?(registros todos: [Registro], calendario: Calendar = .current) {
        let registros = todos.filter(\.informa)
        guard registros.count >= Padroes.minimo else { return nil }
        var horas = Array(repeating: 0, count: Padroes.faixas.count)
        for r in registros {
            // As faixas começam às 4 h: 4–8 é "6h", ..., 0–4 é "2h".
            let hora = calendario.component(.hour, from: r.data)
            horas[((hora + 20) % 24) / 4] += 1
        }
        porHorario = horas
        emocoes = Padroes.contar(registros.flatMap(\.emocao))
        lugares = Padroes.contar(registros.flatMap(\.onde))
    }

    private static func contar(_ nomes: [String]) -> [(nome: String, vezes: Int)] {
        Dictionary(grouping: nomes, by: { $0 })
            .map { (nome: $0.key, vezes: $0.value.count) }
            .sorted { $0.vezes != $1.vezes ? $0.vezes > $1.vezes : $0.nome < $1.nome }
    }

    public static func == (a: Padroes, b: Padroes) -> Bool {
        a.porHorario == b.porHorario
    }
}
