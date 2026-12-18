import SwiftUI
import UIKit

extension Font {
    /// Números grandes (contador, dias seguidos, bons hábitos): mesma Sora do nome do app.
    static func sora(_ tamanho: CGFloat) -> Font { marca(tamanho) }

    /// Sora (licença OFL, em Fontes/), usada no nome "Limiar". Sem ela, cai na fonte do sistema.
    static func marca(_ tamanho: CGFloat) -> Font {
        let eixoPeso = 0x7767_6874 // "wght"
        let descritor = UIFontDescriptor(fontAttributes: [
            .family: "Sora",
            UIFontDescriptor.AttributeName(rawValue: kCTFontVariationAttribute as String): [eixoPeso: 700],
        ])
        return Font(UIFont(descriptor: descritor, size: tamanho))
    }
}
