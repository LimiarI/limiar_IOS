import SwiftUI
import WidgetKit

struct Instante: TimelineEntry {
    let date: Date
    let resumo: Resumo
}

struct Provedor: TimelineProvider {
    func placeholder(in context: Context) -> Instante {
        Instante(date: Date(), resumo: Resumo(inicio: Date(), tema: "mare", luz: "claro"))
    }

    func getSnapshot(in context: Context, completion: @escaping (Instante) -> Void) {
        completion(Instante(date: Date(), resumo: Resumo.ler()))
    }

    /// Uma entrada agora e uma a cada virada de dia; as horas correm sozinhas.
    func getTimeline(in context: Context, completion: @escaping (Timeline<Instante>) -> Void) {
        let resumo = Resumo.ler()
        let agora = Date()
        var datas = [agora]
        if let inicio = resumo.inicio {
            let completos = max(0, Int(agora.timeIntervalSince(inicio) / 86_400))
            datas += (1...10).map { inicio.addingTimeInterval(Double(completos + $0) * 86_400) }
        }
        completion(Timeline(entries: datas.map { Instante(date: $0, resumo: resumo) }, policy: .atEnd))
    }
}

/// Cores do tema escolhido no app.
struct Paleta {
    let cores: [UInt32]

    init(_ resumo: Resumo, sistema: ColorScheme) {
        let tema = Tema(rawValue: resumo.tema) ?? .mare
        let escuro = resumo.luz == "escuro" || (resumo.luz == "auto" && sistema == .dark)
        cores = escuro ? tema.escuro : tema.claro
    }

    private func cor(_ i: Int) -> Color { Color(uiColor: UIColor(hex: cores[i])) }

    var fundo: Color { cor(0) }
    var texto: Color { cor(2) }
    var apagado: Color { cor(3) }
    var destaque: Color { cor(5) }
    var sos: Color { cor(10) }
    var sobreSos: Color { cor(11) }
}

struct Contador: View {
    let instante: Instante
    let paleta: Paleta

    var body: some View {
        VStack(spacing: 2) {
            Text("Livre há").font(.caption.weight(.semibold)).foregroundStyle(paleta.apagado)
            if let inicio = instante.resumo.inicio {
                let dias = max(0, Int(instante.date.timeIntervalSince(inicio) / 86_400))
                Text("\(dias)")
                    .font(.system(size: 44, weight: .heavy))
                    .foregroundStyle(paleta.destaque)
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)
                Text(dias == 1 ? "dia" : "dias").font(.caption).foregroundStyle(paleta.apagado)
                Text(inicio.addingTimeInterval(Double(dias) * 86_400), style: .timer)
                    .font(.headline.monospacedDigit())
                    .foregroundStyle(paleta.texto)
                    .multilineTextAlignment(.center)
            } else {
                Text("Toque para começar")
                    .font(.headline)
                    .foregroundStyle(paleta.texto)
                    .multilineTextAlignment(.center)
            }
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }
}

struct LimiarWidgetView: View {
    @Environment(\.widgetFamily) private var tamanho
    @Environment(\.colorScheme) private var sistema
    let instante: Instante

    var body: some View {
        let paleta = Paleta(instante.resumo, sistema: sistema)
        Group {
            if tamanho == .systemMedium && instante.resumo.inicio != nil {
                HStack(spacing: 14) {
                    Contador(instante: instante, paleta: paleta)
                    VStack(spacing: 10) {
                        Link(destination: URL(string: "limiar://sos")!) {
                            VStack(spacing: 2) {
                                Text("SOS").font(.title3.weight(.heavy))
                                Text("estou com vontade").font(.caption2.weight(.semibold))
                            }
                            .foregroundStyle(paleta.sobreSos)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .background(paleta.sos, in: RoundedRectangle(cornerRadius: 18))
                        }
                        Link(destination: URL(string: "limiar://recaida")!) {
                            Text("Recaí")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(paleta.apagado)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 6)
                                .overlay(Capsule().stroke(paleta.apagado.opacity(0.45), lineWidth: 1))
                        }
                    }
                }
            } else {
                Contador(instante: instante, paleta: paleta)
                    .widgetURL(URL(string: "limiar://inicio"))
            }
        }
        .containerBackground(paleta.fundo, for: .widget)
    }
}

@main
struct LimiarWidgets: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "contador", provider: Provedor()) { instante in
            LimiarWidgetView(instante: instante)
        }
        .configurationDisplayName("Livre há")
        .description("Seu tempo livre, com as cores do tema do app.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
