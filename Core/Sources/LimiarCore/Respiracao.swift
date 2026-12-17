import Foundation

/// Ritmo único da respiração: 4 s puxando e 6 s soltando. Tela e som usam os mesmos números.
public enum Respiracao {
    public static let ciclo: TimeInterval = 10
    public static let puxar: TimeInterval = 4
    public static let ciclos = 6

    public static func puxando(em t: TimeInterval) -> Bool {
        max(0, t).truncatingRemainder(dividingBy: ciclo) < puxar
    }

    public static func numero(em t: TimeInterval) -> Int {
        min(ciclos, Int(max(0, t) / ciclo) + 1)
    }
}
