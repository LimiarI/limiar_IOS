import XCTest
@testable import LimiarCore

final class RotinaTests: XCTestCase {
    private var utc: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "UTC")!
        return c
    }

    func testNoMaximoQuatroAvisosEHorariosDificeisPrimeiro() {
        let todos = [(hora: 7, minuto: 30), (hora: 14, minuto: 0), (hora: 21, minuto: 30), (hora: 23, minuto: 30)]
        let dia = Agenda.dia(dificeis: todos, frase: true, boas: true, ofensiva: true)
        XCTAssertEqual(dia.map(\.tipo), [.antes, .antes, .antes, .antes])
        XCTAssertLessThanOrEqual(Agenda.diasCheios * Agenda.porDia + Agenda.reforcos.count, 64)
    }

    func testSemAvisoDasOitoQuandoJaHaAvisoCedo() {
        let dia = Agenda.dia(dificeis: [(hora: 7, minuto: 30)], frase: true, boas: true, ofensiva: false)
        XCTAssertEqual(dia.map(\.tipo), [.antes, .boas])
    }

    func testSemana() {
        let agora = Date(timeIntervalSince1970: 30 * 86_400 + 43_200)
        let velho = agora.addingTimeInterval(-8 * 86_400)
        let registros = [
            Registro(data: agora, tipo: .vitoria, habito: "x", antes: 3, depois: 1),
            Registro(data: agora, tipo: .vitoria, habito: "x"),
            Registro(data: velho, tipo: .vitoria, habito: "x", antes: 3, depois: 1),
        ]
        let s = Semana(registros: registros, sos: [agora, velho], diasBons: [Dia.chave(agora, calendario: utc)],
                       agora: agora, calendario: utc)
        XCTAssertEqual([s.ondas, s.medidas, s.baixou, s.sos, s.diasBons], [2, 1, 1, 1, 1])
    }

    func testRegistroVazioNaoEntraNoPadrao() {
        let vazio = Registro(data: Date(), tipo: .vitoria, habito: "x")
        XCTAssertNil(Padroes(registros: [vazio, vazio, vazio], calendario: utc))
    }

    func testRegistroAntigoContinuaAbrindo() throws {
        let antigo = """
        {"id":"00000000-0000-0000-0000-000000000002","data":0,"tipo":"novo","habito":"x",
         "emocao":[],"onde":[],"quem":[],"precisa":[],"pensamento":""}
        """
        let registro = try JSONDecoder().decode(Registro.self, from: Data(antigo.utf8))
        XCTAssertNil(registro.antes)
    }
}
