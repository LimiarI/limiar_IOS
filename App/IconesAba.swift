import SwiftUI

// Ícones do menu inferior: desenhos do Tabler Icons (licença MIT, ver docs/licencas.md),
// convertidos em caminhos simples (M, L, C, Z) na grade 24 x 24.
// Gerado por design/gerar_icones_aba.py; não editar à mão.

struct FormaSVG: Shape {
    let d: String

    func path(in r: CGRect) -> Path {
        let e = min(r.width, r.height) / 24
        func p(_ x: Double, _ y: Double) -> CGPoint { CGPoint(x: r.minX + CGFloat(x) * e, y: r.minY + CGFloat(y) * e) }
        var caminho = Path()
        var n: [Double] = []
        var cmd: Character = "M"
        func fechar() {
            switch cmd {
            case "M" where n.count >= 2: caminho.move(to: p(n[0], n[1]))
            case "L" where n.count >= 2: caminho.addLine(to: p(n[0], n[1]))
            case "C" where n.count >= 6: caminho.addCurve(to: p(n[4], n[5]), control1: p(n[0], n[1]), control2: p(n[2], n[3]))
            case "Z": caminho.closeSubpath()
            default: break
            }
            n = []
        }
        for t in d.split(separator: " ") {
            if let c = t.first, c.isLetter {
                fechar()
                cmd = c
            } else if let v = Double(t) {
                n.append(v)
            }
        }
        fechar()
        return caminho
    }
}

extension Aba {
    /// Miolo que aparece quando a aba está ativa.
    var preenchimento: String {
        switch self {
        case .inicio: return "M 5 12 L 3 12 L 12 3 L 21 12 L 19 12 L 19 19 C 19 20.105 18.105 21 17 21 L 7 21 C 5.895 21 5 20.105 5 19 Z"
        case .planos: return "M 12 3 C 7.029 3 3 7.029 3 12 C 3 16.971 7.029 21 12 21 C 16.971 21 21 16.971 21 12 C 21 7.029 16.971 3 12 3 Z"
        case .diario: return "M 6 4 L 17 4 C 18.105 4 19 4.895 19 6 L 19 18 C 19 19.105 18.105 20 17 20 L 6 20 C 5.448 20 5 19.552 5 19 L 5 5 C 5 4.448 5.448 4 6 4 Z"
        case .boas: return "M 12 10 C 12 6.686 9.314 4 6 4 L 3 4 L 3 6 C 3 9.314 5.686 12 9 12 L 12 12 Z M 12 14 C 12 10.686 14.686 8 18 8 L 21 8 L 21 9 C 21 12.314 18.314 15 15 15 L 12 15 Z"
        case .ajustes: return "M 12 6 C 12 7.105 12.895 8 14 8 C 15.105 8 16 7.105 16 6 C 16 4.895 15.105 4 14 4 C 12.895 4 12 4.895 12 6 M 6 12 C 6 13.105 6.895 14 8 14 C 9.105 14 10 13.105 10 12 C 10 10.895 9.105 10 8 10 C 6.895 10 6 10.895 6 12 M 15 18 C 15 19.105 15.895 20 17 20 C 18.105 20 19 19.105 19 18 C 19 16.895 18.105 16 17 16 C 15.895 16 15 16.895 15 18"
        }
    }

    var tracos: [String] {
        switch self {
        case .inicio: return ["M 5 12 L 3 12 L 12 3 L 21 12 L 19 12", "M 5 12 L 5 19 C 5 20.105 5.895 21 7 21 L 17 21 C 18.105 21 19 20.105 19 19 L 19 12", "M 9 21 L 9 15 C 9 13.895 9.895 13 11 13 L 13 13 C 14.105 13 15 13.895 15 15 L 15 21"]
        case .planos: return ["M 11 12 C 11 12.552 11.448 13 12 13 C 12.552 13 13 12.552 13 12 C 13 11.448 12.552 11 12 11 C 11.448 11 11 11.448 11 12", "M 12 7 C 9.239 7 7 9.239 7 12 C 7 14.761 9.239 17 12 17 C 14.761 17 17 14.761 17 12", "M 13 3.055 C 9.2 2.629 5.546 4.65 3.887 8.095 C 2.229 11.54 2.928 15.657 5.631 18.361 C 8.334 21.066 12.451 21.767 15.897 20.11 C 19.342 18.453 21.365 14.8 20.941 11", "M 15 6 L 15 9 L 18 9 L 21 6 L 18 6 L 18 3 L 15 6", "M 15 9 L 12 12"]
        case .diario: return ["M 6 4 L 17 4 C 18.105 4 19 4.895 19 6 L 19 18 C 19 19.105 18.105 20 17 20 L 6 20 C 5.448 20 5 19.552 5 19 L 5 5 C 5 4.448 5.448 4 6 4 M 9 4 L 9 22", "M 13 8 L 15 8", "M 13 12 L 15 12"]
        case .boas: return ["M 12 10 C 12 6.686 9.314 4 6 4 L 3 4 L 3 6 C 3 9.314 5.686 12 9 12 L 12 12", "M 12 14 C 12 10.686 14.686 8 18 8 L 21 8 L 21 9 C 21 12.314 18.314 15 15 15 L 12 15", "M 12 20 L 12 10"]
        case .ajustes: return ["M 12 6 C 12 7.105 12.895 8 14 8 C 15.105 8 16 7.105 16 6 C 16 4.895 15.105 4 14 4 C 12.895 4 12 4.895 12 6", "M 4 6 L 12 6", "M 16 6 L 20 6", "M 6 12 C 6 13.105 6.895 14 8 14 C 9.105 14 10 13.105 10 12 C 10 10.895 9.105 10 8 10 C 6.895 10 6 10.895 6 12", "M 4 12 L 6 12", "M 10 12 L 20 12", "M 15 18 C 15 19.105 15.895 20 17 20 C 18.105 20 19 19.105 19 18 C 19 16.895 18.105 16 17 16 C 15.895 16 15 16.895 15 18", "M 4 18 L 15 18", "M 19 18 L 20 18"]
        }
    }
}
