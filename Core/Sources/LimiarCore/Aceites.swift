import Foundation

/// Aceite dos Termos de Uso e da Política de Privacidade.
/// O servidor só recebe dados de quem aceitou a versão vigente (ver supabase/migrations/0002_aceites.sql).
public struct DocumentoVigente: Equatable {
    public let nome: String
    public let versao: String
    public let hash: String

    public init(nome: String, versao: String, hash: String) {
        self.nome = nome
        self.versao = versao
        self.hash = hash
    }
}

public enum Aceites {
    /// Versão provisória "0", igual à criada na migração 0002. A versão real chega na onda de documentação.
    public static let vigentes = [
        DocumentoVigente(nome: "termos", versao: "0",
                         hash: "a016469f846a9e3a819088fd165e79ea65938607fb036ad88c37a12d094d9f50"),
        DocumentoVigente(nome: "privacidade", versao: "0",
                         hash: "1a49c6874e7b2fd0840da9302f8dd5aaae7a279db8123c3a810d3b8f380abc85"),
    ]

    public static func pedidoRegistrar(_ doc: DocumentoVigente, appVersao: String?, plataforma: String,
                                       dispositivo: String?, token: String) -> PedidoHTTP {
        var campos: [String: String] = [
            "p_documento": doc.nome,
            "p_versao": doc.versao,
            "p_texto_hash": doc.hash,
            "p_plataforma": plataforma,
        ]
        if let appVersao { campos["p_app_versao"] = appVersao }
        if let dispositivo { campos["p_dispositivo"] = dispositivo }
        let corpo = (try? JSONSerialization.data(withJSONObject: campos, options: [.sortedKeys])) ?? Data()
        return PedidoHTTP(metodo: "POST", caminho: "/rest/v1/rpc/registrar_aceite", corpo: corpo, token: token)
    }

    /// A função devolve a data do aceite como texto JSON ("2026-12-18T17:40:00.123+00:00").
    public static func data(de r: RespostaHTTP) -> Date? {
        guard (200..<300).contains(r.status),
              let texto = String(data: r.corpo, encoding: .utf8)?
                .trimmingCharacters(in: CharacterSet(charactersIn: "\" \n")) else { return nil }
        let comFracao = ISO8601DateFormatter()
        comFracao.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        let simples = ISO8601DateFormatter()
        simples.formatOptions = [.withInternetDateTime]
        return comFracao.date(from: texto) ?? simples.date(from: texto)
    }
}
