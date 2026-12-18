import Foundation

/// O que de `Dados` vai para a conta. O que é só deste aparelho (Face ID, hábito em tela,
/// convite do dia) fica de fora. `itens()` e `init(itens:)` são o caminho de ida e volta.
///
/// Cada coisa que pode mudar sozinha vira um item próprio (um registro, um plano, um dia),
/// para dois aparelhos offline não apagarem o trabalho um do outro. Só as configurações
/// ficam juntas, em poucos grupos. O contador não sobe como número: sobe o começo e cada
/// recaída, e é refeito ao voltar.
public struct DadosSync: Equatable {
    public var habitos: [String] = []
    public var motivos: [String] = []
    public var horarios: [String] = []
    public var gatilhos: [String] = []
    public var seProprio: String?
    public var entaoProprio: String?
    public var guiaConcluido = false
    public var habitoOutro: String?
    public var motivoProprio: String?
    public var alivio: [String]?

    public var nomePessoa: String?
    public var nomeDiscreto: Bool?
    public var contatoNome: String?
    public var contatoFone: String?

    public var tema: String?
    public var luz: String?
    public var avisoBoas: Bool?
    public var avisoFrase: Bool?
    public var textoDiscreto: Bool?
    public var avisoPadrao: Bool?

    public var boasExtras: [String]?
    public var boasOcultas: [String]?

    public var contagens: [String: Contagem]?
    public var registros: [Registro]?
    public var planos: [Plano]?
    public var ondas: [Date]?
    public var sos: [Date]?
    public var diasAtivos: Set<String>?
    public var diasRespirados: Set<String>?
    public var planoFeito: Set<String>?
    public var humor: [String: Int]?
    public var boas: [String: [String]]?
    public var alivioUsado: [String: [String]]?
    public var marcoCelebrado: [String: Double]?

    public init() {}

    // MARK: Ida: dados → itens

    public func itens() -> [String: Data] {
        var r: [String: Data] = [:]
        r["guia"] = Codificacao.dados(Guia(habitos: habitos, motivos: motivos, horarios: horarios,
                                           gatilhos: gatilhos, seProprio: seProprio, entaoProprio: entaoProprio,
                                           guiaConcluido: guiaConcluido, habitoOutro: habitoOutro,
                                           motivoProprio: motivoProprio, alivio: alivio))
        r["perfil"] = Codificacao.dados(Perfil(nomePessoa: nomePessoa, nomeDiscreto: nomeDiscreto,
                                               contatoNome: contatoNome, contatoFone: contatoFone))
        r["preferencias"] = Codificacao.dados(Preferencias(tema: tema, luz: luz, avisoBoas: avisoBoas,
                                                           avisoFrase: avisoFrase, textoDiscreto: textoDiscreto,
                                                           avisoPadrao: avisoPadrao))
        r["boasLista"] = Codificacao.dados(BoasLista(boasExtras: boasExtras, boasOcultas: boasOcultas))

        for registro in registros ?? [] {
            r["registro:" + registro.id.uuidString] = Codificacao.dados(registro)
        }
        if let planos {
            r["planos:marca"] = Codificacao.dados(true)
            r["planos:ordem"] = Codificacao.dados(planos.map { $0.id.uuidString })
            for plano in planos { r["plano:" + plano.id.uuidString] = Codificacao.dados(plano) }
        }
        for (habito, contagem) in contagens ?? [:] {
            r["contagem:" + habito] = Codificacao.dados(contagem.inicioOriginal)
            for fim in contagem.recaidas {
                r["recaida:" + habito + "|" + Self.milis(fim)] = Codificacao.dados(fim)
            }
        }
        for data in ondas ?? [] { r["onda:" + Self.milis(data)] = Codificacao.dados(data) }
        for data in sos ?? [] { r["sos:" + Self.milis(data)] = Codificacao.dados(data) }
        for dia in diasAtivos ?? [] { r["dia:ativo:" + dia] = Codificacao.dados(true) }
        for dia in diasRespirados ?? [] { r["dia:respirado:" + dia] = Codificacao.dados(true) }
        for dia in planoFeito ?? [] { r["dia:planoFeito:" + dia] = Codificacao.dados(true) }
        for (dia, nivel) in humor ?? [:] { r["humor:" + dia] = Codificacao.dados(nivel) }
        for (dia, nomes) in boas ?? [:] {
            for nome in nomes { r["boa:" + dia + "|" + nome] = Codificacao.dados(true) }
        }
        for (dia, nomes) in alivioUsado ?? [:] {
            for nome in nomes { r["alivioUsado:" + dia + "|" + nome] = Codificacao.dados(true) }
        }
        for (habito, segundos) in marcoCelebrado ?? [:] {
            r["marco:" + habito] = Codificacao.dados(segundos)
        }
        return r
    }

    // MARK: Volta: itens → dados

    public init(itens: [String: Data]) {
        self.init()
        if let d = itens["guia"], let g = Codificacao.ler(Guia.self, d) {
            habitos = g.habitos; motivos = g.motivos; horarios = g.horarios; gatilhos = g.gatilhos
            seProprio = g.seProprio; entaoProprio = g.entaoProprio; guiaConcluido = g.guiaConcluido
            habitoOutro = g.habitoOutro; motivoProprio = g.motivoProprio; alivio = g.alivio
        }
        if let d = itens["perfil"], let p = Codificacao.ler(Perfil.self, d) {
            nomePessoa = p.nomePessoa; nomeDiscreto = p.nomeDiscreto
            contatoNome = p.contatoNome; contatoFone = p.contatoFone
        }
        if let d = itens["preferencias"], let p = Codificacao.ler(Preferencias.self, d) {
            tema = p.tema; luz = p.luz; avisoBoas = p.avisoBoas; avisoFrase = p.avisoFrase
            textoDiscreto = p.textoDiscreto; avisoPadrao = p.avisoPadrao
        }
        if let d = itens["boasLista"], let b = Codificacao.ler(BoasLista.self, d) {
            boasExtras = b.boasExtras; boasOcultas = b.boasOcultas
        }

        var registrosLidos: [Registro] = []
        var planosLidos: [String: Plano] = [:]
        var bases: [String: Date] = [:]
        var recaidas: [String: [Date]] = [:]
        var ondasLidas: [Date] = []
        var sosLidos: [Date] = []
        var ativos = Set<String>()
        var respirados = Set<String>()
        var feitos = Set<String>()
        var humorLido: [String: Int] = [:]
        var boasLidas: [String: [String]] = [:]
        var usadosLidos: [String: [String]] = [:]
        var marcos: [String: Double] = [:]

        for (chave, valor) in itens {
            if chave.hasPrefix("registro:") {
                if let r = Codificacao.ler(Registro.self, valor) { registrosLidos.append(r) }
            } else if chave.hasPrefix("plano:") {
                if let p = Codificacao.ler(Plano.self, valor) { planosLidos[p.id.uuidString] = p }
            } else if chave.hasPrefix("contagem:") {
                if let inicio = Codificacao.ler(Date.self, valor) { bases[chave.sem("contagem:")] = inicio }
            } else if chave.hasPrefix("recaida:") {
                let resto = chave.sem("recaida:")
                if let corte = resto.lastIndex(of: "|"), let fim = Codificacao.ler(Date.self, valor) {
                    recaidas[String(resto[..<corte]), default: []].append(fim)
                }
            } else if chave.hasPrefix("onda:") {
                if let d = Codificacao.ler(Date.self, valor) { ondasLidas.append(d) }
            } else if chave.hasPrefix("sos:") {
                if let d = Codificacao.ler(Date.self, valor) { sosLidos.append(d) }
            } else if chave.hasPrefix("dia:ativo:") {
                ativos.insert(chave.sem("dia:ativo:"))
            } else if chave.hasPrefix("dia:respirado:") {
                respirados.insert(chave.sem("dia:respirado:"))
            } else if chave.hasPrefix("dia:planoFeito:") {
                feitos.insert(chave.sem("dia:planoFeito:"))
            } else if chave.hasPrefix("humor:") {
                if let n = Codificacao.ler(Int.self, valor) { humorLido[chave.sem("humor:")] = n }
            } else if chave.hasPrefix("boa:") {
                let resto = chave.sem("boa:")
                if let corte = resto.firstIndex(of: "|") {
                    boasLidas[String(resto[..<corte]), default: []].append(String(resto[resto.index(after: corte)...]))
                }
            } else if chave.hasPrefix("alivioUsado:") {
                let resto = chave.sem("alivioUsado:")
                if let corte = resto.firstIndex(of: "|") {
                    usadosLidos[String(resto[..<corte]), default: []].append(String(resto[resto.index(after: corte)...]))
                }
            } else if chave.hasPrefix("marco:") {
                if let s = Codificacao.ler(Double.self, valor) { marcos[chave.sem("marco:")] = s }
            }
        }

        if !bases.isEmpty {
            var mapa: [String: Contagem] = [:]
            for (habito, inicio) in bases {
                mapa[habito] = Contagem.reconstruir(inicio: inicio, recaidas: recaidas[habito] ?? [])
            }
            contagens = mapa
        }
        if !registrosLidos.isEmpty {
            registros = registrosLidos.sorted { ($0.data, $0.id.uuidString) < ($1.data, $1.id.uuidString) }
        }
        if itens["planos:marca"] != nil || !planosLidos.isEmpty {
            let ordem = itens["planos:ordem"].flatMap { Codificacao.ler([String].self, $0) } ?? []
            let primeiros = ordem.compactMap { planosLidos[$0] }
            let resto = planosLidos.filter { !ordem.contains($0.key) }.sorted { $0.key < $1.key }.map { $0.value }
            planos = primeiros + resto
        }
        if !ondasLidas.isEmpty { ondas = ondasLidas.sorted() }
        if !sosLidos.isEmpty { sos = sosLidos.sorted() }
        if !ativos.isEmpty { diasAtivos = ativos }
        if !respirados.isEmpty { diasRespirados = respirados }
        if !feitos.isEmpty { planoFeito = feitos }
        if !humorLido.isEmpty { humor = humorLido }
        if !boasLidas.isEmpty { boas = boasLidas.mapValues { $0.sorted() } }
        if !usadosLidos.isEmpty { alivioUsado = usadosLidos.mapValues { $0.sorted() } }
        if !marcos.isEmpty { marcoCelebrado = marcos }
    }

    /// Milissegundos desde 1970, para a data entrar na chave sem depender de casas decimais.
    private static func milis(_ data: Date) -> String {
        String(Int64((data.timeIntervalSince1970 * 1000).rounded()))
    }
}

// MARK: Grupos de configurações

private struct Guia: Codable {
    var habitos: [String]
    var motivos: [String]
    var horarios: [String]
    var gatilhos: [String]
    var seProprio: String?
    var entaoProprio: String?
    var guiaConcluido: Bool
    var habitoOutro: String?
    var motivoProprio: String?
    var alivio: [String]?
}

private struct Perfil: Codable {
    var nomePessoa: String?
    var nomeDiscreto: Bool?
    var contatoNome: String?
    var contatoFone: String?
}

private struct Preferencias: Codable {
    var tema: String?
    var luz: String?
    var avisoBoas: Bool?
    var avisoFrase: Bool?
    var textoDiscreto: Bool?
    var avisoPadrao: Bool?
}

private struct BoasLista: Codable {
    var boasExtras: [String]?
    var boasOcultas: [String]?
}

/// JSON sempre igual para o mesmo conteúdo (chaves ordenadas), para não parecer mudança à toa.
private enum Codificacao {
    static let codificador: JSONEncoder = {
        let e = JSONEncoder()
        e.outputFormatting = [.sortedKeys]
        return e
    }()

    static func dados<T: Encodable>(_ valor: T) -> Data {
        (try? codificador.encode(valor)) ?? Data()
    }

    static func ler<T: Decodable>(_ tipo: T.Type, _ dados: Data) -> T? {
        try? JSONDecoder().decode(tipo, from: dados)
    }
}

private extension String {
    func sem(_ prefixo: String) -> String { String(dropFirst(prefixo.count)) }
}
