import XCTest
@testable import LimiarCore

final class OfensivaTests: XCTestCase {
    private var utc: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "UTC")!
        return c
    }

    private func dia(_ d: Int) -> Date {
        utc.date(from: DateComponents(year: 2026, month: 12, day: d, hour: 12))!
    }

    private func ativos(_ dias: [Int]) -> Set<String> {
        Set(dias.map { Dia.chave(dia($0), calendario: utc) })
    }

    private func ofensiva(_ dias: [Int], hoje: Int) -> Ofensiva {
        Ofensiva(ativos: ativos(dias), hoje: dia(hoje), calendario: utc)
    }

    func testSemAtividade() {
        XCTAssertEqual(ofensiva([], hoje: 10).dias, 0)
    }

    func testHojeAindaNaoContaComoFalta() {
        let o = ofensiva([1, 2, 3], hoje: 4)
        XCTAssertEqual(o.dias, 3)
        XCTAssertEqual(o.folgas, 2)
    }

    func testFolgaCobreAFalta() {
        let o = ofensiva([1, 2, 4], hoje: 4)
        XCTAssertEqual(o.dias, 3)
        XCTAssertEqual(o.folgas, 1)
        XCTAssertEqual(o.diasDeFolga, ativos([3]))
    }

    func testSemFolgaRecomeca() {
        let o = ofensiva([1, 2, 6], hoje: 6)
        XCTAssertEqual(o.dias, 1)
        XCTAssertEqual(o.folgas, 2)
    }

    func testProximoPremio() {
        XCTAssertEqual(ofensiva([1, 2, 3], hoje: 3).proximoPremio, 7)
    }
}
