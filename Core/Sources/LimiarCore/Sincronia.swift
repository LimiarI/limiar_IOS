import Foundation

/// Uma unidade que vai e volta do servidor: chave estável, valor em JSON e quando mudou.
/// `valor == nil` quer dizer apagado; a marca fica para o apagar chegar aos outros aparelhos.
public struct ItemSync: Codable, Equatable {
    public var chave: String
    public var valor: Data?
    public var atualizado: Date
    public var dispositivo: String

    public init(chave: String, valor: Data?, atualizado: Date, dispositivo: String) {
        self.chave = chave
        self.valor = valor
        self.atualizado = atualizado
        self.dispositivo = dispositivo
    }

    public var apagado: Bool { valor == nil }

    /// Entre duas versões da mesma chave vence a mais recente. No empate, o dispositivo de nome maior,
    /// e depois o valor: assim os dois aparelhos chegam sempre ao mesmo resultado.
    func vence(_ outro: ItemSync) -> Bool {
        if atualizado != outro.atualizado { return atualizado > outro.atualizado }
        if dispositivo != outro.dispositivo { return dispositivo > outro.dispositivo }
        return (outro.valor ?? Data()).lexicographicallyPrecedes(valor ?? Data())
    }
}

/// O que este aparelho sabe: os itens e o que o servidor já confirmou.
public struct EstadoSync: Codable, Equatable {
    public var itens: [String: ItemSync] = [:]
    /// Chave → `atualizado` da versão que o servidor já tem.
    public var enviados: [String: Date] = [:]
    /// Até onde já baixamos do servidor (`recebido_em` do último item lido).
    public var cursor: Date?
    /// A conta a que este estado pertence. Se mudar, o que foi "enviado" não vale mais.
    public var usuario: String?
    /// Última sincronização completa.
    public var ultima: Date?
    /// A conta já foi migrada para o formato cifrado (e os itens legíveis do servidor, apagados).
    public var cifrado: Bool?

    public init() {}
}

/// Sincronização com o aparelho em primeiro lugar: tudo é gravado local e vai ao servidor depois.
/// Sem rede, nada se perde; a fila só cresce.
public enum Sincronia {
    /// Compara o retrato atual dos dados com o estado e anota só o que mudou.
    /// O que sumiu do retrato vira marca de apagado. O JSON do retrato precisa ser sempre o mesmo
    /// para o mesmo conteúdo (chaves ordenadas), senão tudo pareceria mudança.
    public static func registrar(_ retrato: [String: Data], em estado: inout EstadoSync,
                                 agora: Date, dispositivo: String) {
        for (chave, valor) in retrato {
            if let atual = estado.itens[chave], iguais(atual.valor, valor) { continue }
            estado.itens[chave] = ItemSync(chave: chave, valor: valor, atualizado: agora, dispositivo: dispositivo)
        }
        for (chave, item) in estado.itens where retrato[chave] == nil && !item.apagado {
            estado.itens[chave] = ItemSync(chave: chave, valor: nil, atualizado: agora, dispositivo: dispositivo)
        }
    }

    /// Junta o que chegou do servidor ou de outro aparelho. Devolve as chaves que mudaram aqui.
    @discardableResult
    public static func mesclar(_ recebidos: [ItemSync], em estado: inout EstadoSync) -> Set<String> {
        var mudou = Set<String>()
        for item in recebidos {
            if let atual = estado.itens[item.chave] {
                // A mesma versão voltando do servidor (ida e volta pelo JSON) não é novidade.
                if atual.atualizado == item.atualizado, atual.dispositivo == item.dispositivo,
                   iguais(atual.valor, item.valor) {
                    estado.enviados[item.chave] = item.atualizado
                    continue
                }
                if !item.vence(atual) { continue }
            }
            estado.itens[item.chave] = item
            estado.enviados[item.chave] = item.atualizado
            mudou.insert(item.chave)
        }
        return mudou
    }

    /// Mesmo conteúdo, mesmo que o servidor tenha reescrito o JSON (ordem das chaves, 1 e 1.0).
    public static func iguais(_ a: Data?, _ b: Data?) -> Bool {
        if a == b { return true }
        guard let a, let b,
              let x = try? JSONSerialization.jsonObject(with: a, options: .fragmentsAllowed),
              let y = try? JSONSerialization.jsonObject(with: b, options: .fragmentsAllowed) else { return false }
        return (x as AnyObject).isEqual(y)
    }

    /// A fila de envio: o que o servidor ainda não confirmou.
    public static func pendentes(_ estado: EstadoSync) -> [ItemSync] {
        estado.itens.values
            .filter { estado.enviados[$0.chave] != $0.atualizado }
            .sorted { $0.chave < $1.chave }
    }

    /// O servidor recebeu. Se o item mudou de novo no meio do envio, ele continua na fila.
    public static func confirmar(_ enviados: [ItemSync], em estado: inout EstadoSync) {
        for item in enviados where estado.itens[item.chave] == item {
            estado.enviados[item.chave] = item.atualizado
        }
    }

    /// O conteúdo vivo (sem os apagados), para reconstruir os dados do app.
    public static func retrato(_ estado: EstadoSync) -> [String: Data] {
        estado.itens.compactMapValues { $0.valor }
    }
}

extension Contagem {
    /// Quando a contagem começou de verdade, antes de qualquer recaída.
    public var inicioOriginal: Date { periodos.first?.inicio ?? inicio }

    /// Os momentos de recaída, em ordem.
    public var recaidas: [Date] { periodos.map(\.fim) }

    /// Refaz a contagem a partir do começo e das datas de recaída. Cada aparelho registra as suas;
    /// juntas, em qualquer ordem, dão sempre o mesmo resultado, e nenhum tempo vivido se perde.
    public static func reconstruir(inicio: Date, recaidas: [Date]) -> Contagem {
        var contagem = Contagem(inicio: inicio)
        for data in Set(recaidas).sorted() { contagem.recair(em: data) }
        return contagem
    }
}
