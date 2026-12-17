import SwiftUI
import UserNotifications

struct AjustesView: View {
    @EnvironmentObject private var loja: Loja
    @EnvironmentObject private var nav: Navegador

    var body: some View {
        VStack(spacing: 0) {
            Text("Ajustes")
                .font(.title.bold())
                .foregroundStyle(Color.texto)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 18)
                .padding(.top, 12)
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    grupo("Meu caminho") {
                        item("target", "O que quero mudar", "\(loja.dados.habitos.count)") { nav.fluxo = .meusHabitos }
                        item("heart", "Meus motivos", "\(loja.dados.motivos.count)") { nav.fluxo = .meusMotivos }
                        item("water.waves", "Meus momentos difíceis") { nav.fluxo = .meusMomentos }
                    }
                    grupo("Preferências") {
                        item("bell", "Lembretes e horários") { nav.fluxo = .lembretes }
                        item("paintpalette", "Aparência", Tema.atual.nome) { nav.fluxo = .aparencia }
                    }
                    grupo("Privacidade e dados") {
                        chave("faceid", "Face ID", faceID)
                        chave("eye.slash", "Nome discreto no Início", Binding(
                            get: { loja.dados.nomeDiscreto ?? false },
                            set: { loja.dados.nomeDiscreto = $0 }))
                        item("trash", "Apagar meus dados") { nav.fluxo = .apagar }
                    }
                    grupo("Apoio") {
                        item("bubble.left", "Falar com alguém") { nav.fluxo = .ajuda }
                    }
                }
                .padding(18)
            }
        }
    }

    private var faceID: Binding<Bool> {
        Binding(get: { loja.dados.faceID }, set: { novo in
            Tranca.confirmar(motivo: novo ? "Proteger o Limiar" : "Tirar a proteção do Limiar") { ok in
                if ok { loja.dados.faceID = novo }
            }
        })
    }

    private func grupo<C: View>(_ titulo: String, @ViewBuilder _ itens: () -> C) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(titulo).font(.caption.weight(.semibold)).foregroundStyle(Color.apagado).padding(.leading, 14)
            Cartao { itens() }
        }
    }

    private func item(_ icone: String, _ nome: String, _ valor: String = "", acao: @escaping () -> Void) -> some View {
        Button(action: acao) {
            HStack(spacing: 12) {
                Selo(icone: icone)
                Text(nome).font(.subheadline.weight(.semibold)).foregroundStyle(Color.texto)
                Spacer()
                Text(valor).font(.subheadline).foregroundStyle(Color.apagado)
                Image(systemName: "chevron.right").font(.caption).foregroundStyle(Color.apagado)
            }
            .frame(minHeight: 50)
        }
    }

    private func chave(_ icone: String, _ nome: String, _ valor: Binding<Bool>) -> some View {
        HStack(spacing: 12) {
            Selo(icone: icone)
            Toggle(nome, isOn: valor)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color.texto)
                .tint(Color.destaque)
        }
        .frame(minHeight: 50)
    }
}

/// Tela de escolha com botão Salvar (hábitos, motivos, momentos).
struct EscolhaView<Conteudo: View>: View {
    @EnvironmentObject private var nav: Navegador
    let titulo: String
    var origem = Aba.ajustes
    let salvar: () -> Void
    @ViewBuilder let conteudo: Conteudo

    var body: some View {
        VStack(spacing: 0) {
            Cabecalho(titulo: titulo) { voltar() }
            ScrollView {
                VStack(alignment: .leading, spacing: 12) { conteudo }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(18)
            }
            BotaoPrincipal(titulo: "Salvar") { voltar() }
                .padding(.horizontal, 18)
                .padding(.bottom, 8)
        }
        .voltarComGesto(voltar)
    }

    // As escolhas já ficam gravadas ao tocar; voltar também conclui.
    private func voltar() {
        salvar()
        nav.aba = origem
        nav.fluxo = nil
    }
}

struct MeusHabitosView: View {
    @EnvironmentObject private var loja: Loja

    var body: some View {
        EscolhaView(titulo: "O que quero mudar", salvar: { loja.dados.completarContagens(em: Date()) }) {
            Blocos(opcoes: Opcoes.habitos, marcados: loja.dados.habitos) {
                loja.dados.alternar($0, em: \.habitos)
            }
        }
    }
}

struct MeusMotivosView: View {
    @EnvironmentObject private var loja: Loja
    @EnvironmentObject private var nav: Navegador

    var body: some View {
        EscolhaView(titulo: "Meus motivos", origem: nav.aba, salvar: {}) {
            Blocos(opcoes: Opcoes.motivos, marcados: loja.dados.motivos) {
                loja.dados.alternar($0, em: \.motivos)
            }
        }
    }
}

struct MeusMomentosView: View {
    private enum Item { case horarios, sentimentos, ajuda }

    @EnvironmentObject private var loja: Loja
    @State private var aberto: Item?

    var body: some View {
        EscolhaView(titulo: "Momentos difíceis", salvar: {}) {
            Text("Três respostas que o app usa para ajudar na hora certa. Toque para mudar.").modifier(Apoio())
            dobra(.horarios, "Quando costuma vir", "Para avisar um pouco antes.",
                  Opcoes.horarios, loja.dados.horarios) { loja.dados.alternar($0, em: \.horarios) }
            dobra(.sentimentos, "O que você costuma sentir", "Para montar seu plano e adiantar o registro.",
                  Opcoes.gatilhos, loja.dados.gatilhos) { loja.dados.alternar($0, em: \.gatilhos) }
            dobra(.ajuda, "O que ajuda você", "Aparece primeiro no SOS.",
                  Opcoes.alivio.map(\.nome), loja.dados.alivio ?? []) { loja.dados.alternarAlivio($0) }
        }
    }

    private func dobra(_ item: Item, _ titulo: String, _ uso: String, _ opcoes: [String], _ marcados: [String],
                       tocar: @escaping (String) -> Void) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Button { aberto = aberto == item ? nil : item } label: {
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(titulo).font(.headline).foregroundStyle(Color.texto)
                        Text(uso).font(.caption).foregroundStyle(Color.apagado)
                        Text(marcados.isEmpty ? "Escolher" : opcoes.filter(marcados.contains).joined(separator: ", "))
                            .font(.subheadline.weight(.bold)).foregroundStyle(Color.destaque)
                    }
                    .multilineTextAlignment(.leading)
                    Spacer()
                    Image(systemName: aberto == item ? "chevron.up" : "chevron.down")
                        .font(.caption).foregroundStyle(Color.apagado)
                }
                .frame(minHeight: 64)
                .contentShape(Rectangle())
            }
            if aberto == item {
                Fichas(opcoes: opcoes, marcados: marcados, tocar: tocar)
            }
        }
        .modifier(Caixa())
    }
}

struct AparenciaView: View {
    @EnvironmentObject private var loja: Loja
    @EnvironmentObject private var nav: Navegador

    var body: some View {
        VStack(spacing: 0) {
            Cabecalho(titulo: "Aparência") { nav.fluxo = nil }
            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Tema").font(.headline).foregroundStyle(Color.texto)
                    ForEach(Tema.allCases, id: \.self) { tema in
                        Button { loja.dados.tema = tema.rawValue } label: { cartao(tema) }
                            .accessibilityAddTraits(tema == Tema.atual ? .isSelected : [])
                    }
                    Text("Luz").font(.headline).foregroundStyle(Color.texto).padding(.top, 8)
                    Fichas(opcoes: ["Claro", "Escuro", "Automático"], marcados: [luz]) { nome in
                        loja.dados.luz = nome == "Claro" ? "claro" : nome == "Escuro" ? "escuro" : "auto"
                    }
                }
                .padding(18)
            }
        }
    }

    private var luz: String {
        loja.dados.luz == "auto" ? "Automático" : loja.dados.luz == "escuro" ? "Escuro" : "Claro"
    }

    private func cartao(_ tema: Tema) -> some View {
        HStack(spacing: 16) {
            HStack(spacing: -8) {
                ForEach(Array(tema.amostra.enumerated()), id: \.offset) { _, cor in
                    Circle().fill(cor).frame(width: 30, height: 30)
                        .overlay(Circle().stroke(Color.cartao, lineWidth: 2))
                }
            }
            .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(tema.nome).font(.headline).foregroundStyle(Color.texto)
                Text(tema.descricao).font(.caption).foregroundStyle(Color.apagado)
            }
            Spacer()
        }
        .frame(minHeight: 50)
        .modifier(Caixa())
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.destaque, lineWidth: tema == Tema.atual ? 2 : 0))
    }
}

struct LembretesView: View {
    @EnvironmentObject private var loja: Loja
    @EnvironmentObject private var nav: Navegador
    @Environment(\.scenePhase) private var fase
    @State private var permissao = UNAuthorizationStatus.notDetermined

    var body: some View {
        VStack(spacing: 0) {
            Cabecalho(titulo: "Lembretes") { nav.fluxo = nil }
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    exemplo
                    Text("Quando a vontade costuma vir?").font(.headline).foregroundStyle(Color.texto)
                    Fichas(opcoes: Opcoes.horarios, marcados: loja.dados.horarios) {
                        loja.dados.alternar($0, em: \.horarios)
                    }
                    if !horas.isEmpty {
                        Text("Avisamos às \(horas), um pouco antes.").modifier(Apoio())
                    }
                    Cartao {
                        chave("Marcar bons hábitos", \.avisoBoas)
                        chave("Frase de incentivo", \.avisoFrase)
                        chave("Texto discreto", \.textoDiscreto)
                        Button { nav.fluxo = .exemplos } label: {
                            HStack {
                                Text("Ver exemplos").font(.subheadline.weight(.semibold)).foregroundStyle(Color.texto)
                                Spacer()
                                Image(systemName: "chevron.right").font(.caption).foregroundStyle(Color.apagado)
                            }
                            .frame(minHeight: 50)
                        }
                    }
                }
                .padding(18)
            }
            rodape
        }
        .onAppear(perform: conferir)
        .onChange(of: fase) { _, nova in
            if nova == .active { conferir() }
        }
        .onChange(of: loja.dados) { _, dados in Avisos.reagendar(dados) }
    }

    @ViewBuilder private var rodape: some View {
        switch permissao {
        case .notDetermined:
            BotaoPrincipal(titulo: "Ativar lembretes") {
                Avisos.pedir { _ in
                    Avisos.reagendar(loja.dados)
                    conferir()
                }
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 8)
        case .denied:
            VStack(spacing: 4) {
                Text("Os avisos estão desligados nos Ajustes do iPhone.").modifier(Apoio())
                Button("Abrir Ajustes do iPhone") {
                    if let url = URL(string: UIApplication.openSettingsURLString) { UIApplication.shared.open(url) }
                }
                .modifier(Link2())
            }
            .padding(.bottom, 8)
        default:
            Text("Lembretes ativados.").modifier(Apoio()).padding(.bottom, 12)
        }
    }

    private var horas: String {
        Avisos.horas.filter { loja.dados.horarios.contains($0.nome) }
            .map { String(format: "%02d:%02d", $0.hora, $0.minuto) }
            .joined(separator: ", ")
    }

    private var exemplo: some View {
        HStack(alignment: .top, spacing: 12) {
            Logo(largura: 34)
            VStack(alignment: .leading, spacing: 2) {
                Text("Limiar").font(.caption).foregroundStyle(Color.apagado)
                Text(loja.dados.textoDiscreto ?? true ? "Cheguei um pouco antes." : "Você está livre há \(dias) dias.")
                    .font(.headline)
                    .foregroundStyle(Color.texto)
                Text("Respiramos um minuto?").modifier(Apoio())
            }
        }
        .modifier(Caixa())
    }

    private var dias: Int {
        Int((loja.dados.contagens?[loja.dados.habitoEmTela]?.atual(em: Date()) ?? 0) / 86_400)
    }

    private func conferir() {
        Avisos.permissao { permissao = $0 }
    }

    private func chave(_ nome: String, _ campo: WritableKeyPath<Dados, Bool?>) -> some View {
        Toggle(nome, isOn: Binding(
            get: { loja.dados[keyPath: campo] ?? true },
            set: { loja.dados[keyPath: campo] = $0 }))
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(Color.texto)
            .tint(Color.destaque)
            .frame(minHeight: 50)
    }
}

struct ApagarView: View {
    @EnvironmentObject private var loja: Loja
    @EnvironmentObject private var nav: Navegador

    var body: some View {
        VStack(spacing: 14) {
            Spacer()
            Image(systemName: "trash")
                .font(.system(size: 40, weight: .light))
                .foregroundStyle(Color.destaque)
                .frame(width: 96, height: 96)
                .background(Color.suave, in: Circle())
                .accessibilityHidden(true)
            Text("Apagar tudo?").modifier(Titulo())
            Text("Contadores, diário e planos serão removidos. Não dá para desfazer.")
                .modifier(Apoio())
                .multilineTextAlignment(.center)
            Spacer()
            BotaoPrincipal(titulo: "Manter meus dados") { nav.fluxo = nil }
            Button("Apagar tudo") {
                UserDefaults.standard.removeObject(forKey: "limiar.somDesligado")
                loja.apagarTudo()
            }
            .modifier(Link2())
        }
        .padding(18)
    }
}

struct ExemplosView: View {
    @EnvironmentObject private var loja: Loja
    @EnvironmentObject private var nav: Navegador

    var body: some View {
        let contagem = loja.dados.contagens?[loja.dados.habitoEmTela]
        let dias = Int((contagem?.atual(em: Date()) ?? 0) / 86_400)
        let ofensiva = loja.dados.ofensiva().dias
        return VStack(spacing: 0) {
            Cabecalho(titulo: "Seu dia") { nav.fluxo = .lembretes }
            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Exemplos de avisos. Toque para responder.").modifier(Apoio())
                    aviso("08:00", "Como você acordou hoje?", "Um toque e pronto.") {
                        nav.aba = .inicio
                        nav.fluxo = nil
                    }
                    aviso("15:00", "Algum bom hábito até agora?", "Os pequenos contam.") {
                        nav.aba = .boas
                        nav.fluxo = nil
                    }
                    aviso("21:30", "Você está livre há \(dias) \(dias == 1 ? "dia" : "dias").",
                          "Cheguei um pouco antes. Respiramos um minuto?") { nav.fluxo = .sos }
                    aviso("22:00", "\(ofensiva) \(ofensiva == 1 ? "dia" : "dias") de ofensiva",
                          "Passe por aqui quando puder.") { nav.fluxo = .ofensiva }
                }
                .padding(18)
            }
        }
    }

    private func aviso(_ hora: String, _ titulo: String, _ texto: String, acao: @escaping () -> Void) -> some View {
        Button(action: acao) {
            HStack(alignment: .top, spacing: 12) {
                Logo(largura: 34)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Limiar · \(hora)").font(.caption).foregroundStyle(Color.apagado)
                    Text(titulo).font(.headline).foregroundStyle(Color.texto)
                    Text(texto).modifier(Apoio())
                }
                .multilineTextAlignment(.leading)
            }
            .modifier(Caixa())
        }
    }
}
