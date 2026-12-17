import SwiftUI

/// Carinhas de traço fino, do 0 (bem) ao 4 (difícil). Mesmo desenho do protótipo (24 x 24).
struct Rosto: Shape {
    let nivel: Int

    func path(in r: CGRect) -> Path {
        let e = r.width / 24
        func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: r.minX + x * e, y: r.minY + y * e) }
        var c = Path()
        c.addEllipse(in: CGRect(x: r.minX + 3 * e, y: r.minY + 3 * e, width: 18 * e, height: 18 * e))
        if nivel == 4 {
            c.move(to: p(7.5, 8.5)); c.addLine(to: p(10.5, 10))
            c.move(to: p(16.5, 8.5)); c.addLine(to: p(13.5, 10))
        } else {
            for x in [9.0, 15.0] {
                c.move(to: p(x, 9)); c.addLine(to: p(x, 9.8))
            }
        }
        switch nivel {
        case 0: c.move(to: p(7.5, 14)); c.addCurve(to: p(16.5, 14), control1: p(10, 18), control2: p(14, 18)); c.closeSubpath()
        case 1: c.move(to: p(8.5, 14.5)); c.addCurve(to: p(15.5, 14.5), control1: p(10.5, 16.5), control2: p(13.5, 16.5))
        case 2: c.move(to: p(8.5, 15)); c.addLine(to: p(15.5, 15))
        case 3: c.move(to: p(8.5, 16)); c.addCurve(to: p(15.5, 16), control1: p(10.5, 14), control2: p(13.5, 14))
        default: c.move(to: p(8, 17)); c.addCurve(to: p(16, 17), control1: p(10, 14), control2: p(14, 14))
        }
        return c
    }
}
