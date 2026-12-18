import XCTest
@testable import LimiarCore

final class AceitesTests: XCTestCase {
    func testPedidoLevaOsCamposDaFuncao() throws {
        let doc = Aceites.vigentes[0]
        let p = Aceites.pedidoRegistrar(doc, appVersao: "1.3.0", plataforma: "ios", dispositivo: "D1", token: "T")
        XCTAssertEqual(p.caminho, "/rest/v1/rpc/registrar_aceite")
        XCTAssertEqual(p.token, "T")
        let c = try XCTUnwrap(JSONSerialization.jsonObject(with: XCTUnwrap(p.corpo)) as? [String: String])
        XCTAssertEqual(c["p_documento"], "termos")
        XCTAssertEqual(c["p_versao"], "0")
        XCTAssertEqual(c["p_texto_hash"]?.count, 64)
        XCTAssertEqual(c["p_app_versao"], "1.3.0")
        XCTAssertEqual(c["p_dispositivo"], "D1")
    }

    func testCamposOpcionaisSomem() throws {
        let p = Aceites.pedidoRegistrar(Aceites.vigentes[1], appVersao: nil, plataforma: "ios", dispositivo: nil, token: "T")
        let c = try XCTUnwrap(JSONSerialization.jsonObject(with: XCTUnwrap(p.corpo)) as? [String: String])
        XCTAssertNil(c["p_app_versao"])
        XCTAssertNil(c["p_dispositivo"])
        XCTAssertEqual(c["p_documento"], "privacidade")
    }

    func testDoisDocumentosDistintos() {
        XCTAssertEqual(Aceites.vigentes.map(\.nome), ["termos", "privacidade"])
        XCTAssertNotEqual(Aceites.vigentes[0].hash, Aceites.vigentes[1].hash)
    }

    func testLeADataDoServidor() {
        let r = RespostaHTTP(status: 200, corpo: Data("\"2026-12-18T17:40:00.123456+00:00\"".utf8))
        let d = Aceites.data(de: r)
        XCTAssertNotNil(d)
        XCTAssertEqual(d?.timeIntervalSince1970 ?? 0, 1_797_615_600, accuracy: 1)
        XCTAssertNotNil(Aceites.data(de: RespostaHTTP(status: 200, corpo: Data("\"2026-12-18T17:40:00+00:00\"".utf8))))
        XCTAssertNil(Aceites.data(de: RespostaHTTP(status: 401, corpo: Data("{}".utf8))))
    }
}
