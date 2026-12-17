import Foundation

/// Dia como texto "aaaa-mm-dd", para não mudar se o fuso mudar depois.
public enum Dia {
    public static func chave(_ data: Date, calendario: Calendar = .current) -> String {
        let c = calendario.dateComponents([.year, .month, .day], from: data)
        return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }
}

/// Dias seguidos com pelo menos uma participação. Um dia de folga cobre a falta sozinho.
public struct Ofensiva: Equatable {
    public static let folgasMaximas = 2
    public static let premios = [3, 7, 14, 30, 60, 90, 180, 365]

    public private(set) var dias = 0
    public private(set) var folgas = Ofensiva.folgasMaximas
    public private(set) var diasDeFolga: Set<String> = []

    public var proximoPremio: Int? { Ofensiva.premios.first { $0 > dias } }

    public init(ativos: Set<String>, hoje: Date, calendario: Calendar = .current) {
        let chaveHoje = Dia.chave(hoje, calendario: calendario)
        guard let primeira = ativos.min(), primeira <= chaveHoje else { return }
        let partes = primeira.split(separator: "-").compactMap { Int($0) }
        // Meio-dia evita surpresas de horário de verão.
        guard partes.count == 3, var data = calendario.date(from: DateComponents(
            year: partes[0], month: partes[1], day: partes[2], hour: 12)) else { return }

        var chave = primeira
        while chave <= chaveHoje {
            if ativos.contains(chave) {
                dias += 1
                if dias % 7 == 0 { folgas = min(Ofensiva.folgasMaximas, folgas + 1) }
            } else if chave < chaveHoje && dias > 0 {
                if folgas > 0 {
                    folgas -= 1
                    diasDeFolga.insert(chave)
                } else {
                    dias = 0
                    folgas = Ofensiva.folgasMaximas
                }
            }
            guard let proxima = calendario.date(byAdding: .day, value: 1, to: data) else { break }
            data = proxima
            chave = Dia.chave(data, calendario: calendario)
        }
    }
}
