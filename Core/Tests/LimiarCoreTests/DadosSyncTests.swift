import XCTest
@testable import LimiarCore

final class DadosSyncTests: XCTestCase {
    private func hora(_ segundos: Double) -> Date { Date(timeIntervalSince1970: segundos) }
    private func id(_ fim: String) -> UUID { UUID(uuidString: "00000000-0000-0000-0000-0000000000" + fim)! }

    private func exemplo() -> DadosSync {
        var d = DadosSync()
        d.habitos = ["Redes sociais", "Outro"]
        d.motivos = ["Saúde"]
        d.horarios = ["Noite"]
        d.gatilhos = ["Tédio"]
        d.guiaConcluido = true
        d.seProprio = "for noite"
        d.nomePessoa = "Ana"
        d.nomeDiscreto = false
        d.tema = "mare"
        d.luz = "claro"
        d.avisoBoas = true
        d.boasExtras = ["Alongar"]
        var contagem = Contagem(inicio: hora(0))
        contagem.recair(em: hora(100))
        d.contagens = ["Redes sociais": contagem]
        d.registros = [
            Registro(id: id("A1"), data: hora(100), tipo: .recaida, habito: "Redes sociais"),
            Registro(id: id("A2"), data: hora(200), tipo: .vitoria, habito: "Redes sociais",
                     emocao: ["Tédio"], antes: 3, depois: 1),
        ]
        d.planos = [
            Plano(id: id("B2"), se: "for noite", entao: "respirar"),
            Plano(id: id("B1"), se: "for manhã", entao: "caminhar", ativo: false),
        ]
        d.ondas = [hora(200)]
        d.sos = [hora(150), hora(160)]
        d.diasAtivos = ["2026-12-17", "2026-12-18"]
        d.diasRespirados = ["2026-12-18"]
        d.planoFeito = ["2026-12-17"]
        d.humor = ["2026-12-18": 2]
        d.boas = ["2026-12-18": ["Caminhar", "Ler"]]
        d.alivioUsado = ["2026-12-17": ["Respirar"]]
        d.marcoCelebrado = ["Redes sociais": 3600]
        return d
    }

    /// Cada aparelho recebe a fila do outro, como se o servidor estivesse no meio.
    private func trocar(_ a: inout EstadoSync, _ b: inout EstadoSync) {
        let deA = Sincronia.pendentes(a)
        let deB = Sincronia.pendentes(b)
        Sincronia.mesclar(deB, em: &a)
        Sincronia.mesclar(deA, em: &b)
    }

    func testIdaEVoltaDeixaOsDadosIguais() {
        let d = exemplo()
        XCTAssertEqual(DadosSync(itens: d.itens()), d)
    }

    func testDadosVaziosVoltamVazios() {
        XCTAssertEqual(DadosSync(itens: DadosSync().itens()), DadosSync())
    }

    func testOsItensSaemSempreIguais() {
        XCTAssertEqual(exemplo().itens(), exemplo().itens())
    }

    func testOrdemDosPlanosSeMantem() {
        let volta = DadosSync(itens: exemplo().itens())
        XCTAssertEqual(volta.planos?.map(\.id), [id("B2"), id("B1")])
    }

    func testListaDePlanosVaziaNaoVoltaAoPlanoSugerido() {
        var d = DadosSync()
        d.planos = []
        XCTAssertEqual(DadosSync(itens: d.itens()).planos, [])
        XCTAssertNil(DadosSync(itens: DadosSync().itens()).planos)
    }

    func testRegistrosDeDoisAparelhosSeSomam() {
        var a = EstadoSync()
        var b = EstadoSync()
        var da = DadosSync()
        da.registros = [Registro(id: id("C1"), data: hora(10), tipo: .vitoria, habito: "X")]
        var db = DadosSync()
        db.registros = [Registro(id: id("C2"), data: hora(20), tipo: .recaida, habito: "X")]
        Sincronia.registrar(da.itens(), em: &a, agora: hora(100), dispositivo: "A")
        Sincronia.registrar(db.itens(), em: &b, agora: hora(101), dispositivo: "B")
        trocar(&a, &b)
        let junto = DadosSync(itens: Sincronia.retrato(a))
        XCTAssertEqual(junto.registros?.map(\.id), [id("C1"), id("C2")])
        XCTAssertEqual(DadosSync(itens: Sincronia.retrato(b)).registros, junto.registros)
    }

    func testRecaidasDeDoisAparelhosOfflineSomamNoContador() {
        let inicio = hora(0)
        var a = EstadoSync()
        var b = EstadoSync()
        var da = DadosSync()
        var ca = Contagem(inicio: inicio)
        ca.recair(em: hora(100))
        da.contagens = ["X": ca]
        var db = DadosSync()
        var cb = Contagem(inicio: inicio)
        cb.recair(em: hora(200))
        db.contagens = ["X": cb]
        Sincronia.registrar(da.itens(), em: &a, agora: hora(500), dispositivo: "A")
        Sincronia.registrar(db.itens(), em: &b, agora: hora(501), dispositivo: "B")
        trocar(&a, &b)
        for estado in [a, b] {
            let contagem = DadosSync(itens: Sincronia.retrato(estado)).contagens?["X"]
            XCTAssertEqual(contagem?.periodos.count, 2)
            XCTAssertEqual(contagem?.recaidas, [hora(100), hora(200)])
            XCTAssertEqual(contagem?.total(em: hora(300)), 300)
        }
    }

    func testApagarRegistroChegaAoOutroAparelho() {
        var a = EstadoSync()
        var b = EstadoSync()
        var antes = DadosSync()
        antes.registros = [Registro(id: id("D1"), data: hora(10), tipo: .vitoria, habito: "X")]
        Sincronia.registrar(antes.itens(), em: &a, agora: hora(100), dispositivo: "A")
        trocar(&a, &b)
        XCTAssertEqual(DadosSync(itens: Sincronia.retrato(b)).registros?.count, 1)
        Sincronia.registrar(DadosSync().itens(), em: &a, agora: hora(200), dispositivo: "A")
        trocar(&a, &b)
        XCTAssertNil(DadosSync(itens: Sincronia.retrato(b)).registros)
    }

    func testDesfazerRecaidaChegaAoOutroAparelho() {
        var a = EstadoSync()
        var b = EstadoSync()
        var d = DadosSync()
        var c = Contagem(inicio: hora(0))
        c.recair(em: hora(100))
        d.contagens = ["X": c]
        Sincronia.registrar(d.itens(), em: &a, agora: hora(500), dispositivo: "A")
        trocar(&a, &b)
        c.desfazer()
        d.contagens = ["X": c]
        Sincronia.registrar(d.itens(), em: &a, agora: hora(600), dispositivo: "A")
        trocar(&a, &b)
        let contagem = DadosSync(itens: Sincronia.retrato(b)).contagens?["X"]
        XCTAssertEqual(contagem?.periodos.count, 0)
        XCTAssertEqual(contagem?.inicio, hora(0))
    }

    func testBonsHabitosDoMesmoDiaEmDoisAparelhosSeSomam() {
        var a = EstadoSync()
        var b = EstadoSync()
        var da = DadosSync()
        da.boas = ["2026-12-18": ["Caminhar"]]
        var db = DadosSync()
        db.boas = ["2026-12-18": ["Ler"]]
        Sincronia.registrar(da.itens(), em: &a, agora: hora(10), dispositivo: "A")
        Sincronia.registrar(db.itens(), em: &b, agora: hora(11), dispositivo: "B")
        trocar(&a, &b)
        XCTAssertEqual(DadosSync(itens: Sincronia.retrato(a)).boas?["2026-12-18"], ["Caminhar", "Ler"])
    }

    func testContagemSeRefazPelasRecaidas() {
        var c = Contagem(inicio: hora(0))
        c.recair(em: hora(100))
        c.recair(em: hora(250))
        XCTAssertEqual(c.inicioOriginal, hora(0))
        XCTAssertEqual(c.recaidas, [hora(100), hora(250)])
        XCTAssertEqual(Contagem.reconstruir(inicio: c.inicioOriginal, recaidas: c.recaidas), c)
    }
}
