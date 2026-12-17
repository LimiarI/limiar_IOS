import XCTest
@testable import LimiarCore

final class ContagemTests: XCTestCase {
    private let zero = Date(timeIntervalSince1970: 1_000_000)
    private func depois(_ s: TimeInterval) -> Date { zero.addingTimeInterval(s) }

    func testRecaidaRecomecaSemApagarOTotal() {
        var c = Contagem(inicio: zero)
        c.recair(em: depois(500))
        XCTAssertEqual(c.atual(em: depois(600)), 100)
        XCTAssertEqual(c.recorde(em: depois(600)), 500)
        XCTAssertEqual(c.total(em: depois(600)), 600)
    }

    func testDesfazerVoltaAContagemAnterior() {
        var c = Contagem(inicio: zero)
        c.recair(em: depois(500))
        XCTAssertTrue(c.podeDesfazer)
        c.desfazer()
        XCTAssertFalse(c.podeDesfazer)
        XCTAssertEqual(c.atual(em: depois(600)), 600)
        XCTAssertEqual(c.total(em: depois(600)), 600)
    }

    func testRelogioAtrasadoNaoGeraTempoNegativo() {
        var c = Contagem(inicio: zero)
        XCTAssertEqual(c.atual(em: depois(-50)), 0)
        c.recair(em: depois(-50))
        XCTAssertEqual(c.total(em: zero), 0)
    }

    func testSalvarECarregarMantemODesfazer() throws {
        var c = Contagem(inicio: Date())
        c.recair(em: Date().addingTimeInterval(10.123456))
        let lida = try JSONDecoder().decode(Contagem.self, from: JSONEncoder().encode(c))
        XCTAssertEqual(lida, c)
        XCTAssertTrue(lida.podeDesfazer)
    }

    func testMarcosETextos() {
        XCTAssertEqual(Marcos.proximo(depoisDe: 0)?.nome, "1 hora")
        XCTAssertEqual(Marcos.proximo(depoisDe: 86_400)?.nome, "2 dias")
        XCTAssertEqual(Marcos.proximo(depoisDe: 4 * 3_600)?.nome, "6 horas")
        XCTAssertEqual(Marcos.proximo(depoisDe: 3 * 86_400)?.nome, "5 dias")
        XCTAssertEqual(Marcos.proximo(depoisDe: 400 * 86_400)?.nome, "1 ano e meio")
        XCTAssertNil(Marcos.proximo(depoisDe: 730 * 86_400))
        XCTAssertEqual(Marcos.falta(para: Marcos.todos[0], desde: 3_540), "faltam 1 min para 1 hora")
        XCTAssertEqual(Duracao.curta(86_400), "1 dia")
        XCTAssertEqual(Duracao.relogio(90_061), "01:01:01")
    }
}
