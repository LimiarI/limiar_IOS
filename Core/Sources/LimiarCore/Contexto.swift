import Foundation

/// Parte do dia. Os nomes batem com os horários dos lembretes.
public enum Faixa: Int, CaseIterable, Equatable {
    case madrugada, manha, tarde, noite

    public static func de(_ data: Date, calendario: Calendar = .current) -> Faixa {
        switch calendario.component(.hour, from: data) {
        case 0..<5: return .madrugada
        case 5..<12: return .manha
        case 12..<18: return .tarde
        default: return .noite
        }
    }

    public var nome: String { ["Madrugada", "Manhã", "Tarde", "Noite"][rawValue] }
    public var quando: String { ["de madrugada", "de manhã", "à tarde", "à noite"][rawValue] }
    /// Palavra que um plano usa para falar desta faixa.
    public var chave: String { ["madrugada", "manhã", "tarde", "noite"][rawValue] }
}

extension Registro {
    /// A vontade baixou: menor que no começo, ou calma no fim.
    public var baixou: Bool {
        if let antes, let depois { return depois < antes }
        return depois == 0
    }
}

/// O que o histórico já diz sobre o momento de agora, para o mesmo hábito.
/// Contagem simples, sem servidor: só o que a pessoa anotou.
public struct Contexto: Equatable {
    public enum Nivel: Int, Equatable { case nenhum, cauteloso, firme }

    public let faixa: Faixa
    public let recaidas: Int
    public let vencidas: Int
    /// O que foi seguido de queda na vontade, do que mais aparece para o que menos.
    public let ajudou: [String]
    public let ajudouNestaFaixa: Bool
    public let diasSeguidosComRecaida: Int

    public var momentos: Int { recaidas + vencidas }
    public var nivel: Nivel { momentos >= 6 ? .firme : (momentos >= 3 ? .cauteloso : .nenhum) }

    public init(registros todos: [Registro], habito: String, faixa: Faixa, agora: Date,
                calendario: Calendar = .current) {
        self.faixa = faixa
        let doHabito = todos.filter { $0.habito == habito && $0.tipo != .novo }
        let naFaixa = doHabito.filter { Faixa.de($0.data, calendario: calendario) == faixa }
        recaidas = naFaixa.filter { $0.tipo == .recaida }.count
        vencidas = naFaixa.filter { $0.tipo == .vitoria }.count

        let nela = Contexto.ranking(naFaixa)
        if nela.isEmpty {
            ajudou = Contexto.ranking(doHabito)
            ajudouNestaFaixa = false
        } else {
            ajudou = nela
            ajudouNestaFaixa = true
        }

        let dias = Set(naFaixa.filter { $0.tipo == .recaida }.map { Dia.chave($0.data, calendario: calendario) })
        var seguidos = 0
        var dia = calendario.startOfDay(for: agora)
        if !dias.contains(Dia.chave(dia, calendario: calendario)) {
            dia = calendario.date(byAdding: .day, value: -1, to: dia) ?? dia
        }
        while dias.contains(Dia.chave(dia, calendario: calendario)) {
            seguidos += 1
            guard let anterior = calendario.date(byAdding: .day, value: -1, to: dia) else { break }
            dia = anterior
        }
        diasSeguidosComRecaida = seguidos
    }

    /// Só conta o que veio com queda da vontade.
    static func ranking(_ registros: [Registro]) -> [String] {
        let usos = registros.filter { $0.tipo == .vitoria && $0.baixou }
            .flatMap { $0.ajudou ?? [] }
            .reduce(into: [String: Int]()) { $0[$1, default: 0] += 1 }
        return usos.sorted { $0.value != $1.value ? $0.value > $1.value : $0.key < $1.key }
            .prefix(2).map(\.key)
    }

    private var listaAjudou: String {
        ajudou.map { $0.lowercased() }.joined(separator: " e ")
    }

    private var vezes: String { vencidas == 1 ? "1 vez" : "\(vencidas) vezes" }

    private var frequencia: String? {
        switch nivel {
        case .nenhum: return nil
        case .cauteloso: return "Você anotou \(momentos) momentos difíceis \(faixa.quando)."
        case .firme: return "Momentos difíceis \(faixa.quando) aparecem com frequência nos seus registros."
        }
    }

    /// Frases do SOS. Vazio enquanto não houver o que dizer com segurança.
    public func linhasSOS() -> [String] {
        var linhas: [String] = []
        if vencidas >= 1 { linhas.append("Você já venceu a vontade \(vezes) \(faixa.quando).") }
        if let frequencia { linhas.append(frequencia) }
        if !ajudou.isEmpty {
            linhas.append(ajudouNestaFaixa
                ? "Quando a vontade baixou, você escolheu \(listaAjudou). Quer tentar agora?"
                : "Já ajudou você: \(listaAjudou). Quer tentar agora?")
        }
        return linhas
    }

    /// Uma só frase, para o primeiro passo do SOS.
    public func linhaCurta() -> String? {
        if !ajudou.isEmpty {
            return ajudouNestaFaixa
                ? "Quando a vontade baixou, você escolheu \(listaAjudou)."
                : "Já ajudou você: \(listaAjudou)."
        }
        return vencidas >= 1 ? "Você já venceu a vontade \(vezes) \(faixa.quando)." : nil
    }

    /// Frases logo depois de uma recaída. Sem causas, só o que foi anotado.
    public func linhasRecaida() -> [String] {
        var linhas: [String] = []
        if diasSeguidosComRecaida >= 2 {
            linhas.append("Houve recaída \(faixa.quando) em \(diasSeguidosComRecaida) dias seguidos.")
        } else if nivel != .nenhum {
            linhas.append("Você anotou \(momentos) momentos difíceis \(faixa.quando).")
        }
        if !ajudou.isEmpty { linhas.append("O que ajudou das últimas vezes: \(listaAjudou).") }
        return linhas
    }

    public func convitePlano() -> String? {
        nivel == .nenhum ? nil : "Você anotou \(momentos) momentos difíceis \(faixa.quando). Que tal um plano para esse horário?"
    }

    /// Faixas com momentos suficientes para avisar antes.
    public static func frequentes(registros: [Registro], habito: String, calendario: Calendar = .current) -> [Faixa] {
        let doHabito = registros.filter { $0.habito == habito && $0.tipo != .novo }
        return Faixa.allCases.filter { faixa in
            doHabito.filter { Faixa.de($0.data, calendario: calendario) == faixa }.count >= 3
        }
    }

    /// A faixa com mais momentos, se houver ao menos 3 e ela passar das demais.
    public static func maisFrequente(registros: [Registro], habito: String, calendario: Calendar = .current) -> Faixa? {
        let doHabito = registros.filter { $0.habito == habito && $0.tipo != .novo }
        let contagens = Faixa.allCases.map { faixa in
            (faixa, doHabito.filter { Faixa.de($0.data, calendario: calendario) == faixa }.count)
        }.sorted { $0.1 > $1.1 }
        guard let primeira = contagens.first, primeira.1 >= 3 else { return nil }
        if contagens.count > 1, contagens[1].1 == primeira.1 { return nil }
        return primeira.0
    }
}

/// Resumo dos últimos 7 dias em frases. Só o que os registros sustentam.
public enum Revisao {
    public static func linhas(registros todos: [Registro], habito: String, agora: Date,
                              calendario: Calendar = .current) -> [String] {
        let hoje = calendario.startOfDay(for: agora)
        guard let inicio = calendario.date(byAdding: .day, value: -6, to: hoje),
              let inicioAnterior = calendario.date(byAdding: .day, value: -13, to: hoje) else { return [] }
        let doHabito = todos.filter { $0.habito == habito }
        let semana = doHabito.filter { $0.data >= inicio }
        let anterior = doHabito.filter { $0.data >= inicioAnterior && $0.data < inicio }

        var linhas: [String] = []
        let dificeis = semana.filter { $0.tipo != .novo }
        let porFaixa = Faixa.allCases.map { faixa in
            (faixa, dificeis.filter { Faixa.de($0.data, calendario: calendario) == faixa }.count)
        }.sorted { $0.1 > $1.1 }
        var faixa: Faixa?
        if let topo = porFaixa.first, topo.1 >= 3, porFaixa[1].1 < topo.1 {
            faixa = topo.0
            linhas.append("Você anotou mais momentos difíceis \(topo.0.quando).")
        }
        let acoes = Contexto.ranking(semana)
        if let primeira = acoes.first {
            linhas.append("\(primeira) foi uma das estratégias que mais ajudaram.")
            let lugar = faixa.map { " \($0.quando)" } ?? ""
            linhas.append("Na próxima semana, experimente \(primeira.lowercased())\(lugar).")
        }
        let atual = medidas(semana)
        let antes = medidas(anterior)
        if atual.total >= 2, antes.total >= 2 {
            linhas.append("A vontade baixou em \(atual.baixou) de \(atual.total); na semana anterior, em \(antes.baixou) de \(antes.total).")
        }
        return linhas
    }

    private static func medidas(_ registros: [Registro]) -> (baixou: Int, total: Int) {
        let medidos = registros.filter { $0.tipo == .vitoria && $0.antes != nil && $0.depois != nil }
        return (medidos.filter(\.baixou).count, medidos.count)
    }
}
