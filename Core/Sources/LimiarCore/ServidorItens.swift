import Foundation

public enum ErroSync: Error, Equatable {
    case semConexao
    case aceitePendente
    case sessaoExpirada
    case servidor(String)
}

/// Pedidos e respostas da tabela `itens` no servidor (ver supabase/migrations/0001_itens.sql).
public enum ServidorItens {
    public static let limite = 500
    public static let tamanhoLote = 200

    /// Envio: o servidor só grava o que for mais novo que a versão dele.
    public static func pedidoEnviar(_ itens: [ItemSync]) -> PedidoHTTP {
        let lista: [[String: Any]] = itens.map { item in
            var valor: Any = NSNull()
            if let bytes = item.valor,
               let lido = try? JSONSerialization.jsonObject(with: bytes, options: .fragmentsAllowed) {
                valor = lido
            }
            return [
                "chave": item.chave,
                "valor": valor,
                "apagado": item.apagado,
                "atualizado_ms": Int64((item.atualizado.timeIntervalSince1970 * 1000).rounded()),
                "dispositivo": item.dispositivo,
            ]
        }
        let corpo = (try? JSONSerialization.data(withJSONObject: ["p_itens": lista], options: [.sortedKeys])) ?? Data()
        return PedidoHTTP(metodo: "POST", caminho: "/rest/v1/rpc/enviar_itens", corpo: corpo, token: nil)
    }

    /// Leitura: só as linhas do dono (regra de acesso do servidor), em ordem de chegada.
    public static func pedidoReceber(desde: Date?) -> PedidoHTTP {
        var caminho = "/rest/v1/itens?select=chave,valor,apagado,atualizado_ms,dispositivo,recebido_em"
        if let desde { caminho += "&recebido_em=gte." + texto(desde) }
        caminho += "&order=recebido_em.asc,chave.asc&limit=\(limite)"
        return PedidoHTTP(metodo: "GET", caminho: caminho)
    }

    /// O cadeado fica com a chave literal "cofre": dá para pedir sem ter a chave de cifra.
    public static func pedidoCadeado() -> PedidoHTTP {
        PedidoHTTP(metodo: "GET", caminho: "/rest/v1/itens?chave=eq.cofre&select=chave,valor,apagado,atualizado_ms,dispositivo,recebido_em")
    }

    /// Funções do servidor sem argumento (migração 0004).
    public static func pedidoFuncao(_ nome: String) -> PedidoHTTP {
        PedidoHTTP(metodo: "POST", caminho: "/rest/v1/rpc/\(nome)", corpo: Data("{}".utf8), token: nil)
    }

    static func texto(_ data: Date) -> String {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        f.timeZone = TimeZone(identifier: "UTC")
        return f.string(from: data)
    }

    static func data(de texto: String) -> Date? {
        // O banco manda microssegundos; guardamos até milissegundos (o cursor fica no máximo 1 ms para trás).
        let aparado = texto.replacingOccurrences(of: #"(\.\d{3})\d+"#, with: "$1", options: .regularExpression)
        let comFracao = ISO8601DateFormatter()
        comFracao.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        if let d = comFracao.date(from: aparado) { return d }
        let simples = ISO8601DateFormatter()
        simples.formatOptions = [.withInternetDateTime]
        return simples.date(from: aparado)
    }

    public static func lerRecebidos(_ r: RespostaHTTP) throws -> (itens: [ItemSync], ultimo: Date?) {
        guard (200..<300).contains(r.status) else { throw erro(de: r) }
        guard let lista = try? JSONSerialization.jsonObject(with: r.corpo) as? [[String: Any]] else {
            throw ErroSync.servidor("resposta inesperada")
        }
        var itens: [ItemSync] = []
        var ultimo: Date?
        for linha in lista {
            guard let chave = linha["chave"] as? String,
                  let ms = (linha["atualizado_ms"] as? NSNumber)?.int64Value,
                  let dispositivo = linha["dispositivo"] as? String else { continue }
            let apagado = (linha["apagado"] as? Bool) ?? false
            var valor: Data?
            if !apagado, let bruto = linha["valor"], !(bruto is NSNull) {
                valor = try? JSONSerialization.data(withJSONObject: bruto, options: [.fragmentsAllowed, .sortedKeys])
            }
            if !apagado && valor == nil { continue }
            itens.append(ItemSync(chave: chave, valor: valor,
                                  atualizado: Date(timeIntervalSince1970: Double(ms) / 1000),
                                  dispositivo: dispositivo))
            if let t = linha["recebido_em"] as? String, let d = data(de: t) { ultimo = max(ultimo ?? d, d) }
        }
        return (itens, ultimo)
    }

    public static func erro(de r: RespostaHTTP) -> ErroSync {
        let obj = (try? JSONSerialization.jsonObject(with: r.corpo)) as? [String: Any] ?? [:]
        let msg = (obj["message"] as? String) ?? (obj["msg"] as? String) ?? ""
        if (obj["code"] as? String) == "42501" || msg.contains("aceite pendente") { return .aceitePendente }
        if r.status == 401 || (obj["code"] as? String) == "PGRST301" { return .sessaoExpirada }
        if (obj["code"] as? String) == "PGRST202" { return .servidor("falta rodar a migração 0004 no servidor") }
        return .servidor(msg.isEmpty ? "HTTP \(r.status)" : msg)
    }
}

/// Fala com o servidor em lotes. Quem decide o que fazer com o resultado é o app.
public final class ClienteItens {
    private let transporte: TransporteHTTP

    public init(transporte: TransporteHTTP) {
        self.transporte = transporte
    }

    private func enviar(_ pedido: PedidoHTTP, token: String) async throws -> RespostaHTTP {
        var p = pedido
        p.token = token
        do {
            return try await transporte.enviar(p)
        } catch {
            throw ErroSync.semConexao
        }
    }

    /// Baixa tudo o que chegou desde o cursor, página por página.
    public func buscar(desde: Date?, token: String) async throws -> (itens: [ItemSync], ultimo: Date?) {
        var todos: [ItemSync] = []
        var cursor = desde
        var ultimo: Date?
        for _ in 0..<40 {
            let r = try await enviar(ServidorItens.pedidoReceber(desde: cursor), token: token)
            let pagina = try ServidorItens.lerRecebidos(r)
            todos += pagina.itens
            if let u = pagina.ultimo { ultimo = max(ultimo ?? u, u) }
            guard pagina.itens.count >= ServidorItens.limite, let u = pagina.ultimo, u != cursor else { break }
            cursor = u
        }
        return (todos, ultimo)
    }

    public func buscarCadeado(token: String) async throws -> Cofre.Envelope? {
        let r = try await enviar(ServidorItens.pedidoCadeado(), token: token)
        return CifraSync.cadeado(em: try ServidorItens.lerRecebidos(r).itens)
    }

    /// Apaga do servidor o que ainda estiver legível (depois de enviar tudo cifrado).
    public func limparLegiveis(token: String) async throws {
        let r = try await enviar(ServidorItens.pedidoFuncao("limpar_itens_legiveis"), token: token)
        guard (200..<300).contains(r.status) else { throw ServidorItens.erro(de: r) }
    }

    /// "Começar de novo": apaga todos os itens da conta no servidor.
    public func recomecar(token: String) async throws {
        let r = try await enviar(ServidorItens.pedidoFuncao("recomecar_conta"), token: token)
        guard (200..<300).contains(r.status) else { throw ServidorItens.erro(de: r) }
    }

    public func enviar(_ itens: [ItemSync], token: String) async throws {
        let r = try await enviar(ServidorItens.pedidoEnviar(itens), token: token)
        guard (200..<300).contains(r.status) else { throw ServidorItens.erro(de: r) }
    }
}
