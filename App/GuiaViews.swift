import SwiftUI

/// Moldura dos três passos: topo, conteúdo rolável e botões.
struct PassoGuia<Conteudo: View>: View {
    let passo: Int
    let titulo: String
    let texto: String
    let voltar: () -> Void
    let seguir: () -> Void
    var pular: (() -> Void)?
    var rotuloPular = "Ainda não sei"
    @ViewBuilder let conteudo: Conteudo

    var body: some View {
        VStack(spacing: 0) {
            TopoGuia(passo: passo, voltar: voltar)
                .padding(.horizontal, 18)
                .padding(.top, 8)
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Text(titulo)
                        .font(.title2.bold())
                        .foregroundStyle(Color.texto)
                        .accessibilityAddTraits(.isHeader)
                    Text(texto)
                        .font(.subheadline)
                        .foregroundStyle(Color.apagado)
                    conteudo
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(18)
            }
            VStack(spacing: 4) {
                BotaoPrincipal(titulo: "Continuar", acao: seguir)
                if let pular {
                    Button(rotuloPular, action: pular)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color.apagado)
                        .frame(minHeight: 44)
                }
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 8)
        }
        .voltarComGesto(voltar)
        .background(Color.fundo.ignoresSafeArea())
    }
}

struct TudoProntoView: View {
    @EnvironmentObject private var loja: Loja
    @Environment(\.scenePhase) private var fase
    @State private var ajustando = false
    @State private var avisando = false

    var body: some View {
        VStack(spacing: 0) {
            Text(Rotulos.contador)
                .font(.title.bold())
                .foregroundStyle(Color.texto)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 18)
                .padding(.top, 12)

            ScrollView {
                VStack(spacing: 14) {
                    Text("Tudo pronto\(loja.dados.sufixoNome)")
                        .font(.title2.bold())
                        .foregroundStyle(Color.texto)
                    Text("A contagem começa quando você tocar no botão.")
                        .font(.subheadline)
                        .foregroundStyle(Color.apagado)
                        .multilineTextAlignment(.center)

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Seu primeiro plano")
                            .font(.headline)
                            .foregroundStyle(Color.texto)
                            .padding(.leading, 4)
                        VStack(alignment: .leading, spacing: 12) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Quando").font(.footnote.weight(.bold)).foregroundStyle(Color.destaque)
                                Text(loja.dados.se).font(.title3.bold()).foregroundStyle(Color.texto)
                            }
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Eu vou").font(.footnote.weight(.bold)).foregroundStyle(Color.destaque)
                                Text(loja.dados.entao).font(.title3.bold()).foregroundStyle(Color.texto)
                            }
                            Button("Editar plano") { ajustando = true }
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(Color.texto)
                                .padding(.horizontal, 16)
                                .frame(minHeight: 44)
                                .background(Color.cartao, in: Capsule())
                                .overlay(Capsule().stroke(Color.linha, lineWidth: 1))
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(16)
                        .background(Color.cartao, in: RoundedRectangle(cornerRadius: 20))
                        .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.destaque.opacity(0.4), lineWidth: 1))
                    }

                    Toggle(isOn: faceID) {
                        HStack(spacing: 12) {
                            Selo(icone: "lock")
                            Text("Proteger com Face ID")
                                .font(.subheadline)
                                .foregroundStyle(Color.texto)
                        }
                    }
                    .tint(Color.destaque)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(Color.cartao, in: RoundedRectangle(cornerRadius: 20))

                    Button {
                        Avisos.pedir { avisando = $0 }
                    } label: {
                        HStack(spacing: 12) {
                            Selo(icone: "bell")
                            Text(avisando ? "Lembretes ativados" : "Ativar lembretes")
                                .font(.subheadline)
                                .foregroundStyle(Color.texto)
                            Spacer()
                            if avisando {
                                Image(systemName: "checkmark").foregroundStyle(Color.destaque)
                            }
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .background(Color.cartao, in: RoundedRectangle(cornerRadius: 20))
                    }
                    .disabled(avisando)

                }
                .padding(18)
                .padding(.top, 20)
            }

            RodapeMar(titulo: "Começar agora") {
                loja.dados.comecar(em: Date())
                Avisos.reagendar(loja.dados)
            }
        }
        .background(Color.fundo.ignoresSafeArea())
        // A folha ficaria por cima da tela de bloqueio.
        .onChange(of: fase) { _, nova in
            if nova == .background && loja.dados.faceID { ajustando = false }
        }
        .sheet(isPresented: $ajustando) { PlanoView(se: loja.dados.se, entao: loja.dados.entao) }
    }

    /// Só muda depois que o iPhone confirma a identidade.
    private var faceID: Binding<Bool> {
        Binding(get: { loja.dados.faceID }, set: { novo in
            Tranca.confirmar(motivo: novo ? "Proteger o Limiar" : "Desativar a proteção") { ok in
                if ok { loja.dados.faceID = novo }
            }
        })
    }
}

struct PlanoView: View {
    @EnvironmentObject private var loja: Loja
    @Environment(\.dismiss) private var fechar
    @State var se: String
    @State var entao: String

    var body: some View {
        NavigationStack {
            Form {
                Section("Quando acontecer…") {
                    TextField("eu deitar com o celular", text: $se, axis: .vertical)
                }
                Section("eu vou…") {
                    TextField("deixar o celular na sala", text: $entao, axis: .vertical)
                }
            }
            .navigationTitle("Editar plano")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { fechar() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Salvar") {
                        loja.dados.seProprio = se.trimmingCharacters(in: .whitespacesAndNewlines)
                        loja.dados.entaoProprio = entao.trimmingCharacters(in: .whitespacesAndNewlines)
                        fechar()
                    }
                }
            }
        }
        .tint(Color.destaque)
    }
}
