import XCTest
@testable import LimiarCore

final class ContextoTests: XCTestCase {
    private var utc: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "UTC")!
        return c
    }

    private let base = Date(timeIntervalSince1970: 100 * 86_400)

    private func em(_ dias: Int, _ hora: Int) -> Date {
        base.addingTimeInterval(Double(-dias) * 86_400 + Double(hora) * 3_600)
    }

    private func recaida(_ dias: Int, _ hora: Int, habito: String = "x") -> Registro {
        Registro(data: em(dias, hora), tipo: .recaida, habito: habito)
    }

    private func vitoria(_ dias: Int, _ hora: Int, antes: Int? = 3, depois: Int? = 1,
                         ajudou: [String] = ["Caminhar"], habito: String = "x") -> Registro {
        Registro(data: em(dias, hora), tipo: .vitoria, habito: habito, antes: antes, depois: depois, ajudou: ajudou)
    }

    private func contexto(_ r: [Registro], faixa: Faixa = .madrugada, habito: String = "x") -> Contexto {
        Contexto(registros: r, habito: habito, faixa: faixa, agora: em(0, 3), calendario: utc)
    }

    func testFaixas() {
        XCTAssertEqual(Faixa.de(em(0, 3), calendario: utc), .madrugada)
        XCTAssertEqual(Faixa.de(em(0, 9), calendario: utc), .manha)
        XCTAssertEqual(Faixa.de(em(0, 15), calendario: utc), .tarde)
        XCTAssertEqual(Faixa.de(em(0, 23), calendario: utc), .noite)
    }

    func testSemDadosNaoDizNada() {
        let c = contexto([])
        XCTAssertEqual(c.nivel, .nenhum)
        XCTAssertTrue(c.linhasSOS().isEmpty)
        XCTAssertNil(c.convitePlano())
    }

    func testNiveis() {
        XCTAssertEqual(contexto([recaida(1, 2), recaida(2, 3)]).nivel, .nenhum)
        XCTAssertEqual(contexto([recaida(1, 2), recaida(2, 3), recaida(3, 1)]).nivel, .cauteloso)
        XCTAssertEqual(contexto((1...6).map { recaida($0, 2) }).nivel, .firme)
    }

    func testMadrugadaNaoMisturaComManha() {
        let c = contexto([recaida(1, 2), recaida(2, 9), recaida(3, 10), recaida(4, 11)])
        XCTAssertEqual(c.recaidas, 1)
    }

    func testHabitosNaoMisturam() {
        let c = contexto([recaida(1, 2, habito: "y"), recaida(2, 2, habito: "y"), recaida(3, 2, habito: "y")])
        XCTAssertEqual(c.momentos, 0)
    }

    func testSoAjudouQuandoAVontadeBaixou() {
        let sem = vitoria(1, 2, antes: 2, depois: 3, ajudou: ["Ler"])
        let com = vitoria(2, 2, antes: 3, depois: 1, ajudou: ["Caminhar"])
        XCTAssertEqual(contexto([sem, com]).ajudou, ["Caminhar"])
        XCTAssertTrue(contexto([sem]).ajudou.isEmpty)
    }

    func testAjudouDeOutraFaixaComFraseDiferente() {
        let c = contexto([vitoria(1, 15)])
        XCTAssertFalse(c.ajudouNestaFaixa)
        XCTAssertTrue(c.linhasSOS().contains { $0.hasPrefix("Já ajudou você") })
    }

    func testDiasSeguidosComRecaida() {
        XCTAssertEqual(contexto([recaida(0, 1), recaida(1, 2), recaida(2, 3)]).diasSeguidosComRecaida, 3)
        XCTAssertEqual(contexto([recaida(1, 2), recaida(2, 3)]).diasSeguidosComRecaida, 2)
        XCTAssertEqual(contexto([recaida(1, 2), recaida(3, 3)]).diasSeguidosComRecaida, 1)
        XCTAssertTrue(contexto([recaida(0, 1), recaida(1, 2)]).linhasRecaida().first?.contains("2 dias seguidos") == true)
    }

    func testFrequentesEMaisFrequente() {
        let r = [recaida(1, 2), recaida(2, 3), recaida(3, 1), recaida(4, 14)]
        XCTAssertEqual(Contexto.frequentes(registros: r, habito: "x", calendario: utc), [.madrugada])
        XCTAssertEqual(Contexto.maisFrequente(registros: r, habito: "x", calendario: utc), .madrugada)
        let empate = [recaida(1, 2), recaida(2, 3), recaida(3, 1), recaida(1, 20), recaida(2, 21), recaida(3, 22)]
        XCTAssertNil(Contexto.maisFrequente(registros: empate, habito: "x", calendario: utc))
    }

    func testBaixou() {
        XCTAssertTrue(Registro(data: base, tipo: .vitoria, habito: "x", antes: 3, depois: 1).baixou)
        XCTAssertFalse(Registro(data: base, tipo: .vitoria, habito: "x", antes: 1, depois: 1).baixou)
        XCTAssertTrue(Registro(data: base, tipo: .vitoria, habito: "x", depois: 0).baixou)
        XCTAssertFalse(Registro(data: base, tipo: .vitoria, habito: "x").baixou)
    }

    func testPicoSoQuandoSeRepete() {
        let espalhado = [as_(2), as_(10), as_(14)]
        XCTAssertFalse(Padroes(registros: espalhado, calendario: utc)!.temPico)
        let junto = [as_(21), as_(23), as_(2)]
        XCTAssertTrue(Padroes(registros: junto, calendario: utc)!.temPico)
    }

    private func as_(_ hora: Int) -> Registro {
        Registro(data: Date(timeIntervalSince1970: Double(hora) * 3_600), tipo: .novo, habito: "x", emocao: ["Tédio"])
    }

    func testRevisaoSemanal() {
        let r = [recaida(1, 2), recaida(2, 3), recaida(3, 1), vitoria(1, 3), vitoria(2, 2)]
        let linhas = Revisao.linhas(registros: r, habito: "x", agora: em(0, 12), calendario: utc)
        XCTAssertTrue(linhas.contains("Você anotou mais momentos difíceis de madrugada."))
        XCTAssertTrue(linhas.contains("Caminhar foi uma das estratégias que mais ajudaram."))
        XCTAssertTrue(Revisao.linhas(registros: [], habito: "x", agora: em(0, 12), calendario: utc).isEmpty)
    }
}

final class HumorEVontadesTests: XCTestCase {
    private var utc: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "UTC")!
        return c
    }

    private func dia(_ n: Int) -> Date { Date(timeIntervalSince1970: Double(n) * 86_400 + 12 * 3_600) }
    private func chave(_ n: Int) -> String { Dia.chave(dia(n), calendario: utc) }
    private func nota(_ n: Int) -> Registro { Registro(data: dia(n), tipo: .recaida, habito: "x") }

    func testPoucosDiasNaoAfirmaNada() {
        XCTAssertNil(HumorEVontades.linha(humor: [chave(1): 4, chave(2): 1], registros: [], calendario: utc))
        let l = HumorEVontades.linha(humor: [chave(1): 4, chave(2): 1, chave(3): 0], registros: [nota(1)], calendario: utc)
        XCTAssertTrue(l?.hasPrefix("Poucos dias") == true)
    }

    func testDiasMalComMaisAnotacoes() {
        var humor: [String: Int] = [:]
        for n in 1...3 { humor[chave(n)] = 4 }
        for n in 4...7 { humor[chave(n)] = 1 }
        let l = HumorEVontades.linha(humor: humor, registros: [nota(1), nota(2), nota(3), nota(4)], calendario: utc)
        XCTAssertEqual(l, "Nos dias em que você marcou “mal”, anotou vontades em 3 de 3. Nos outros, em 1 de 4.")
    }

    func testSemPadrao() {
        var humor: [String: Int] = [:]
        for n in 1...3 { humor[chave(n)] = 4 }
        for n in 4...7 { humor[chave(n)] = 1 }
        let l = HumorEVontades.linha(humor: humor, registros: [nota(1), nota(4)], calendario: utc)
        XCTAssertTrue(l?.hasPrefix("Por enquanto") == true)
    }
}
