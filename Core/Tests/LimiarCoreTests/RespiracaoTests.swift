import XCTest
@testable import LimiarCore

final class RespiracaoTests: XCTestCase {
    func testFases() {
        XCTAssertTrue(Respiracao.puxando(em: 3.9))
        XCTAssertFalse(Respiracao.puxando(em: 4))
        XCTAssertTrue(Respiracao.puxando(em: 10))
        XCTAssertEqual(Respiracao.numero(em: 0), 1)
        XCTAssertEqual(Respiracao.numero(em: 500), 6)
    }

    func testSomAcompanhaOCiclo() {
        XCTAssertEqual(Respiracao.volume(em: 0), 0)
        XCTAssertEqual(Respiracao.volume(em: 3.2), 0.6, accuracy: 0.001)
        XCTAssertEqual(Respiracao.volume(em: 13.2), 0.6, accuracy: 0.001)
        XCTAssertEqual(Respiracao.corte(em: 3.6), 1_600, accuracy: 0.001)
    }
}
