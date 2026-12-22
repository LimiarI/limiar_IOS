import CryptoKit
import XCTest
@testable import LimiarCore

/// Vetores fixos, calculados fora do Swift (Python/cryptography). O Android deve reproduzi-los.
final class CofreTests: XCTestCase {
    private let entropia = Data(0..<16)
    private let nonce = Data(0xa0..<0xac)
    private let frase = ["abacate", "afivelar", "inativo", "afivelar", "donzela", "achatar",
                         "barulho", "beber", "albergue", "exalar", "cuidado", "banir"]

    func testListaTem2048PalavrasDistintas() {
        XCTAssertEqual(ListaDePalavras.todas.count, 2048)
        XCTAssertEqual(Set(ListaDePalavras.todas).count, 2048)
    }

    func testVetorDaFrase() {
        XCTAssertEqual(ChaveDeRecuperacao.palavras(entropia), frase)
    }

    func testFraseVoltaParaAChave() {
        XCTAssertEqual(ChaveDeRecuperacao.entropia(de: frase.joined(separator: " ")), entropia)
        // Maiúsculas, acento ausente, números de lista e espaços a mais não atrapalham.
        let digitada = frase.enumerated().map { "\($0.offset + 1). \($0.element.uppercased())" }.joined(separator: "  ")
        XCTAssertEqual(ChaveDeRecuperacao.entropia(de: digitada), entropia)
    }

    func testFraseErradaNaoConfere() {
        var errada = frase
        errada[0] = "abaixo"
        XCTAssertNil(ChaveDeRecuperacao.entropia(de: errada.joined(separator: " ")))
        XCTAssertNil(ChaveDeRecuperacao.entropia(de: frase.dropLast().joined(separator: " ")))
        XCTAssertNil(ChaveDeRecuperacao.entropia(de: (frase.dropLast() + ["xyzzy"]).joined(separator: " ")))
    }

    func testChavesNovasSaoDiferentesEFecham() throws {
        let a = ChaveDeRecuperacao.nova(), b = ChaveDeRecuperacao.nova()
        XCTAssertEqual(a.count, 16)
        XCTAssertNotEqual(a, b)
        XCTAssertEqual(ChaveDeRecuperacao.entropia(de: try XCTUnwrap(ChaveDeRecuperacao.palavras(a)).joined(separator: " ")), a)
    }

    func testVetorDoItem() throws {
        let cofre = try Cofre(entropia: entropia)
        let r = try cofre.selar(nome: "habito/beber", conteudo: Data(#"{"dias":3}"#.utf8),
                                nonce: try AES.GCM.Nonce(data: nonce))
        XCTAssertEqual(r.identificador, "af0945644991ba69590f55ece0d389e88d518766be608f138ee2d3e119f3954b")
        XCTAssertEqual(r.envelope.n, "oKGio6Slpqeoqaqr")
        XCTAssertEqual(r.envelope.c, "TAt+MO032jSAQbMSgXrItpSntU62I51tFo5IyR7rJrXTo8oSSL+Ejg==")
        XCTAssertEqual(r.envelope.v, 1)
    }

    func testIdaEVolta() throws {
        let cofre = try Cofre(entropia: entropia)
        let r = try cofre.selar(nome: "diario/ação", conteudo: Data("texto com acento: coração".utf8))
        let aberto = try cofre.abrir(r.envelope, identificador: r.identificador)
        XCTAssertEqual(aberto.nome, "diario/ação")
        XCTAssertEqual(String(data: aberto.conteudo, encoding: .utf8), "texto com acento: coração")
    }

    func testIdentificadorNaoMostraONome() throws {
        let cofre = try Cofre(entropia: entropia)
        let id = cofre.identificador(de: "habito/beber")
        XCTAssertFalse(id.contains("beber"))
        XCTAssertEqual(id.count, 64)
    }

    func testOutraChaveNaoAbre() throws {
        let cofre = try Cofre(entropia: entropia)
        let outro = try Cofre(entropia: ChaveDeRecuperacao.nova())
        let r = try cofre.selar(nome: "x", conteudo: Data("y".utf8))
        XCTAssertThrowsError(try outro.abrir(r.envelope, identificador: r.identificador))
    }

    func testItemTrocadoDeLugarNaoAbre() throws {
        let cofre = try Cofre(entropia: entropia)
        let a = try cofre.selar(nome: "a", conteudo: Data("1".utf8))
        let b = try cofre.selar(nome: "b", conteudo: Data("2".utf8))
        XCTAssertThrowsError(try cofre.abrir(a.envelope, identificador: b.identificador))
    }

    func testConteudoAdulteradoNaoAbre() throws {
        let cofre = try Cofre(entropia: entropia)
        let r = try cofre.selar(nome: "a", conteudo: Data("1".utf8))
        var bytes = try XCTUnwrap(Data(base64Encoded: r.envelope.c))
        bytes[0] ^= 1
        let adulterado = Cofre.Envelope(v: 1, n: r.envelope.n, c: bytes.base64EncodedString())
        XCTAssertThrowsError(try cofre.abrir(adulterado, identificador: r.identificador))
    }

    func testEnvelopeInvalido() throws {
        let cofre = try Cofre(entropia: entropia)
        XCTAssertThrowsError(try cofre.abrir(Cofre.Envelope(v: 2, n: "", c: ""), identificador: "x"))
        XCTAssertThrowsError(try cofre.abrir(Cofre.Envelope(v: 1, n: "!!", c: "!!"), identificador: "x"))
        XCTAssertThrowsError(try Cofre(entropia: Data(0..<15)))
    }

    func testNonceNuncaRepete() throws {
        let cofre = try Cofre(entropia: entropia)
        let a = try cofre.selar(nome: "a", conteudo: Data("1".utf8))
        let b = try cofre.selar(nome: "a", conteudo: Data("1".utf8))
        XCTAssertNotEqual(a.envelope.n, b.envelope.n)
        XCTAssertEqual(a.identificador, b.identificador)
    }

    func testCadeado() throws {
        let cofre = try Cofre(entropia: entropia)
        let c = try cofre.cadeado()
        XCTAssertEqual(c.identificador, cofre.identificador(de: "cofre"))
        XCTAssertTrue(cofre.confere(cadeado: c.envelope))
        XCTAssertFalse(try Cofre(entropia: ChaveDeRecuperacao.nova()).confere(cadeado: c.envelope))
    }

    func testEnvelopeViraJSON() throws {
        let cofre = try Cofre(entropia: entropia)
        let r = try cofre.selar(nome: "a", conteudo: Data("1".utf8))
        let json = try JSONEncoder().encode(r.envelope)
        XCTAssertEqual(try JSONDecoder().decode(Cofre.Envelope.self, from: json), r.envelope)
    }
}
