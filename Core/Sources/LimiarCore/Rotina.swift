import Foundation

/// Um aviso do dia.
public struct Lembrete: Equatable {
    public enum Tipo: Equatable { case antes, humor, boas, ofensiva }

    public let hora: Int
    public let minuto: Int
    public let tipo: Tipo

    public init(hora: Int, minuto: Int, tipo: Tipo) {
        self.hora = hora
        self.minuto = minuto
        self.tipo = tipo
    }
}

public enum Agenda {
    public static let porDia = 4
    /// 14 dias cheios mais os reforços cabem nos 64 avisos que o iOS guarda.
    public static let diasCheios = 14
    /// Um aviso leve nestes dias, para quem ficou um tempo sem abrir.
    public static let reforcos = [16, 21, 30, 45, 60]

    /// Os horários difíceis vêm primeiro; o resto entra enquanto houver espaço.
    public static func dia(dificeis: [(hora: Int, minuto: Int)], frase: Bool, boas: Bool, ofensiva: Bool) -> [Lembrete] {
        var lista = dificeis.map { Lembrete(hora: $0.hora, minuto: $0.minuto, tipo: .antes) }
        // Com aviso cedo, o das 8 h ficaria colado nele.
        if frase && !dificeis.contains(where: { $0.hora == 7 }) { lista.append(Lembrete(hora: 8, minuto: 0, tipo: .humor)) }
        if boas { lista.append(Lembrete(hora: 15, minuto: 0, tipo: .boas)) }
        if frase && ofensiva { lista.append(Lembrete(hora: 22, minuto: 0, tipo: .ofensiva)) }
        return Array(lista.prefix(porDia))
    }
}

public enum RegraDaOnda {
    /// Conta como atravessada quando a pessoa ficou ao menos este tempo no SOS.
    public static let tempoMinimo: TimeInterval = 60
}

/// Os últimos 7 dias, contando hoje.
public struct Semana: Equatable {
    public let ondas: Int
    public let medidas: Int
    public let baixou: Int
    public let sos: Int
    public let diasBons: Int
    public let anotacoes: Int

    public var vazia: Bool { ondas == 0 && sos == 0 && diasBons == 0 && anotacoes == 0 }

    public init(registros: [Registro], sos: [Date], diasBons: Set<String>, agora: Date, calendario: Calendar = .current) {
        let inicio = calendario.date(byAdding: .day, value: -6, to: calendario.startOfDay(for: agora)) ?? agora
        let recentes = registros.filter { $0.data >= inicio }
        let vitorias = recentes.filter { $0.tipo == .vitoria }
        let medidos = vitorias.filter { $0.antes != nil && $0.depois != nil }
        ondas = vitorias.count
        medidas = medidos.count
        baixou = medidos.filter { ($0.depois ?? 0) < ($0.antes ?? 0) }.count
        self.sos = sos.filter { $0 >= inicio }.count
        anotacoes = recentes.filter { $0.tipo != .vitoria && $0.informa }.count
        let primeiro = Dia.chave(inicio, calendario: calendario)
        self.diasBons = diasBons.filter { $0 >= primeiro }.count
    }
}
