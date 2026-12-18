import XCTest
@testable import LimiarCore

final class FakeTransporte: TransporteHTTP {
    var respostas: [Result<RespostaHTTP, Error>] = []
    private(set) var pedidos: [PedidoHTTP] = []

    func enviar(_ pedido: PedidoHTTP) async throws -> RespostaHTTP {
        pedidos.append(pedido)
        return try respostas.removeFirst().get()
    }
}

final class AutenticacaoTests: XCTestCase {
    private let agora = Date(timeIntervalSince1970: 1_800_000_000)

    private func resp(_ status: Int, _ texto: String) -> RespostaHTTP {
        RespostaHTTP(status: status, corpo: Data(texto.utf8))
    }

    private func sessaoJSON(acesso: String = "A1", renovacao: String = "R1", expiraEm: Int = 1_800_003_600) -> String {
        "{\"access_token\":\"\(acesso)\",\"token_type\":\"bearer\",\"expires_in\":3600,\"expires_at\":\(expiraEm),\"refresh_token\":\"\(renovacao)\",\"user\":{\"id\":\"u-1\",\"email\":\"a@b.com\"}}"
    }

    private func corpo(_ p: PedidoHTTP) throws -> [String: String] {
        let dados = try XCTUnwrap(p.corpo)
        return try XCTUnwrap(JSONSerialization.jsonObject(with: dados) as? [String: String])
    }

    private func cliente(_ t: FakeTransporte, sessao: Sessao? = nil) -> ClienteAuth {
        ClienteAuth(transporte: t, sessao: sessao, relogio: { self.agora })
    }

    // MARK: pedidos

    func testPedidoEntrar() throws {
        let p = PedidosAuth.entrar(email: "a@b.com", senha: "segredo123")
        XCTAssertEqual(p.metodo, "POST")
        XCTAssertEqual(p.caminho, "/auth/v1/token?grant_type=password")
        XCTAssertEqual(try corpo(p), ["email": "a@b.com", "password": "segredo123"])
        XCTAssertNil(p.token)
    }

    func testPedidoConfirmarUsaOTipoCerto() throws {
        let c = PedidosAuth.confirmar(email: "a@b.com", codigo: "123456", tipo: .cadastro)
        XCTAssertEqual(c.caminho, "/auth/v1/verify")
        XCTAssertEqual(try corpo(c), ["type": "signup", "email": "a@b.com", "token": "123456"])
        let r = PedidosAuth.confirmar(email: "a@b.com", codigo: "654321", tipo: .recuperacao)
        XCTAssertEqual(try corpo(r)["type"], "recovery")
    }

    func testPedidoAppleEOutros() throws {
        let a = PedidosAuth.apple(idToken: "jwt", nonce: "n")
        XCTAssertEqual(a.caminho, "/auth/v1/token?grant_type=id_token")
        XCTAssertEqual(try corpo(a), ["provider": "apple", "id_token": "jwt", "nonce": "n"])
        let s = PedidosAuth.definirSenha("nova12345", token: "T")
        XCTAssertEqual(s.metodo, "PUT")
        XCTAssertEqual(s.token, "T")
        let o = PedidosAuth.sair(token: "T")
        XCTAssertEqual(o.caminho, "/auth/v1/logout?scope=local")
        XCTAssertNil(o.corpo)
        let x = PedidosAuth.excluirConta(token: "T")
        XCTAssertEqual(x.metodo, "POST")
        XCTAssertEqual(x.caminho, "/rest/v1/rpc/excluir_minha_conta")
        XCTAssertEqual(x.token, "T")
        XCTAssertEqual(x.corpo, Data("{}".utf8))
        XCTAssertEqual(try corpo(PedidosAuth.renovar(renovacao: "R")), ["refresh_token": "R"])
        XCTAssertEqual(try corpo(PedidosAuth.recuperar(email: "a@b.com")), ["email": "a@b.com"])
        XCTAssertEqual(try corpo(PedidosAuth.reenviar(email: "a@b.com")), ["type": "signup", "email": "a@b.com"])
    }

    // MARK: respostas

    func testLeSessao() throws {
        let s = try PedidosAuth.sessao(de: resp(200, sessaoJSON()), agora: agora)
        XCTAssertEqual(s.acesso, "A1")
        XCTAssertEqual(s.renovacao, "R1")
        XCTAssertEqual(s.usuarioId, "u-1")
        XCTAssertEqual(s.email, "a@b.com")
        XCTAssertEqual(s.expiraEm, Date(timeIntervalSince1970: 1_800_003_600))
    }

    func testSessaoSemExpiraEmUsaExpiresIn() throws {
        let texto = "{\"access_token\":\"A\",\"refresh_token\":\"R\",\"expires_in\":120,\"user\":{\"id\":\"u\"}}"
        let s = try PedidosAuth.sessao(de: resp(200, texto), agora: agora)
        XCTAssertEqual(s.expiraEm, agora.addingTimeInterval(120))
        XCTAssertNil(s.email)
    }

    func testRespostaIncompletaViraErroDeResposta() {
        XCTAssertThrowsError(try PedidosAuth.sessao(de: resp(200, "{}"), agora: agora)) {
            XCTAssertEqual($0 as? ErroAuth, .resposta)
        }
    }

    func testMapaDeErros() {
        func erro(_ status: Int, _ texto: String) -> ErroAuth { PedidosAuth.erro(de: resp(status, texto)) }
        XCTAssertEqual(erro(400, "{\"code\":400,\"error_code\":\"invalid_credentials\",\"msg\":\"Invalid login credentials\"}"), .credenciais)
        XCTAssertEqual(erro(400, "{\"error\":\"invalid_grant\",\"error_description\":\"Invalid login credentials\"}"), .credenciais)
        XCTAssertEqual(erro(400, "{\"error\":\"invalid_grant\",\"error_description\":\"Invalid Refresh Token: Already Used\"}"), .sessaoExpirada)
        XCTAssertEqual(erro(400, "{\"error_code\":\"email_not_confirmed\",\"msg\":\"Email not confirmed\"}"), .emailNaoConfirmado)
        XCTAssertEqual(erro(403, "{\"error_code\":\"otp_expired\",\"msg\":\"Token has expired or is invalid\"}"), .codigoInvalido)
        XCTAssertEqual(erro(422, "{\"error_code\":\"user_already_exists\",\"msg\":\"User already registered\"}"), .emailJaCadastrado)
        XCTAssertEqual(erro(422, "{\"error_code\":\"weak_password\",\"msg\":\"Password should be at least 8 characters\"}"), .senhaFraca)
        XCTAssertEqual(erro(429, "{\"error_code\":\"over_email_send_rate_limit\",\"msg\":\"email rate limit exceeded\"}"), .limite)
        XCTAssertEqual(erro(429, "{}"), .limite)
        XCTAssertEqual(erro(401, "{\"error_code\":\"bad_jwt\",\"msg\":\"invalid JWT\"}"), .sessaoExpirada)
        XCTAssertEqual(erro(500, "{\"msg\":\"falhou\"}"), .servidor("falhou"))
        XCTAssertEqual(erro(502, "nao e json"), .servidor("HTTP 502"))
    }

    // MARK: cliente

    func testEntrarGuardaASessaoEAvisa() async throws {
        let t = FakeTransporte()
        t.respostas = [.success(resp(200, sessaoJSON()))]
        let c = cliente(t)
        var avisos: [Sessao?] = []
        c.aoMudar = { avisos.append($0) }
        let s = try await c.entrar(email: "a@b.com", senha: "segredo123")
        XCTAssertEqual(c.sessao, s)
        XCTAssertEqual(avisos.count, 1)
        XCTAssertEqual(t.pedidos.count, 1)
    }

    func testEntrarComSenhaErradaNaoGuardaNada() async {
        let t = FakeTransporte()
        t.respostas = [.success(resp(400, "{\"error_code\":\"invalid_credentials\",\"msg\":\"x\"}"))]
        let c = cliente(t)
        do {
            try await c.entrar(email: "a@b.com", senha: "errada")
            XCTFail("deveria falhar")
        } catch {
            XCTAssertEqual(error as? ErroAuth, .credenciais)
        }
        XCTAssertNil(c.sessao)
    }

    func testSemInternetViraSemConexao() async {
        let t = FakeTransporte()
        t.respostas = [.failure(URLError(.notConnectedToInternet))]
        let c = cliente(t)
        do {
            try await c.entrar(email: "a@b.com", senha: "x")
            XCTFail("deveria falhar")
        } catch {
            XCTAssertEqual(error as? ErroAuth, .semConexao)
        }
    }

    func testCriarContaSemSessaoEConfirmarComCodigo() async throws {
        let t = FakeTransporte()
        t.respostas = [.success(resp(200, "{\"id\":\"u-1\",\"email\":\"a@b.com\"}")),
                       .success(resp(200, sessaoJSON()))]
        let c = cliente(t)
        try await c.criarConta(email: "a@b.com", senha: "segredo123")
        XCTAssertNil(c.sessao)
        let s = try await c.confirmar(email: "a@b.com", codigo: "123456", tipo: .cadastro)
        XCTAssertEqual(c.sessao, s)
    }

    func testCodigoErradoNaoEntra() async {
        let t = FakeTransporte()
        t.respostas = [.success(resp(403, "{\"error_code\":\"otp_expired\",\"msg\":\"Token has expired or is invalid\"}"))]
        let c = cliente(t)
        do {
            try await c.confirmar(email: "a@b.com", codigo: "000000", tipo: .cadastro)
            XCTFail("deveria falhar")
        } catch {
            XCTAssertEqual(error as? ErroAuth, .codigoInvalido)
        }
        XCTAssertNil(c.sessao)
    }

    func testTokenLongeDeVencerNaoChamaARede() async throws {
        let t = FakeTransporte()
        let s = Sessao(acesso: "A", renovacao: "R", expiraEm: agora.addingTimeInterval(3000), usuarioId: "u", email: nil)
        let c = cliente(t, sessao: s)
        let token = try await c.tokenValido()
        XCTAssertEqual(token, "A")
        XCTAssertTrue(t.pedidos.isEmpty)
    }

    func testTokenPertoDeVencerRenova() async throws {
        let t = FakeTransporte()
        t.respostas = [.success(resp(200, sessaoJSON(acesso: "A2", renovacao: "R2")))]
        let s = Sessao(acesso: "A", renovacao: "R", expiraEm: agora.addingTimeInterval(30), usuarioId: "u", email: nil)
        let c = cliente(t, sessao: s)
        var salvos: [Sessao?] = []
        c.aoMudar = { salvos.append($0) }
        let token = try await c.tokenValido()
        XCTAssertEqual(token, "A2")
        XCTAssertEqual(c.sessao?.renovacao, "R2")
        XCTAssertEqual(salvos.count, 1)
        XCTAssertEqual(try corpo(t.pedidos[0]), ["refresh_token": "R"])
    }

    func testRenovacaoRecusadaSaiDaConta() async {
        let t = FakeTransporte()
        t.respostas = [.success(resp(400, "{\"error\":\"invalid_grant\",\"error_description\":\"Invalid Refresh Token: Already Used\"}"))]
        let s = Sessao(acesso: "A", renovacao: "R", expiraEm: agora.addingTimeInterval(-10), usuarioId: "u", email: nil)
        let c = cliente(t, sessao: s)
        do {
            _ = try await c.tokenValido()
            XCTFail("deveria falhar")
        } catch {
            XCTAssertEqual(error as? ErroAuth, .sessaoExpirada)
        }
        XCTAssertNil(c.sessao)
    }

    func testSemInternetNaRenovacaoMantemALogada() async {
        let t = FakeTransporte()
        t.respostas = [.failure(URLError(.notConnectedToInternet))]
        let s = Sessao(acesso: "A", renovacao: "R", expiraEm: agora.addingTimeInterval(-10), usuarioId: "u", email: nil)
        let c = cliente(t, sessao: s)
        do {
            _ = try await c.tokenValido()
            XCTFail("deveria falhar")
        } catch {
            XCTAssertEqual(error as? ErroAuth, .semConexao)
        }
        XCTAssertEqual(c.sessao, s)
    }

    func testSairApagaMesmoSemInternet() async {
        let t = FakeTransporte()
        t.respostas = [.failure(URLError(.notConnectedToInternet))]
        let s = Sessao(acesso: "A", renovacao: "R", expiraEm: agora.addingTimeInterval(3000), usuarioId: "u", email: nil)
        let c = cliente(t, sessao: s)
        await c.sair()
        XCTAssertNil(c.sessao)
        XCTAssertEqual(t.pedidos.first?.token, "A")
    }

    func testExcluirContaTiraASessaoSoDepoisDoServidor() async throws {
        let t = FakeTransporte()
        t.respostas = [.success(resp(204, ""))]
        let s = Sessao(acesso: "A", renovacao: "R", expiraEm: agora.addingTimeInterval(3000), usuarioId: "u", email: nil)
        let c = cliente(t, sessao: s)
        try await c.excluirConta()
        XCTAssertNil(c.sessao)
        XCTAssertEqual(t.pedidos.first?.caminho, "/rest/v1/rpc/excluir_minha_conta")
        XCTAssertEqual(t.pedidos.first?.token, "A")
    }

    func testExcluirContaSemInternetMantemASessao() async {
        let t = FakeTransporte()
        t.respostas = [.failure(URLError(.notConnectedToInternet))]
        let s = Sessao(acesso: "A", renovacao: "R", expiraEm: agora.addingTimeInterval(3000), usuarioId: "u", email: nil)
        let c = cliente(t, sessao: s)
        do {
            try await c.excluirConta()
            XCTFail("devia falhar")
        } catch {
            XCTAssertEqual(error as? ErroAuth, .semConexao)
        }
        XCTAssertNotNil(c.sessao)
    }

    func testExcluirContaRecusadaMantemASessao() async {
        let t = FakeTransporte()
        t.respostas = [.success(resp(500, "{\"message\":\"falhou\"}"))]
        let s = Sessao(acesso: "A", renovacao: "R", expiraEm: agora.addingTimeInterval(3000), usuarioId: "u", email: nil)
        let c = cliente(t, sessao: s)
        do {
            try await c.excluirConta()
            XCTFail("devia falhar")
        } catch {
            XCTAssertEqual(error as? ErroAuth, .servidor("falhou"))
        }
        XCTAssertNotNil(c.sessao)
    }

    func testSessaoVencidaComMargem() {
        let s = Sessao(acesso: "A", renovacao: "R", expiraEm: agora.addingTimeInterval(61), usuarioId: "u", email: nil)
        XCTAssertFalse(s.vencida(em: agora))
        XCTAssertTrue(s.vencida(em: agora.addingTimeInterval(2)))
    }
}
