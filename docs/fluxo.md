# Fluxo do app (versão 1)

## Navegação
5 abas: **Início**, **Planos**, **Diário**, **Bons hábitos**, **Ajustes** (ícones e estilo em `docs/identidade.md`).
O Início não tem atalhos: SOS em tela cheia, círculo (Progresso), chama (Dias seguidos) e humor do dia. Respirar abre pelo humor difícil e pela Ajuda; Motivos, pelos Ajustes; anotação nova, pelo lápis do Diário.
Widget pequeno e médio têm o botão SOS (abre direto no SOS).

```mermaid
flowchart TD
  L[Face ID, se ligado] --> I
  A[Boas-vindas] --> Nm0[Seu nome] --> G1[Hábitos] --> G2[Motivos] --> G3[Momentos] --> P[Tudo pronto]
  P -->|Começar| I[Início]
  I -->|SOS| S1[1 Respirar] --> S2[2 Surfar] --> S3[3 Motivos] --> S4[4 Escolher]
  S1 & S2 & S3 & S4 -->|Estou melhor| V[Vitória]
  S4 -->|Ainda forte| M[Mais 5 min] --> S2
  S4 -->|Recaí| R
  M -->|Falar com alguém| H[CVV 188]
  I -->|Registrar recaída| R[Confirmar] -->|Recomeçar| Rg[Registro]
  V -->|Anotar| Rg
  Wd[Widget] -->|SOS| S1
  I -->|Círculo| Pr[Progresso]
  I -->|Ofensiva| O[Ofensiva]
  I -->|Humor difícil| Re[Respirar]
  I -->|Humor pesado| H
  I --> Di[Diário] --> Cal[Calendário]
  Di -->|Lápis| Rg
  Pr -->|Ver no Diário| Di
  Di --> Pa[Padrões] --> N[Plano]
  I --> Pl[Planos] --> N
  I --> B[Bons hábitos] --> E[Editar lista]
  B --> Nb[Novo bom hábito]
  I --> Aj[Ajustes]
  Aj --> Nm[Seu nome]
  Aj --> Mo[Meus motivos]
  Aj --> Md[Meus dados] --> Ex[Exportar]
  Md --> Im[Importar backup]
  Md --> Del[Apagar dados] --> A
  Bv[Boas-vindas] -.->|Já tenho um backup| Im
```

## Regras de ligação
| Regra | Motivo |
| --- | --- |
| "Estou melhor" nos passos do SOS | Saída sempre visível |
| Fechar o SOS volta ao Início sem cobrar | Sem culpa |
| Recaída pede confirmação e permite desfazer | Evita zerar por engano |
| Registro pode ser pulado ("Cancelar" se for novo) | Menos atrito |
| Voltar e Salvar retornam à tela de origem | Sem desvios |

## Retorno
Pílula pequena e clara acima do menu inferior, por 3 s, com vibração leve. Em todas as telas, dá para dispensar na hora: arrastar para baixo ou para os lados (ou tocar). Se o arrasto for curto, ela volta ao lugar. Só aparece onde o efeito não é visível na própria tela (humor, vitória, plano feito, recaída desfeita e meta alcançada mostram o resultado no lugar). Meta alcançada troca a linha "próxima meta" por "Meta alcançada: X" (toque fecha). Recaída registrada mostra "Nova contagem iniciada · Desfazer" por 15 s no lugar de "Registrar recaída".
No SOS: "Falar com alguém" aparece também quando a vontade está Forte ou Demais.

## Transições
Abas: fade de 0,2 s e a cápsula do menu desliza. Telas de detalhe entram da direita e voltam pela direita (0,3 s). SOS e Respirar entram com fade e zoom leve; os passos do SOS e do guia deslizam. Vitória aparece em sequência. Trocas no lugar (meta, Desfazer) em fade de 0,2 s. Botões encolhem 3% ao toque. "Reduzir movimento" troca tudo por fade e deixa a onda do SOS parada.

## Metas e dias seguidos
- Metas: 1 h, 3 h, 6 h, 12 h; 1, 2, 3, 5, 7, 10, 14, 21, 30, 45, 60, 90, 120, 180, 270 dias; 1 ano, 1 ano e meio, 2 anos.
- Dias seguidos: dias de participação, separada do contador. Recaída não zera. Folgas: começa com 2, ganha 1 a cada 7 dias (máximo 2). Prêmios em 3, 7, 14, 30, 60, 90, 180 e 365 dias.
- Nunca avisar "você perdeu".

## Lembretes
Ligados só por escolha (o guia já oferece). No máximo 4 por dia, por 14 dias; depois, reforços leves até 60 dias. Antes dos horários difíceis (abrem o SOS), de manhã, à tarde (bons hábitos) e à noite (ofensiva). Texto discreto por padrão. Tudo agendado no aparelho.

## Planejado: conta e sincronização (ainda não está no app)
Antes do guia: **Entrar** (Apple, Google, e-mail) e **Criar conta**; em Ajustes, **Conta** (e-mail, sair, excluir conta, última sincronização). Offline: grava local e envia depois, sem aviso de erro. Telas serão prototipadas e aprovadas antes do código; o "Mapa do fluxo" do protótipo é atualizado junto.

## Base de UX
Uma ação principal por tela; ações no alcance do polegar; alvos de 44 pt ou mais; gestos do iPhone (voltar pela borda, puxar para fechar, deslizar para apagar); cor nunca é o único sinal; sem vermelho de punição (terracota suave só como estado, como em recaída e humor pesado, nunca como erro).

## Telas de conta (protótipo de 18/12/2026, aguardando aprovação)
- Boas-vindas > **Criar conta** (Apple, Google, e-mail) > Seu nome > guia. Quem já tem conta entra por aqui também.
- **Entrar com e-mail**: e-mail e senha > Guardando seus dados > Início. Links: Esqueci a senha, Criar conta com e-mail.
- **Criar conta com e-mail**: e-mail e senha (mín. 8) > **Código de confirmação** (6 números) > Seu nome.
- **Recuperar senha**: e-mail > Código > **Nova senha** > Guardando seus dados.
- **Guardando seus dados**: aparece na entrada; sobe o que já está no aparelho. **Sem internet**: só na primeira entrada.
- **Ajustes > Conta**: e-mail, entrou com, última sincronização; Sair da conta (remove dados do aparelho, ficam na conta); Excluir conta (apaga servidor e aparelho).
- Erros em âmbar, sem vermelho: "Confira o e-mail e a senha.", "A senha precisa ter pelo menos 8 caracteres.", "O código tem 6 números.".

## Aceite dos termos (protótipo de 18/12/2026, aguardando aprovação)
- Em **Entrar ou criar conta**, caixa "Li e concordo com os Termos de Uso e a Política de Privacidade" (começa desmarcada) acima dos botões. Sem marcar, os botões ficam esmaecidos e, ao tocar, aparece "Aceite os termos para continuar." (âmbar).
- Os links abrem **Termos de Uso** e **Política de Privacidade** (resumo, versão e data; "Ler texto completo" ainda sem destino) e voltam para a tela de origem.
- **Termos atualizados**: tela de aceite quando sair uma versão nova (mesma caixa; "Sair da conta" como saída).
- **Ajustes > Conta**: "Termos aceitos" com a data, e atalhos para Termos e Política.
- Resumos de texto são provisórios, para revisão de advogado antes da loja.

## Conta no app (1.3.0)
- Novo usuário: Boas-vindas > "Vamos começar" > Entrar ou criar conta (aceite, Apple, e-mail) > "Preparando sua conta" > guia (nome...). Só aparece com o servidor configurado (secrets no CI).
- Quem já usa o app: Ajustes > Conta > Minha conta (Entrar / dados da conta). O login obrigatório para todos entra junto com a sincronização (onda 4).
- Diferenças provisórias em relação ao protótipo (voltam a ficar iguais na onda 4): sem "Última sincronização", sem "Excluir conta", "Sair da conta" mantém os dados no iPhone, "Preparando sua conta" no lugar de "Guardando seus dados", resumos de Termos/Política marcados como provisórios, sem "Ler texto completo", sem "Termos atualizados".
- Botão do Google só aparece com `Configuracao.googleAtivo`.

## Sincronização (1.4.0)
- Ao abrir o app, 3 s depois de cada mudança e ao entrar: baixa o que veio da conta e envia a fila. Sem internet nada se perde; tenta de novo no próximo gatilho.
- Primeiro login: dados deste iPhone sobem; aparelho novo (só valores de fábrica) adota a conta inteira.
- Sair da conta: guarda tudo antes; se não der (sem internet), avisa em âmbar e não remove nada. Depois remove os dados do iPhone; voltam ao entrar de novo.
- Apagar tudo (Meus dados) com conta: apaga também da conta (o texto avisa).
- Conta mostra "Última sincronização". Continua provisório: sem "Excluir conta", resumos de Termos/Política provisórios.
