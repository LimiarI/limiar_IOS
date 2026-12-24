import CryptoKit
import Foundation

/// Criptografia do que vai para o servidor (ver docs/criptografia.md).
/// Tudo parte de uma chave de recuperação de 128 bits (12 palavras). Dela saem, por HKDF-SHA256,
/// a chave mestra e as duas subchaves: uma cifra os valores (AES-256-GCM), outra gera o
/// identificador opaco de cada item (HMAC-SHA256 do nome). O Android deve usar os mesmos
/// vetores de teste (CofreTests) para garantir que os dois lados se entendem.
public struct Cofre {
    public static let versao = 1
    /// Nome do item-verificador: prova que a chave deste aparelho abre os dados da conta.
    public static let nomeDoCadeado = "cofre"

    private let chaveValores: SymmetricKey
    private let chaveNomes: SymmetricKey

    /// Envelope que vai no campo `valor` do servidor: `{"v":1,"n":<nonce>,"c":<cifrado+etiqueta>}`.
    public struct Envelope: Codable, Equatable {
        public let v: Int
        public let n: String
        public let c: String
    }

    public enum Erro: Error, Equatable {
        case chaveInvalida
        case envelopeInvalido
        case naoConfere
    }

    /// `entropia` são os 16 bytes da chave de recuperação.
    public init(entropia: Data) throws {
        guard entropia.count == 16 else { throw Erro.chaveInvalida }
        let mestra = Cofre.derivar(SymmetricKey(data: entropia), "limiar/v1/mestra")
        chaveValores = Cofre.derivar(mestra, "limiar/v1/valores")
        chaveNomes = Cofre.derivar(mestra, "limiar/v1/nomes")
    }

    private static func derivar(_ chave: SymmetricKey, _ info: String) -> SymmetricKey {
        HKDF<SHA256>.deriveKey(inputKeyMaterial: chave, info: Data(info.utf8), outputByteCount: 32)
    }

    /// Identificador opaco do item: o servidor não vê o nome (hábito, horário…).
    public func identificador(de nome: String) -> String {
        let mac = HMAC<SHA256>.authenticationCode(for: Data(nome.utf8), using: chaveNomes)
        return mac.map { String(format: "%02x", $0) }.joined()
    }

    /// Cifra nome e conteúdo juntos. O identificador entra como dado autenticado: um item
    /// não pode ser trocado de lugar no servidor sem a abertura falhar.
    public func selar(nome: String, conteudo: Data) throws -> (identificador: String, envelope: Envelope) {
        try selar(nome: nome, conteudo: conteudo, nonce: AES.GCM.Nonce())
    }

    func selar(nome: String, conteudo: Data, nonce: AES.GCM.Nonce) throws -> (identificador: String, envelope: Envelope) {
        try selar(nome: nome, conteudo: conteudo, nonce: nonce, id: identificador(de: nome))
    }

    private func selar(nome: String, conteudo: Data, nonce: AES.GCM.Nonce, id: String) throws -> (identificador: String, envelope: Envelope) {
        let nomeBytes = Data(nome.utf8)
        guard nomeBytes.count <= UInt16.max else { throw Erro.envelopeInvalido }
        var aberto = Data([UInt8(nomeBytes.count >> 8), UInt8(nomeBytes.count & 0xff)])
        aberto += nomeBytes
        aberto += conteudo
        let caixa = try AES.GCM.seal(aberto, using: chaveValores, nonce: nonce, authenticating: Data(id.utf8))
        return (id, Envelope(v: Cofre.versao, n: Data(nonce).base64EncodedString(),
                             c: (caixa.ciphertext + caixa.tag).base64EncodedString()))
    }

    /// Abre o envelope de um item. Falha se a chave for outra, se o conteúdo foi alterado ou
    /// se o identificador não for o do item.
    public func abrir(_ envelope: Envelope, identificador id: String) throws -> (nome: String, conteudo: Data) {
        guard envelope.v == Cofre.versao,
              let n = Data(base64Encoded: envelope.n), let c = Data(base64Encoded: envelope.c),
              c.count >= 16, let nonce = try? AES.GCM.Nonce(data: n) else { throw Erro.envelopeInvalido }
        let caixa = try? AES.GCM.SealedBox(nonce: nonce, ciphertext: c.dropLast(16), tag: c.suffix(16))
        guard let caixa, let aberto = try? AES.GCM.open(caixa, using: chaveValores, authenticating: Data(id.utf8)),
              aberto.count >= 2 else { throw Erro.naoConfere }
        let tamanho = Int(aberto[aberto.startIndex]) << 8 | Int(aberto[aberto.startIndex + 1])
        guard aberto.count >= 2 + tamanho,
              let nome = String(data: aberto.dropFirst(2).prefix(tamanho), encoding: .utf8) else { throw Erro.envelopeInvalido }
        guard id == Cofre.nomeDoCadeado ? nome == id : identificador(de: nome) == id else { throw Erro.naoConfere }
        return (nome, Data(aberto.dropFirst(2 + tamanho)))
    }

    /// O item-verificador da conta ("cadeado de teste"). Fica sempre com o identificador literal
    /// "cofre": assim um aparelho sem a chave consegue pedi-lo ao servidor.
    public func cadeado() throws -> Envelope {
        try selar(nome: Cofre.nomeDoCadeado, conteudo: Data("ok".utf8), nonce: AES.GCM.Nonce(), id: Cofre.nomeDoCadeado).envelope
    }

    /// Confere se esta chave abre o cadeado que a conta guardou.
    public func confere(cadeado envelope: Envelope) -> Bool {
        (try? abrir(envelope, identificador: Cofre.nomeDoCadeado))?.conteudo == Data("ok".utf8)
    }
}

/// A chave de recuperação: 16 bytes aleatórios mostrados como 12 palavras (BIP-39, português).
public enum ChaveDeRecuperacao {
    public static func nova() -> Data {
        Data(SymmetricKey(size: .bits128).withUnsafeBytes { Array($0) })
    }

    /// 128 bits + 4 bits de conferência = 12 grupos de 11 bits.
    public static func palavras(_ entropia: Data) -> [String]? {
        guard entropia.count == 16 else { return nil }
        let bits = bitsDe(entropia) + String(bitsDe(Data(SHA256.hash(data: entropia)))).prefix(4)
        let lista = ListaDePalavras.todas
        return stride(from: 0, to: 132, by: 11).map { i in
            let inicio = bits.index(bits.startIndex, offsetBy: i)
            let fim = bits.index(inicio, offsetBy: 11)
            return lista[Int(bits[inicio..<fim], radix: 2) ?? 0]
        }
    }

    /// Lê o que a pessoa digitou: ignora maiúsculas, acentos e espaços a mais.
    /// Devolve nil se faltar palavra, tiver palavra desconhecida ou a conferência não bater.
    public static func entropia(de texto: String) -> Data? {
        let indice = Dictionary(uniqueKeysWithValues: ListaDePalavras.todas.enumerated().map { (limpar($0.element), $0.offset) })
        let partes = texto.split(whereSeparator: { $0.isWhitespace || $0 == "," || $0 == "." || $0.isNumber || $0 == "-" })
            .map { limpar(String($0)) }
        guard partes.count == 12 else { return nil }
        var bits = ""
        for p in partes {
            guard let i = indice[p] else { return nil }
            let b = String(i, radix: 2)
            bits += String(repeating: "0", count: 11 - b.count) + b
        }
        let dados = bits.prefix(128)
        var bytes: [UInt8] = []
        var i = dados.startIndex
        while i < dados.endIndex {
            let fim = dados.index(i, offsetBy: 8)
            bytes.append(UInt8(dados[i..<fim], radix: 2) ?? 0)
            i = fim
        }
        let entropia = Data(bytes)
        guard String(bits.suffix(4)) == String(bitsDe(Data(SHA256.hash(data: entropia)))).prefix(4) else { return nil }
        return entropia
    }

    private static func limpar(_ s: String) -> String {
        s.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: nil)
    }

    private static func bitsDe(_ dados: Data) -> String {
        dados.map { b in
            let s = String(b, radix: 2)
            return String(repeating: "0", count: 8 - s.count) + s
        }.joined()
    }
}
