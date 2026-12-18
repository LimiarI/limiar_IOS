import XCTest
@testable import LimiarCore

final class ServidorItensTests: XCTestCase {
    private func dado(_ t: String) -> Data { Data(t.utf8) }
    private func resp(_ status: Int, _ t: String) -> RespostaHTTP { RespostaHTTP(status: status, corpo: Data(t.utf8)) }

    func testEnvioLevaValorComoJSONEMarcaDeApagado() throws {
        let itens = [
            ItemSync(chave: "humor:2026-12-18", valor: dado("3"), atualizado: Date(timeIntervalSince1970: 100.5), dispositivo: "A"),
            ItemSync(chave: "registro:1", valor: dado("{\"b\":2,\"a\":[1,2]}"), atualizado: Date(timeIntervalSince1970: 101), dispositivo: "A"),
            ItemSync(chave: "dia:ativo:x", valor: nil, atualizado: Date(timeIntervalSince1970: 102), dispositivo: "A"),
        ]
        let p = ServidorItens.pedidoEnviar(itens)
        XCTAssertEqual(p.caminho, "/rest/v1/rpc/enviar_itens")
        let corpo = try XCTUnwrap(JSONSerialization.jsonObject(with: XCTUnwrap(p.corpo)) as? [String: Any])
        let lista = try XCTUnwrap(corpo["p_itens"] as? [[String: Any]])
        XCTAssertEqual(lista.count, 3)
        XCTAssertEqual(lista[0]["valor"] as? Int, 3)
        XCTAssertEqual(lista[0]["atualizado_ms"] as? Int, 100_500)
        XCTAssertEqual((lista[1]["valor"] as? [String: Any])?["b"] as? Int, 2)
        XCTAssertTrue(lista[2]["valor"] is NSNull)
        XCTAssertEqual(lista[2]["apagado"] as? Bool, true)
    }

    func testPedidoReceberComCursor() {
        let sem = ServidorItens.pedidoReceber(desde: nil)
        XCTAssertEqual(sem.metodo, "GET")
        XCTAssertTrue(sem.caminho.hasPrefix("/rest/v1/itens?select=chave,valor,apagado,atualizado_ms,dispositivo,recebido_em"))
        XCTAssertFalse(sem.caminho.contains("recebido_em=gte"))
        XCTAssertTrue(sem.caminho.contains("order=recebido_em.asc,chave.asc&limit=500"))
        let com = ServidorItens.pedidoReceber(desde: Date(timeIntervalSince1970: 1_797_615_600))
        XCTAssertTrue(com.caminho.contains("recebido_em=gte.2026-12-18T17:40:00.000Z"), com.caminho)
    }

    func testLeItensDoServidor() throws {
        let texto = """
        [{"chave":"humor:2026-12-18","valor":3,"apagado":false,"atualizado_ms":1797615600123,"dispositivo":"A","recebido_em":"2026-12-18T17:40:01.123456+00:00"},
         {"chave":"registro:1","valor":{"b":2,"a":1},"apagado":false,"atualizado_ms":1797615600500,"dispositivo":"B","recebido_em":"2026-12-18T17:40:02.5+00:00"},
         {"chave":"dia:x","valor":null,"apagado":true,"atualizado_ms":1797615601000,"dispositivo":"A","recebido_em":"2026-12-18T17:40:03+00:00"}]
        """
        let (itens, ultimo) = try ServidorItens.lerRecebidos(resp(200, texto))
        XCTAssertEqual(itens.count, 3)
        XCTAssertEqual(itens[0].valor, dado("3"))
        XCTAssertEqual(itens[1].valor, dado("{\"a\":1,\"b\":2}"))
        XCTAssertTrue(itens[2].apagado)
        XCTAssertEqual(itens[0].atualizado.timeIntervalSince1970, 1_797_615_600.123, accuracy: 0.0005)
        XCTAssertEqual(ultimo?.timeIntervalSince1970 ?? 0, 1_797_615_603, accuracy: 0.001)
    }

    func testErros() {
        XCTAssertEqual(ServidorItens.erro(de: resp(403, "{\"code\":\"42501\",\"message\":\"aceite pendente\"}")), .aceitePendente)
        XCTAssertEqual(ServidorItens.erro(de: resp(401, "{\"code\":\"PGRST301\",\"message\":\"JWT expired\"}")), .sessaoExpirada)
        XCTAssertEqual(ServidorItens.erro(de: resp(500, "{\"message\":\"falhou\"}")), .servidor("falhou"))
        XCTAssertThrowsError(try ServidorItens.lerRecebidos(resp(401, "{}")))
    }

    func testBuscaPaginada() async throws {
        let t = FakeTransporte()
        func linha(_ i: Int, _ hora: String) -> String {
            "{\"chave\":\"k\(i)\",\"valor\":\(i),\"apagado\":false,\"atualizado_ms\":\(1_000 + i),\"dispositivo\":\"A\",\"recebido_em\":\"\(hora)\"}"
        }
        let cheia = "[" + (0..<500).map { linha($0, "2026-12-18T17:00:00.000+00:00") }.joined(separator: ",") + "]"
        let resto = "[" + linha(900, "2026-12-18T17:05:00.000+00:00") + "]"
        t.respostas = [.success(resp(200, cheia)), .success(resp(200, resto))]
        let c = ClienteItens(transporte: t)
        let (itens, ultimo) = try await c.buscar(desde: nil, token: "T")
        XCTAssertEqual(itens.count, 501)
        XCTAssertEqual(t.pedidos.count, 2)
        XCTAssertTrue(t.pedidos[1].caminho.contains("gte.2026-12-18T17:00:00.000Z"))
        XCTAssertEqual(t.pedidos[0].token, "T")
        XCTAssertEqual(ultimo?.timeIntervalSince1970 ?? 0, 1_797_613_500, accuracy: 1)
    }

    func testEnvioSemInternetEAceitePendente() async {
        let t = FakeTransporte()
        t.respostas = [.failure(URLError(.notConnectedToInternet)),
                       .success(resp(403, "{\"code\":\"42501\",\"message\":\"aceite pendente\"}"))]
        let c = ClienteItens(transporte: t)
        let item = ItemSync(chave: "k", valor: dado("1"), atualizado: Date(), dispositivo: "A")
        do { try await c.enviar([item], token: "T"); XCTFail() } catch { XCTAssertEqual(error as? ErroSync, .semConexao) }
        do { try await c.enviar([item], token: "T"); XCTFail() } catch { XCTAssertEqual(error as? ErroSync, .aceitePendente) }
    }

    // MARK: ida e volta pelo JSON do servidor não vira novidade

    func testIguaisIgnoraOrdemENumeroEquivalente() {
        XCTAssertTrue(Sincronia.iguais(dado("{\"a\":1,\"b\":2.0}"), dado("{\"b\":2,\"a\":1}")))
        XCTAssertTrue(Sincronia.iguais(dado("true"), dado("true")))
        XCTAssertFalse(Sincronia.iguais(dado("1"), dado("2")))
        XCTAssertFalse(Sincronia.iguais(dado("1"), nil))
    }

    func testRegistrarNaoRecarimbaQuandoOServidorReescreveOJSON() {
        var e = EstadoSync()
        let t0 = Date(timeIntervalSince1970: 10)
        Sincronia.registrar(["k": dado("{\"a\":1,\"b\":2.0}")], em: &e, agora: t0, dispositivo: "A")
        // O servidor devolve o mesmo conteúdo com outro formato; é a mesma versão.
        let volta = ItemSync(chave: "k", valor: dado("{\"a\":1,\"b\":2}"), atualizado: t0, dispositivo: "A")
        let mudou = Sincronia.mesclar([volta], em: &e)
        XCTAssertTrue(mudou.isEmpty)
        Sincronia.registrar(["k": dado("{\"b\":2,\"a\":1}")], em: &e, agora: Date(timeIntervalSince1970: 99), dispositivo: "A")
        XCTAssertEqual(e.itens["k"]?.atualizado, t0)
        XCTAssertTrue(Sincronia.pendentes(e).isEmpty)
    }
}
