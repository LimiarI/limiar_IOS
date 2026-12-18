import SwiftUI
import UIKit

/// Os três temas, claro e escuro. Mesmos valores do protótipo (design/gerar.py).
enum Tema: String, CaseIterable {
    case mare, portal, aurora

    /// Escolhido em Aparência. A Loja mantém em dia.
    static var atual = Tema.mare

    var nome: String {
        switch self {
        case .mare: "Maré"
        case .portal: "Portal"
        case .aurora: "Aurora"
        }
    }

    var descricao: String {
        switch self {
        case .mare: "O oficial do Limiar"
        case .portal: "Anil e âmbar"
        case .aurora: "Petróleo e pêssego"
        }
    }

    var amostra: [Color] {
        let valores: [UInt32] = switch self {
        case .mare: [0x0E6B62, 0xF2A516, 0xFF6F4E]
        case .portal: [0x35398F, 0xFFB547, 0xFF6B57]
        case .aurora: [0x14506B, 0xFF9361, 0xC93A27]
        }
        return valores.map { Color(uiColor: UIColor(hex: $0)) }
    }

    // Ordem: fundo, cartão, texto, apagado, linha, destaque, sobre destaque, suave, quente, âmbar, SOS, sobre SOS.
    var claro: [UInt32] {
        switch self {
        case .mare: [0xF1F7F5, 0xFFFFFF, 0x11241F, 0x52665F, 0xDAE7E3, 0x0E6B62, 0xFFFFFF, 0xDCEEE8, 0xFFF0D2, 0xF2A516, 0xF4805F, 0x2B0D05]
        case .portal: [0xF5F4FB, 0xFFFFFF, 0x17183A, 0x5A5C7A, 0xE2E0F0, 0x35398F, 0xFFFFFF, 0xE6E5F7, 0xFFEFD4, 0xE99A1F, 0xFF6B57, 0x2E0B06]
        case .aurora: [0xFFF6EE, 0xFFFFFF, 0x0F2733, 0x5C6A70, 0xF0E2D6, 0x14506B, 0xFFFFFF, 0xDFEDF2, 0xFFE6D6, 0xE8702F, 0xC93A27, 0xFFFFFF]
        }
    }

    var escuro: [UInt32] {
        switch self {
        case .mare: [0x0B1614, 0x15221F, 0xEEF5F2, 0x9DB2AB, 0x263833, 0x4FD1B5, 0x05201A, 0x15332C, 0x352B17, 0xFFC453, 0xFF7D60, 0x2B0D05]
        case .portal: [0x111329, 0x1B1E3B, 0xF0F0FA, 0xA6A8C9, 0x2E3158, 0xA9ADFF, 0x12143A, 0x272B55, 0x3A2F1F, 0xFFB547, 0xFF7B69, 0x2E0B06]
        case .aurora: [0x0A1B23, 0x132933, 0xF3F1EC, 0x9FB4BC, 0x243D48, 0x7CC7E4, 0x062230, 0x153746, 0x3A2A22, 0xFF9361, 0xE5533D, 0x210603]
        }
    }
}

extension Tema {
    // Tons por significado. Ordem: verde (fundo, tinta), areia (fundo, tinta), recomeço (fundo, tinta), âmbar-tinta.
    // Mesmos valores do protótipo (--v-t, --v-ink, --s-t, --s-ink, --rec-t, --rec-ink, --amb-ink).
    var tonsClaro: [UInt32] {
        switch self {
        case .mare: [0xD3EED8, 0x1F6B3A, 0xEFE7D6, 0x6B5A3A, 0xFBE3DA, 0xA9381D, 0x8A5200]
        case .portal: [0xD3EED8, 0x1F6B3A, 0xEFE7D6, 0x6B5A3A, 0xFFE4DE, 0xB03A2A, 0x8A5200]
        case .aurora: [0xD3EED8, 0x1F6B3A, 0xEFE7D6, 0x6B5A3A, 0xFFE0D4, 0xA8301F, 0x8A4A12]
        }
    }

    var tonsEscuro: [UInt32] {
        switch self {
        case .mare: [0x1E3A2A, 0x7BD99A, 0x3A3426, 0xD8C9A3, 0x3A2420, 0xFF9A80, 0xFFC453]
        case .portal: [0x1E3A2A, 0x7BD99A, 0x3A3426, 0xD8C9A3, 0x3B2530, 0xFF9A8C, 0xFFB547]
        case .aurora: [0x1E3A2A, 0x7BD99A, 0x3A3426, 0xD8C9A3, 0x3A2520, 0xFF9A80, 0xFF9361]
        }
    }
}

extension UIColor {
    convenience init(hex v: UInt32) {
        self.init(red: CGFloat((v >> 16) & 0xFF) / 255,
                  green: CGFloat((v >> 8) & 0xFF) / 255,
                  blue: CGFloat(v & 0xFF) / 255,
                  alpha: 1)
    }
}

extension Color {
    private static func cor(_ i: Int) -> Color {
        let claro = Tema.atual.claro[i], escuro = Tema.atual.escuro[i]
        return Color(uiColor: UIColor { modo in
            UIColor(hex: modo.userInterfaceStyle == .dark ? escuro : claro)
        })
    }

    /// Chama dos dias seguidos: laranja mais fechado no claro (contraste 3:1), âmbar do tema no escuro.
    static var chama: Color {
        let escuro = Tema.atual.escuro[9]
        return Color(uiColor: UIColor { modo in
            UIColor(hex: modo.userInterfaceStyle == .dark ? escuro : 0xD9600B)
        })
    }

    private static func tom(_ i: Int) -> Color {
        let claro = Tema.atual.tonsClaro[i], escuro = Tema.atual.tonsEscuro[i]
        return Color(uiColor: UIColor { modo in
            UIColor(hex: modo.userInterfaceStyle == .dark ? escuro : claro)
        })
    }

    static var verdeFundo: Color { tom(0) }
    static var verdeTinta: Color { tom(1) }
    static var areiaFundo: Color { tom(2) }
    static var areiaTinta: Color { tom(3) }
    static var recomecoFundo: Color { tom(4) }
    static var recomecoTinta: Color { tom(5) }
    static var ambarTinta: Color { tom(6) }

    static var fundo: Color { cor(0) }
    static var cartao: Color { cor(1) }
    static var texto: Color { cor(2) }
    static var apagado: Color { cor(3) }
    static var linha: Color { cor(4) }
    static var destaque: Color { cor(5) }
    static var sobreDestaque: Color { cor(6) }
    static var suave: Color { cor(7) }
    static var quente: Color { cor(8) }
    static var ambar: Color { cor(9) }
    static var sos: Color { cor(10) }
    static var sobreSos: Color { cor(11) }
    /// Botão SOS do Início e do widget: terracota fechada com texto branco (contraste 5,0), igual em todos os temas.
    static var sosBotao: Color { Color(red: 0xC2 / 255, green: 0x45 / 255, blue: 0x2A / 255) }
}
