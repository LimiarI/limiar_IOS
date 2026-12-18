import AppIntents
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
    let escuro: Bool

    init(_ resumo: Resumo, sistema: ColorScheme) {
        let tema = Tema(rawValue: resumo.tema) ?? .mare
        escuro = resumo.luz == "escuro" || (resumo.luz == "auto" && sistema == .dark)
        cores = escuro ? tema.escuro : tema.claro
    }

    /// Widget sempre escuro e firme: no tema claro, o fundo é o destaque aprofundado e o texto é claro.
    var tituloW: Color { escuro ? texto.opacity(0.85) : Color.white.opacity(0.8) }
    var numeroW: Color { escuro ? texto : .white }
    var tempoW: Color { escuro ? destaque : clarear(0.72) }
    var apagadoW: Color { escuro ? apagado : Color.white.opacity(0.75) }

    private func clarear(_ f: CGFloat) -> Color {
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        UIColor(hex: cores[5]).getRed(&r, green: &g, blue: &b, alpha: &a)
        return Color(red: r + (1 - r) * f, green: g + (1 - g) * f, blue: b + (1 - b) * f)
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
        VStack(alignment: .leading, spacing: 2) {
            Text(Rotulos.semRecaidaTitulo)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(paleta.tituloW)
            if let inicio = instante.resumo.inicio {
                let dias = max(0, Int(instante.date.timeIntervalSince(inicio) / 86_400))
                HStack(alignment: .firstTextBaseline, spacing: 5) {
                    Text("\(dias)")
                        .font(.system(size: 42, weight: .heavy, design: .rounded))
                        .foregroundStyle(paleta.numeroW)
                    Text(dias == 1 ? "dia" : "dias")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(paleta.numeroW)
                }
                .minimumScaleFactor(0.6)
                .lineLimit(1)
                Text(inicio.addingTimeInterval(Double(dias) * 86_400), style: .timer)
                    .font(.system(size: 17, weight: .semibold, design: .rounded).monospacedDigit())
                    .foregroundStyle(paleta.tempoW)
                    .minimumScaleFactor(0.7)
                    .lineLimit(1)
            } else {
                Text("Toque para começar")
                    .font(.headline)
                    .foregroundStyle(paleta.numeroW)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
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
                        .frame(maxHeight: .infinity, alignment: .center)
                    VStack(spacing: 10) {
                        Link(destination: URL(string: "limiar://sos")!) {
                            VStack(spacing: 2) {
                                Label("SOS", systemImage: "lifepreserver").font(.title3.weight(.heavy))
                                Text("Enfrentando um impulso").font(.caption2.weight(.semibold)).minimumScaleFactor(0.7).lineLimit(1)
                            }
                            .foregroundStyle(Color.white)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                            .background(Color.sosBotao, in: RoundedRectangle(cornerRadius: 18))
                        }
                        Link(destination: URL(string: "limiar://recaida")!) {
                            Text("Recaí")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(paleta.apagadoW)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 6)
                                .overlay(Capsule().stroke(paleta.apagadoW.opacity(0.5), lineWidth: 1))
                        }
                    }
                }
            } else if tamanho == .systemSmall && instante.resumo.inicio != nil {
                VStack(spacing: 0) {
                    Contador(instante: instante, paleta: paleta)
                    Spacer(minLength: 6)
                    Button(intent: AbrirSOSIntent()) {
                        Label("SOS", systemImage: "lifepreserver")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(Color.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 30)
                            .background(Color.sosBotao, in: Capsule())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("SOS: Enfrentando um impulso")
                }
                .widgetURL(URL(string: "limiar://inicio"))
            } else {
                Contador(instante: instante, paleta: paleta)
                    .widgetURL(URL(string: "limiar://inicio"))
            }
        }
        .containerBackground(for: .widget) {
            if paleta.escuro {
                ZStack { paleta.fundo; paleta.destaque.opacity(0.18) }
            } else {
                ZStack { paleta.destaque; Color.black.opacity(0.28) }
            }
        }
    }
}

@main
struct LimiarWidgets: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "contador", provider: Provedor()) { instante in
            LimiarWidgetView(instante: instante)
        }
        .configurationDisplayName(Rotulos.contador)
        .description("Seu tempo sem recaída, com as cores do tema do app.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
