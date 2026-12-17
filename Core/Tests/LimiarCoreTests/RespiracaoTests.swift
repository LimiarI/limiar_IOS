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
}
