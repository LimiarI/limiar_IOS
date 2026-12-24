import Foundation

/// Liga o `Cofre` à sincronização: o que vai para o servidor é cifrado e o que volta é aberto.
/// O servidor vê só o identificador opaco, o envelope, a data e o nome do aparelho.
public enum CifraSync {
    public static let chaveDoCadeado = Cofre.nomeDoCadeado

    public struct Aberto: Equatable {
        public var itens: [ItemSync] = []
        /// Itens que ainda estavam legíveis no servidor (contas anteriores à criptografia).
        public var legados = 0
        /// Itens cifrados que esta chave não abriu.
        public var falhas = 0
    }

    private static let codificador: JSONEncoder = {
        let c = JSONEncoder()
        c.outputFormatting = [.sortedKeys]
        return c
    }()

    public static func cifrar(_ itens: [ItemSync], com cofre: Cofre) throws -> [ItemSync] {
        try itens.map { item in
            let id = cofre.identificador(de: item.chave)
            guard let valor = item.valor else {
                return ItemSync(chave: id, valor: nil, atualizado: item.atualizado, dispositivo: item.dispositivo)
            }
            let selado = try cofre.selar(nome: item.chave, conteudo: valor)
            return ItemSync(chave: id, valor: try codificador.encode(selado.envelope),
                            atualizado: item.atualizado, dispositivo: item.dispositivo)
        }
    }

    /// O item-verificador, pronto para enviar.
    public static func itemCadeado(_ cofre: Cofre, dispositivo: String, agora: Date = Date()) throws -> ItemSync {
        let ms = (agora.timeIntervalSince1970 * 1000).rounded() / 1000
        return ItemSync(chave: chaveDoCadeado, valor: try codificador.encode(cofre.cadeado()),
                        atualizado: Date(timeIntervalSince1970: ms), dispositivo: dispositivo)
    }

    /// O envelope do cadeado, se a lista tiver o item.
    public static func cadeado(em itens: [ItemSync]) -> Cofre.Envelope? {
        itens.first { $0.chave == chaveDoCadeado }.flatMap { $0.valor }.flatMap(envelope)
    }

    static func envelope(_ valor: Data) -> Cofre.Envelope? {
        guard let e = try? JSONDecoder().decode(Cofre.Envelope.self, from: valor) else { return nil }
        return e
    }

    private static func pareceId(_ chave: String) -> Bool {
        chave.count == 64 && chave.allSatisfy { $0.isHexDigit && !$0.isUppercase }
    }

    /// `nomes`: nomes dos itens que este aparelho já conhece. Servem para reconhecer os apagados,
    /// que chegam sem conteúdo e portanto sem o nome.
    public static func abrir(_ itens: [ItemSync], com cofre: Cofre, nomes: [String]) -> Aberto {
        var saida = Aberto()
        var porId: [String: String]?
        for item in itens {
            if item.chave == chaveDoCadeado { continue }
            guard let valor = item.valor else {
                if pareceId(item.chave) {
                    if porId == nil { porId = Dictionary(nomes.map { (cofre.identificador(de: $0), $0) }, uniquingKeysWith: { a, _ in a }) }
                    if let nome = porId?[item.chave] {
                        saida.itens.append(ItemSync(chave: nome, valor: nil, atualizado: item.atualizado, dispositivo: item.dispositivo))
                    }
                } else {
                    saida.legados += 1
                    saida.itens.append(item)
                }
                continue
            }
            guard pareceId(item.chave), let env = envelope(valor) else {
                saida.legados += 1
                saida.itens.append(item)
                continue
            }
            if let aberto = try? cofre.abrir(env, identificador: item.chave) {
                saida.itens.append(ItemSync(chave: aberto.nome, valor: aberto.conteudo,
                                            atualizado: item.atualizado, dispositivo: item.dispositivo))
            } else {
                saida.falhas += 1
            }
        }
        return saida
    }
}
