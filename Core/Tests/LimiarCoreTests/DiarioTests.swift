import XCTest
@testable import LimiarCore

final class DiarioTests: XCTestCase {
    private var utc: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "UTC")!
        return c
    }

    private func as_(_ hora: Int, _ emocao: String) -> Registro {
        Registro(data: Date(timeIntervalSince1970: Double(hora) * 3_600), tipo: .novo, habito: "x", emocao: [emocao])
    }

    func testPrecisaDeTresRegistros() {
        XCTAssertNil(Padroes(registros: [as_(22, "Tédio"), as_(22, "Tédio")], calendario: utc))
    }

    func testFaixaEEmocaoMaisComuns() throws {
        let p = try XCTUnwrap(Padroes(registros: [as_(21, "Tédio"), as_(23, "Tédio"), as_(2, "Raiva")], calendario: utc))
        XCTAssertEqual(Padroes.faixas[p.pico], "22h")
        XCTAssertEqual(p.porHorario[5], 1)
        XCTAssertEqual(p.emocoes.first?.nome, "Tédio")
        XCTAssertEqual(p.emocoes.first?.vezes, 2)
    }
}
