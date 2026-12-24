import XCTest
@testable import LimiarCore

final class CifraSyncTests: XCTestCase {
    private let t = Date(timeIntervalSince1970: 1_700_000_000)
    private func cofre() throws -> Cofre { try Cofre(entropia: Data(0..<16)) }
    private func item(_ c: String, _ v: String?) -> ItemSync {
        ItemSync(chave: c, valor: v.map { Data($0.utf8) }, atualizado: t, dispositivo: "D1")
    }

    func testCifrarEscondeNomeEConteudo() throws {
        let enviados = try CifraSync.cifrar([item("registro/abc", #"{"texto":"segredo"}"#)], com: cofre())
        XCTAssertEqual(enviados.count, 1)
        XCTAssertEqual(enviados[0].chave.count, 64)
        XCTAssertFalse(enviados[0].chave.contains("registro"))
        let json = String(data: try XCTUnwrap(enviados[0].valor), encoding: .utf8) ?? ""
        XCTAssertFalse(json.contains("segredo"))
        XCTAssertEqual(enviados[0].atualizado, t)
        XCTAssertEqual(enviados[0].dispositivo, "D1")
    }

    func testIdaEVolta() throws {
        let c = try cofre()
        let originais = [item("a", #"{"x":1}"#), item("b", #"[1,2]"#)]
        let aberto = CifraSync.abrir(try CifraSync.cifrar(originais, com: c), com: c, nomes: [])
        XCTAssertEqual(aberto.itens, originais)
        XCTAssertEqual(aberto.legados, 0)
        XCTAssertEqual(aberto.falhas, 0)
    }

    func testApagadoVoltaComONomeConhecido() throws {
        let c = try cofre()
        let enviados = try CifraSync.cifrar([item("a", nil)], com: c)
        XCTAssertNil(enviados[0].valor)
        XCTAssertEqual(enviados[0].chave.count, 64)
        XCTAssertEqual(CifraSync.abrir(enviados, com: c, nomes: ["a", "b"]).itens, [item("a", nil)])
        // Apagado de um item que este aparelho não conhece: nada a fazer.
        XCTAssertEqual(CifraSync.abrir(enviados, com: c, nomes: ["b"]).itens, [])
    }

    func testItensLegiveisSaoReconhecidos() throws {
        let c = try cofre()
        let aberto = CifraSync.abrir([item("registro/1", #"{"texto":"antigo"}"#), item("plano/2", nil)], com: c, nomes: [])
        XCTAssertEqual(aberto.legados, 2)
        XCTAssertEqual(aberto.itens.map(\.chave), ["registro/1", "plano/2"])
    }

    func testOutraChaveNaoAbre() throws {
        let enviados = try CifraSync.cifrar([item("a", #"{"x":1}"#)], com: cofre())
        let outro = try Cofre(entropia: ChaveDeRecuperacao.nova())
        let aberto = CifraSync.abrir(enviados, com: outro, nomes: [])
        XCTAssertEqual(aberto.falhas, 1)
        XCTAssertTrue(aberto.itens.isEmpty)
    }

    func testCadeadoVaiEVolta() throws {
        let c = try cofre()
        let it = try CifraSync.itemCadeado(c, dispositivo: "D1", agora: t)
        XCTAssertEqual(it.chave, "cofre")
        let env = try XCTUnwrap(CifraSync.cadeado(em: [item("x", "1"), it]))
        XCTAssertTrue(c.confere(cadeado: env))
        XCTAssertFalse(try Cofre(entropia: ChaveDeRecuperacao.nova()).confere(cadeado: env))
        // O cadeado não entra nos dados do app.
        XCTAssertTrue(CifraSync.abrir([it], com: c, nomes: []).itens.isEmpty)
    }

    func testPedidoDoCadeadoELimpeza() {
        XCTAssertTrue(ServidorItens.pedidoCadeado().caminho.contains("chave=eq.cofre"))
        let p = ServidorItens.pedidoFuncao("limpar_itens_legiveis")
        XCTAssertEqual(p.metodo, "POST")
        XCTAssertEqual(p.caminho, "/rest/v1/rpc/limpar_itens_legiveis")
    }
}
