import SwiftUI

struct PlanosView: View {
    @EnvironmentObject private var loja: Loja
    @EnvironmentObject private var nav: Navegador
    @State private var paraApagar: Plano?

    var body: some View {
        VStack(spacing: 0) {
            Text("Planos")
                .font(.title.bold())
                .foregroundStyle(Color.texto)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 18)
                .padding(.top, 12)
            // Lista nativa: o deslize para apagar é fluido e não confunde com o interruptor.
            List {
                Text("O que fazer quando a vontade vier.")
                    .modifier(Apoio())
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                    .listRowInsets(EdgeInsets(top: 12, leading: 18, bottom: 6, trailing: 18))
                ForEach(loja.dados.listaPlanos) { plano in
                    HStack(spacing: 12) {
                        Button { nav.fluxo = .plano(plano, novo: false) } label: {
                            VStack(alignment: .leading, spacing: 3) {
                                Text("Quando \(plano.se)").font(.footnote).foregroundStyle(Color.apagado)
                                Text("vou \(plano.entao)").font(.headline).foregroundStyle(Color.texto)
                                Text(plano.ativo ? "Aparece no SOS" : "Não aparece no SOS")
                                    .font(.caption.weight(.semibold)).foregroundStyle(Color.destaque)
                            }
                            .multilineTextAlignment(.leading)
                            .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.borderless)
                        Toggle("Plano ativo", isOn: ativo(plano))
                            .labelsHidden()
                            .tint(Color.destaque)
                    }
                    .modifier(Caixa())
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                    .listRowInsets(EdgeInsets(top: 6, leading: 18, bottom: 6, trailing: 18))
                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                        Button { paraApagar = plano } label: { Label("Apagar", systemImage: "trash") }
                            .tint(Color.destaque)
                    }
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            Button {
                nav.fluxo = .plano(Plano(se: "", entao: ""), novo: true)
            } label: {
                Text("Novo plano")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.sobreDestaque)
                    .padding(.horizontal, 28)
                    .frame(minHeight: 44)
                    .background(Color.destaque, in: Capsule())
            }
            .buttonStyle(EncolheAoToque())
            .padding(.bottom, 10)
        }
        .alert("Apagar este plano?", isPresented: Binding(
            get: { paraApagar != nil }, set: { if !$0 { paraApagar = nil } })) {
            Button("Manter", role: .cancel) {}
            Button("Apagar", role: .destructive) {
                if let plano = paraApagar {
                    loja.dados.apagar(plano)
                    loja.avisar("Plano apagado.")
                }
            }
        }
    }

    private func ativo(_ plano: Plano) -> Binding<Bool> {
        Binding(get: { plano.ativo }, set: { novo in
            var alterado = plano
            alterado.ativo = novo
            loja.dados.salvar(alterado)
            loja.avisar(novo ? "Ativado. Aparece no SOS." : "Desligado. Sai do SOS.")
        })
    }
}

struct PlanoEdicaoView: View {
    @EnvironmentObject private var loja: Loja
    @EnvironmentObject private var nav: Navegador
    @State var plano: Plano
    let novo: Bool

    private let ideias = [("Noite", "eu deitar com o celular", "deixar o celular na sala"),
                          ("Tédio", "eu ficar sem nada para fazer", "caminhar por 5 minutos"),
                          ("Ansiedade", "eu me sentir ansioso", "respirar 6 vezes")]

    var body: some View {
        VStack(spacing: 0) {
            Cabecalho(titulo: novo ? "Novo plano" : "Editar plano", voltar: sair)
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Quando acontecer…").font(.footnote).foregroundStyle(Color.apagado)
                        TextField("eu deitar com o celular", text: $plano.se, axis: .vertical)
                        Divider().overlay(Color.linha)
                        Text("eu vou…").font(.footnote).foregroundStyle(Color.apagado)
                        TextField("deixar o celular na sala", text: $plano.entao, axis: .vertical)
                    }
                    .foregroundStyle(Color.texto)
                    .modifier(Caixa())
                    if novo {
                        Text("Ideias prontas").font(.footnote).foregroundStyle(Color.apagado)
                        Fichas(opcoes: ideias.map(\.0), marcados: ideias.filter { $0.1 == plano.se }.map(\.0)) { nome in
                            if let ideia = ideias.first(where: { $0.0 == nome }) {
                                plano.se = ideia.1
                                plano.entao = ideia.2
                            }
                        }
                    }
                }
                .padding(18)
            }
            VStack(spacing: 4) {
                BotaoPrincipal(titulo: novo ? "Salvar plano" : "Salvar") {
                    plano.se = plano.se.trimmingCharacters(in: .whitespacesAndNewlines)
                    plano.entao = plano.entao.trimmingCharacters(in: .whitespacesAndNewlines)
                    if !plano.se.isEmpty && !plano.entao.isEmpty {
                        loja.dados.salvar(plano)
                        loja.avisar(plano.ativo ? "Plano salvo. Ele aparece no SOS." : "Plano salvo.")
                    } else {
                        loja.avisar("Plano não salvo: preencha os dois campos.")
                    }
                    sair()
                }
                if !novo {
                    Button("Apagar plano") {
                        loja.dados.apagar(plano)
                        loja.avisar("Plano apagado.")
                        sair()
                    }
                    .modifier(Link2())
                }
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 8)
        }
        .voltarComGesto(sair)
    }

    private func sair() {
        nav.aba = .planos
        nav.fluxo = nil
    }
}
