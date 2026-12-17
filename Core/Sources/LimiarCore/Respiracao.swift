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

    /// Volume do som (0 a 0,6) ao longo do ciclo.
    public static func volume(em t: TimeInterval) -> Double {
        curva(t, [(0, 0), (3.2, 0.6), (4.1, 0), (5.4, 0.4), (9.8, 0), (10, 0)])
    }

    /// Frequência de corte do filtro, em Hz: o som "abre" ao puxar e "fecha" ao soltar.
    public static func corte(em t: TimeInterval) -> Double {
        curva(t, [(0, 400), (3.6, 1_600), (5.4, 900), (9.8, 300), (10, 400)])
    }

    private static func curva(_ t: TimeInterval, _ pontos: [(Double, Double)]) -> Double {
        let p = max(0, t).truncatingRemainder(dividingBy: ciclo)
        for i in 1..<pontos.count where p <= pontos[i].0 {
            let (x0, y0) = pontos[i - 1], (x1, y1) = pontos[i]
            return y0 + (y1 - y0) * (p - x0) / (x1 - x0)
        }
        return pontos[pontos.count - 1].1
    }
}
