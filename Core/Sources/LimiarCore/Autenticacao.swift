import Foundation

/// Login na conta (Supabase Auth), sem depender de biblioteca de terceiros.
/// Tudo aqui é lógica pura: monta os pedidos, lê as respostas e cuida da sessão.
/// Quem faz a chamada de rede de verdade é o app (um `TransporteHTTP`).

public struct Sessao: Codable, Equatable {
    public var acesso: String
    public var renovacao: String
    public var expiraEm: Date
    public var usuarioId: String
    public var email: String?

    public init(acesso: String, renovacao: String, expiraEm: Date, usuarioId: String, email: String?) {
        self.acesso = acesso
        self.renovacao = renovacao
        self.expiraEm = expiraEm
        self.usuarioId = usuarioId
        self.email = email
    }

    /// Vencida (ou quase): hora de renovar antes de usar.
    public func vencida(em agora: Date, margem: TimeInterval = 60) -> Bool {
        agora.addingTimeInterval(margem) >= expiraEm
    }
}

public enum ErroAuth: Error, Equatable {
    case semConexao
    case credenciais
    case emailNaoConfirmado
    case codigoInvalido
    case emailJaCadastrado
    case senhaFraca
    case limite
    case sessaoExpirada
    case resposta
    case servidor(String)
}

public enum TipoCodigo: String {
    case cadastro = "signup"
    case recuperacao = "recovery"
}

public struct PedidoHTTP: Equatable {
    public var metodo: String
    public var caminho: String
    public var corpo: Data?
    public var token: String?

    public init(metodo: String, caminho: String, corpo: Data? = nil, token: String? = nil) {
        self.metodo = metodo
        self.caminho = caminho
        self.corpo = corpo
        self.token = token
    }
}

public struct RespostaHTTP {
    public var status: Int
    public var corpo: Data

    public init(status: Int, corpo: Data) {
        self.status = status
        self.corpo = corpo
    }
}

public protocol TransporteHTTP {
    func enviar(_ pedido: PedidoHTTP) async throws -> RespostaHTTP
}

/// Monta os pedidos e lê as respostas. Caminhos relativos à base do projeto.
public enum PedidosAuth {
    private static func json(_ campos: [String: String]) -> Data {
        (try? JSONSerialization.data(withJSONObject: campos, options: [.sortedKeys])) ?? Data()
    }

    private static func enviar(_ metodo: String, _ caminho: String, _ campos: [String: String], token: String? = nil) -> PedidoHTTP {
        PedidoHTTP(metodo: metodo, caminho: caminho, corpo: json(campos), token: token)
    }

    public static func entrar(email: String, senha: String) -> PedidoHTTP {
        enviar("POST", "/auth/v1/token?grant_type=password", ["email": email, "password": senha])
    }

    public static func criarConta(email: String, senha: String) -> PedidoHTTP {
        enviar("POST", "/auth/v1/signup", ["email": email, "password": senha])
    }

    public static func confirmar(email: String, codigo: String, tipo: TipoCodigo) -> PedidoHTTP {
        enviar("POST", "/auth/v1/verify", ["type": tipo.rawValue, "email": email, "token": codigo])
    }

    public static func reenviar(email: String) -> PedidoHTTP {
        enviar("POST", "/auth/v1/resend", ["type": "signup", "email": email])
    }

    public static func recuperar(email: String) -> PedidoHTTP {
        enviar("POST", "/auth/v1/recover", ["email": email])
    }

    public static func definirSenha(_ senha: String, token: String) -> PedidoHTTP {
        enviar("PUT", "/auth/v1/user", ["password": senha], token: token)
    }

    public static func renovar(renovacao: String) -> PedidoHTTP {
        enviar("POST", "/auth/v1/token?grant_type=refresh_token", ["refresh_token": renovacao])
    }

    public static func apple(idToken: String, nonce: String) -> PedidoHTTP {
        enviar("POST", "/auth/v1/token?grant_type=id_token", ["provider": "apple", "id_token": idToken, "nonce": nonce])
    }

    public static func sair(token: String) -> PedidoHTTP {
        PedidoHTTP(metodo: "POST", caminho: "/auth/v1/logout?scope=local", corpo: nil, token: token)
    }

    /// Apaga a própria conta no servidor (função `excluir_minha_conta`, migração 0003). Os itens somem junto.
    public static func excluirConta(token: String) -> PedidoHTTP {
        PedidoHTTP(metodo: "POST", caminho: "/rest/v1/rpc/excluir_minha_conta", corpo: Data("{}".utf8), token: token)
    }

    private struct Corpo: Decodable {
        struct Usuario: Decodable {
            var id: String
            var email: String?
        }
        var access_token: String
        var refresh_token: String
        var expires_in: Int?
        var expires_at: Int?
        var user: Usuario?
    }

    /// Lê a sessão de uma resposta de sucesso; se for erro, devolve o erro certo.
    public static func sessao(de r: RespostaHTTP, agora: Date) throws -> Sessao {
        guard (200..<300).contains(r.status) else { throw erro(de: r) }
        guard let c = try? JSONDecoder().decode(Corpo.self, from: r.corpo), let u = c.user else {
            throw ErroAuth.resposta
        }
        let fim: Date
        if let em = c.expires_at {
            fim = Date(timeIntervalSince1970: TimeInterval(em))
        } else {
            fim = agora.addingTimeInterval(TimeInterval(c.expires_in ?? 3600))
        }
        return Sessao(acesso: c.access_token, renovacao: c.refresh_token, expiraEm: fim, usuarioId: u.id, email: u.email)
    }

    /// Traduz o erro do servidor para algo que o app sabe mostrar.
    public static func erro(de r: RespostaHTTP) -> ErroAuth {
        let obj = (try? JSONSerialization.jsonObject(with: r.corpo)) as? [String: Any] ?? [:]
        let codigo = (obj["error_code"] as? String) ?? (obj["error"] as? String) ?? ""
        let msg = (obj["msg"] as? String) ?? (obj["message"] as? String) ?? (obj["error_description"] as? String) ?? ""
        let baixo = msg.lowercased()

        if baixo.contains("refresh token") { return .sessaoExpirada }
        switch codigo {
        case "invalid_credentials", "invalid_grant":
            return .credenciais
        case "email_not_confirmed":
            return .emailNaoConfirmado
        case "otp_expired", "otp_disabled":
            return .codigoInvalido
        case "user_already_exists", "email_exists":
            return .emailJaCadastrado
        case "weak_password":
            return .senhaFraca
        case "over_request_rate_limit", "over_email_send_rate_limit", "over_sms_send_rate_limit":
            return .limite
        case "session_not_found", "session_expired", "refresh_token_not_found",
             "refresh_token_already_used", "bad_jwt", "no_authorization":
            return .sessaoExpirada
        default:
            break
        }
        if r.status == 429 { return .limite }
        if r.status == 401 { return .sessaoExpirada }
        return .servidor(msg.isEmpty ? "HTTP \(r.status)" : msg)
    }
}

/// Guarda a sessão e cuida de renová-la. Sem internet, a pessoa continua logada: só some se o servidor recusar a renovação.
public final class ClienteAuth {
    private let transporte: TransporteHTTP
    private let relogio: () -> Date
    public private(set) var sessao: Sessao?
    /// Chamado a cada mudança de sessão (o app guarda no Keychain).
    public var aoMudar: ((Sessao?) -> Void)?

    public init(transporte: TransporteHTTP, sessao: Sessao? = nil, relogio: @escaping () -> Date = { Date() }) {
        self.transporte = transporte
        self.sessao = sessao
        self.relogio = relogio
    }

    private func definir(_ nova: Sessao?) {
        sessao = nova
        aoMudar?(nova)
    }

    private func enviar(_ pedido: PedidoHTTP) async throws -> RespostaHTTP {
        do {
            return try await transporte.enviar(pedido)
        } catch {
            throw ErroAuth.semConexao
        }
    }

    private func exigirSucesso(_ r: RespostaHTTP) throws {
        guard (200..<300).contains(r.status) else { throw PedidosAuth.erro(de: r) }
    }

    @discardableResult
    public func entrar(email: String, senha: String) async throws -> Sessao {
        let r = try await enviar(PedidosAuth.entrar(email: email, senha: senha))
        let s = try PedidosAuth.sessao(de: r, agora: relogio())
        definir(s)
        return s
    }

    /// Cria a conta. Com confirmação por código, não volta sessão: a pessoa digita o código depois.
    public func criarConta(email: String, senha: String) async throws {
        let r = try await enviar(PedidosAuth.criarConta(email: email, senha: senha))
        try exigirSucesso(r)
        if let s = try? PedidosAuth.sessao(de: r, agora: relogio()) { definir(s) }
    }

    @discardableResult
    public func confirmar(email: String, codigo: String, tipo: TipoCodigo) async throws -> Sessao {
        let r = try await enviar(PedidosAuth.confirmar(email: email, codigo: codigo, tipo: tipo))
        let s = try PedidosAuth.sessao(de: r, agora: relogio())
        definir(s)
        return s
    }

    public func reenviar(email: String) async throws {
        try exigirSucesso(try await enviar(PedidosAuth.reenviar(email: email)))
    }

    public func recuperar(email: String) async throws {
        try exigirSucesso(try await enviar(PedidosAuth.recuperar(email: email)))
    }

    public func definirSenha(_ senha: String) async throws {
        let token = try await tokenValido()
        try exigirSucesso(try await enviar(PedidosAuth.definirSenha(senha, token: token)))
    }

    @discardableResult
    public func entrarComApple(idToken: String, nonce: String) async throws -> Sessao {
        let r = try await enviar(PedidosAuth.apple(idToken: idToken, nonce: nonce))
        let s = try PedidosAuth.sessao(de: r, agora: relogio())
        definir(s)
        return s
    }

    /// Token de acesso pronto para usar; renova se estiver perto de vencer.
    public func tokenValido() async throws -> String {
        guard let atual = sessao else { throw ErroAuth.sessaoExpirada }
        if !atual.vencida(em: relogio()) { return atual.acesso }
        do {
            let r = try await enviar(PedidosAuth.renovar(renovacao: atual.renovacao))
            let nova = try PedidosAuth.sessao(de: r, agora: relogio())
            definir(nova)
            return nova.acesso
        } catch ErroAuth.sessaoExpirada {
            definir(nil)
            throw ErroAuth.sessaoExpirada
        }
    }

    /// Apaga a conta no servidor. Só tira a sessão daqui se o servidor confirmar; se falhar, nada muda.
    public func excluirConta() async throws {
        let token = try await tokenValido()
        let r = try await enviar(PedidosAuth.excluirConta(token: token))
        try exigirSucesso(r)
        definir(nil)
    }

    /// Sai da conta neste aparelho. Mesmo sem internet a sessão local é apagada.
    public func sair() async {
        if let token = sessao?.acesso {
            _ = try? await transporte.enviar(PedidosAuth.sair(token: token))
        }
        definir(nil)
    }
}
