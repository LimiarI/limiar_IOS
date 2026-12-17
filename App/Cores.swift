import SwiftUI
import UIKit

// Tema Maré (oficial), claro e escuro. Mesmos valores do protótipo (design/gerar.py).
extension Color {
    private static func mare(_ claro: UInt32, _ escuro: UInt32) -> Color {
        Color(uiColor: UIColor { modo in
            let v = modo.userInterfaceStyle == .dark ? escuro : claro
            return UIColor(red: CGFloat((v >> 16) & 0xFF) / 255,
                           green: CGFloat((v >> 8) & 0xFF) / 255,
                           blue: CGFloat(v & 0xFF) / 255,
                           alpha: 1)
        })
    }

    static let fundo = mare(0xF1F7F5, 0x0B1614)
    static let cartao = mare(0xFFFFFF, 0x15221F)
    static let texto = mare(0x11241F, 0xEEF5F2)
    static let apagado = mare(0x52665F, 0x9DB2AB)
    static let linha = mare(0xDAE7E3, 0x263833)
    static let destaque = mare(0x0E6B62, 0x4FD1B5)
    static let sobreDestaque = mare(0xFFFFFF, 0x05201A)
    static let suave = mare(0xDCEEE8, 0x15332C)
    static let ambar = mare(0xF2A516, 0xFFC453)
    static let quente = mare(0xFFF0D2, 0x352B17)
    static let sos = mare(0xFF6F4E, 0xFF7D60)
    static let sobreSos = mare(0x2B0D05, 0x2B0D05)
}
