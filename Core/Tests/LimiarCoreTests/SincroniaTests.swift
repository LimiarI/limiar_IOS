import XCTest
@testable import LimiarCore

final class SincroniaTests: XCTestCase {
    private func dado(_ texto: String) -> Data { Data(texto.utf8) }
    private func hora(_ segundos: Double) -> Date { Date(timeIntervalSince1970: segundos) }

    /// Cada aparelho recebe a fila do outro, como se o servidor estivesse no meio.
    private func trocar(_ a: inout EstadoSync, _ b: inout EstadoSync) {
        let deA = Sincronia.pendentes(a)
        let deB = Sincronia.pendentes(b)
        Sincronia.mesclar(deB, em: &a)
        Sincronia.mesclar(deA, em: &b)
    }

    func testMudancasEmDoisAparelhosSeSomam() {
        var a = EstadoSync()
        var b = EstadoSync()
        Sincronia.registrar(["humor:2026-12-18": dado("3")], em: &a, agora: hora(10), dispositivo: "A")
        Sincronia.registrar(["registro:1": dado("x")], em: &b, agora: hora(11), dispositivo: "B")
        trocar(&a, &b)
        XCTAssertEqual(Sincronia.retrato(a), Sincronia.retrato(b))
        XCTAssertEqual(Sincronia.retrato(a).count, 2)
    }

    func testNaMesmaChaveVenceAMaisRecente() {
        var a = EstadoSync()
        var b = EstadoSync()
        Sincronia.registrar(["config": dado("claro")], em: &a, agora: hora(10), dispositivo: "A")
        Sincronia.registrar(["config": dado("escuro")], em: &b, agora: hora(20), dispositivo: "B")
        trocar(&a, &b)
        XCTAssertEqual(Sincronia.retrato(a)["config"], dado("escuro"))
        XCTAssertEqual(Sincronia.retrato(b)["config"], dado("escuro"))
    }

    func testEmpateDaOMesmoResultadoNosDoisAparelhos() {
        var a = EstadoSync()
        var b = EstadoSync()
        Sincronia.registrar(["config": dado("um")], em: &a, agora: hora(10), dispositivo: "A")
        Sincronia.registrar(["config": dado("dois")], em: &b, agora: hora(10), dispositivo: "B")
        trocar(&a, &b)
        XCTAssertEqual(Sincronia.retrato(a)["config"], Sincronia.retrato(b)["config"])
        XCTAssertEqual(Sincronia.retrato(a)["config"], dado("dois"))
    }

    func testApagarChegaAoOutroAparelho() {
        var a = EstadoSync()
        var b = EstadoSync()
        Sincronia.registrar(["registro:1": dado("x")], em: &a, agora: hora(10), dispositivo: "A")
        trocar(&a, &b)
        XCTAssertEqual(Sincronia.retrato(b).count, 1)
        Sincronia.registrar([:], em: &a, agora: hora(20), dispositivo: "A")
        trocar(&a, &b)
        XCTAssertTrue(Sincronia.retrato(b).isEmpty)
        XCTAssertEqual(b.itens["registro:1"]?.apagado, true)
    }

    func testEdicaoMaisNovaQueOApagarVence() {
        var a = EstadoSync()
        var b = EstadoSync()
        Sincronia.registrar(["plano:1": dado("1")], em: &a, agora: hora(10), dispositivo: "A")
        trocar(&a, &b)
        Sincronia.registrar([:], em: &a, agora: hora(20), dispositivo: "A")
        Sincronia.registrar(["plano:1": dado("2")], em: &b, agora: hora(30), dispositivo: "B")
        trocar(&a, &b)
        XCTAssertEqual(Sincronia.retrato(a)["plano:1"], dado("2"))
        XCTAssertEqual(Sincronia.retrato(b)["plano:1"], dado("2"))
    }

    func testRegistrarSemMudancaNaoCriaPendente() {
        var a = EstadoSync()
        Sincronia.registrar(["k": dado("1")], em: &a, agora: hora(10), dispositivo: "A")
        Sincronia.registrar(["k": dado("1")], em: &a, agora: hora(50), dispositivo: "A")
        XCTAssertEqual(a.itens["k"]?.atualizado, hora(10))
        XCTAssertEqual(Sincronia.pendentes(a).count, 1)
    }

    func testConfirmarEsvaziaAFilaEOutraMudancaVoltaAEla() {
        var a = EstadoSync()
        Sincronia.registrar(["k": dado("1")], em: &a, agora: hora(10), dispositivo: "A")
        Sincronia.confirmar(Sincronia.pendentes(a), em: &a)
        XCTAssertTrue(Sincronia.pendentes(a).isEmpty)
        Sincronia.registrar(["k": dado("2")], em: &a, agora: hora(20), dispositivo: "A")
        XCTAssertEqual(Sincronia.pendentes(a).count, 1)
    }

    func testMudancaNoMeioDoEnvioContinuaNaFila() {
        var a = EstadoSync()
        Sincronia.registrar(["k": dado("1")], em: &a, agora: hora(10), dispositivo: "A")
        let emEnvio = Sincronia.pendentes(a)
        Sincronia.registrar(["k": dado("2")], em: &a, agora: hora(20), dispositivo: "A")
        Sincronia.confirmar(emEnvio, em: &a)
        XCTAssertEqual(Sincronia.pendentes(a).count, 1)
        XCTAssertEqual(Sincronia.retrato(a)["k"], dado("2"))
    }

    func testMesclarEIdempotenteEIndependenteDaOrdem() {
        let itens = [
            ItemSync(chave: "k", valor: dado("1"), atualizado: hora(10), dispositivo: "A"),
            ItemSync(chave: "k", valor: dado("2"), atualizado: hora(20), dispositivo: "B"),
            ItemSync(chave: "k", valor: nil, atualizado: hora(15), dispositivo: "A"),
        ]
        var x = EstadoSync()
        Sincronia.mesclar(itens, em: &x)
        var y = EstadoSync()
        Sincronia.mesclar(Array(itens.reversed()), em: &y)
        let mudouDeNovo = Sincronia.mesclar(itens, em: &y)
        XCTAssertEqual(x.itens, y.itens)
        XCTAssertEqual(Sincronia.retrato(x)["k"], dado("2"))
        XCTAssertTrue(mudouDeNovo.isEmpty)
    }

    func testContagemReconstruidaIgualAFeitaNaOrdem() {
        let inicio = hora(0)
        var normal = Contagem(inicio: inicio)
        normal.recair(em: hora(100))
        normal.recair(em: hora(250))
        let refeita = Contagem.reconstruir(inicio: inicio, recaidas: [hora(250), hora(100), hora(100)])
        XCTAssertEqual(refeita, normal)
        XCTAssertEqual(refeita.periodos.count, 2)
        XCTAssertEqual(refeita.total(em: hora(400)), 400)
    }
}
