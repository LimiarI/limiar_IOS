# Fluxo do app (versão 1)

## Navegação
5 abas: **Início**, **Planos**, **Diário**, **Bons hábitos**, **Ajustes** (ícones e estilo em `docs/identidade.md`).
O Início não tem atalhos: SOS em tela cheia, círculo (Progresso), chama (Dias seguidos) e humor do dia. Respirar abre pelo humor difícil e pela Ajuda; Motivos, pelos Ajustes; anotação nova, pelo lápis do Diário.
Widget pequeno e médio têm o botão SOS (abre direto no SOS).

```mermaid
flowchart TD
  L[Face ID, se ligado] --> I
  A[Boas-vindas] --> Ct[Entrar ou criar conta] --> Nm0[Seu nome] --> G1[Hábitos] --> G2[Motivos] --> G3[Momentos] --> P[Tudo pronto]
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
  Aj --> Co[Conta e dados] --> Sa[Sair da conta] --> A
  Co --> Ec[Excluir conta] --> A
  Co --> Ex[Exportar]
  Co --> Im[Importar backup]
  Aj --> Mo[Meus motivos]
  Bv -.->|Usar outra conta, se logado| Ct
  Pt[Entrar obrigatório, sem sessão e com dados] --> Sy[Guardando seus dados] --> I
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
Pílula pequena e clara acima do menu inferior, por 3 s, com vibração leve. Em todas as telas, dá para dispensar na hora: arrastar para baixo ou para os lados (ou tocar). Se o arrasto for curto, ela volta ao lugar. Só aparece onde o efeito não é visível na própria tela (humor, vitória, plano feito, recaída desfeita e meta alcançada mostram o resultado no lugar). Meta alcançada troca a linha "Próxima meta" por "Meta alcançada: X" (toque fecha). O confete cai uma vez por meta, na primeira vez que o Início a mostra, e some sozinho em cerca de 4 s (não depende de tocar); a linha continua até o toque. Sem confete com "Reduzir movimento". Recaída zera a conta de metas vistas. Recaída registrada mostra "Nova contagem iniciada · Desfazer" por 15 s no lugar de "Registrar recaída".
No SOS: "Falar com alguém" aparece também quando a vontade está Forte ou Demais.

## Transições
Abas: fade de 0,2 s e a cápsula do menu desliza. Telas de detalhe entram da direita e voltam pela direita (0,3 s). SOS e Respirar entram com fade e zoom leve; os passos do SOS e do guia deslizam. Vitória aparece em sequência. Trocas no lugar (meta, Desfazer) em fade de 0,2 s. Botões encolhem 3% ao toque. "Reduzir movimento" troca tudo por fade e deixa a onda do SOS parada.

## Ajustes
3 grupos: **Meu caminho** (Seu nome, O que quero mudar, Meus motivos, Meus momentos difíceis, Falar com alguém), **Preferências** (Lembretes e horários, Aparência, Face ID, Modo discreto) e **Conta** (uma linha só: Conta e dados). Ícones de traço fino, todos diferentes. Rodapé com a versão.

## Metas e dias seguidos
- Metas: 1 h, 3 h, 6 h, 12 h; 1, 2, 3, 5, 7, 10, 14, 21, 30, 45, 60, 90, 120, 180, 270 dias; 1 ano, 1 ano e meio, 2 anos.
- Dias seguidos: dias de participação, separada do contador. Recaída não zera. Folgas: começa com 2, ganha 1 a cada 7 dias (máximo 2). Prêmios em 3, 7, 14, 30, 60, 90, 180 e 365 dias.
- Nunca avisar "você perdeu".

## Lembretes
Ligados só por escolha (o guia já oferece). No máximo 4 por dia, por 14 dias; depois, reforços leves até 60 dias. Antes dos horários difíceis (abrem o SOS), de manhã, à tarde (bons hábitos) e à noite (ofensiva). Texto discreto por padrão. Tudo agendado no aparelho.

## Base de UX
Uma ação principal por tela; ações no alcance do polegar; alvos de 44 pt ou mais; gestos do iPhone (voltar pela borda, puxar para fechar, deslizar para apagar); cor nunca é o único sinal; sem vermelho de punição (terracota suave só como estado, como em recaída e humor pesado, nunca como erro).

## Conta e sincronização (no app desde a 1.3.0 e 1.4.0; protótipo no grupo "Conta")
- **Boas-vindas já logado** (conta existe, mas sem dados no aparelho, ex.: guia fechado no meio, ou conta nova sem dados): "Vamos começar" vai direto ao guia; abaixo da lista de benefícios, "Conectado como (e-mail)" e o link "Usar outra conta", que sai da conta, limpa o aparelho e abre Entrar ou criar conta. Sem esse link a pessoa ficaria presa, pois o Ajustes só existe depois do guia. "Voltar" no guia, já logado, volta às Boas-vindas.
- Novo usuário: Boas-vindas > "Vamos começar" > **Entrar ou criar conta** (caixa de aceite, Apple, e-mail) > **Guardando seus dados** > guia. Quem já tem dados na conta cai direto no Início (aparelho novo adota a conta inteira). Só aparece com o servidor configurado.
- **Entrar (obrigatório)** (4.3c, no app desde a 1.5.4; protótipo: tela `portao`): quem abre o app sem sessão e já tem dados (app antigo, backup importado, conta apagada ou sessão perdida em outro aparelho) vê "Entre na sua conta / Seus dados deste iPhone serão guardados nela." com a caixa de aceite, Apple e e-mail, **sem Voltar** e sem entrar no app por outro caminho. Depois do login passa por "Guardando seus dados" (baixa antes de enviar; só então abre o Início). Quem não quer conta apaga o app. Fresh install segue Boas-vindas > Entrar ou criar conta > guia. Offline com sessão guardada abre normal; sem sessão e sem internet, "Sem conexão" e "Tentar de novo".
- **E-mail:** abas Entrar | Criar conta; criar pede e-mail, senha e repetir senha (mín. 8); confirmação por código de 6 números (hoje o Supabase manda link; código depende de SMTP próprio); "Esqueci a senha" leva a Recuperar senha > Código > Nova senha.
- **Guardando seus dados:** baixa e envia; se falhar, mostra o motivo em âmbar e "Tentar de novo" (não abre o guia).
- **Marcos zerando com a contagem (22/12, app na 1.6.0):** a lista de Marcos do Progresso segue a contagem atual, como a próxima meta do Início; depois de uma recaída as metas voltam a contar do começo. O que já foi alcançado fica em Recorde, Somado e Seus melhores tempos (nada diminui).
- **Onda A (protótipo de 22/12, app na 1.6.0):** Boas-vindas sem "Já tenho um backup" (importar só em Conta e dados); Planos com "+" flutuante no lugar da pílula "Novo plano"; depois de recomeçar, no topo da tela de anotação da recaída, o cartão "Não precisa esperar amanhã. Recomeçar agora já conta."
- **Diário e Momentos (protótipo de 22/12, app na 1.6.0):** o Diário guarda só **anotações livres** (tela "Nova anotação", só texto, sem perguntas fixas). Recaída e vitória abrem "Como foi?" (sentimento, lugar e texto; opcional, dá para pular), que guarda um **Momento**: não aparece na lista do Diário, aparece no Calendário (blocos separados "Momentos" e "Anotações" ao abrir o dia), em Padrões e nas sugestões do SOS. Padrões abre pelo Calendário. **Diário** ganha: linha "Para começar" (sugestão de escrita que abre a Nova anotação já com a pergunta), faixa "Dias em que você escreveu" (7 dias, só anotações), linha "Há um mês", em tom quente, (aparece quando há anotação ou vontade vencida no mesmo dia de um mês atrás; toque abre aquele dia no Calendário; nunca destaca uma recaída) e anotações com duas linhas de prévia; "Calendário" vira botão no topo. **Calendário** mais leve: grade, uma linha de resumo do dia (humor, bons hábitos, respiração, plano), Momentos e Anotações só quando existem; saem "No mês" e o cartão de padrão. **Padrões** passa a abrir pelo Progresso. Sai da anotação o botão "Venci uma vontade" (a vontade que não chega ao SOS segue em debate). Depois de salvar um Momento, aviso "Momento salvo" no Início.
- **Ajustes > Conta e dados (protótipo de 22/12, app na 1.6.0)** (uma tela só, junta as antigas Minha conta e Meus dados): uma linha "Entrou com" (provedor e e-mail juntos) e a última sincronização; **Seus dados** (Exportar meus dados, Importar backup); Termos de Uso e Política de Privacidade (resumos provisórios; a data do aceite aparece dentro dos Termos); **Sair da conta** e **Excluir conta e dados**. Sem conta disponível (versão sem servidor), a tela mostra só Exportar e Importar.
- **Sair da conta:** guarda tudo antes; sem internet, avisa em âmbar e não remove nada. Depois remove os dados do iPhone; voltam ao entrar de novo.
- **Excluir conta e dados** (Ajustes > Conta e dados, abaixo de Sair): tela "Excluir conta?" com "Manter minha conta" (principal) e "Excluir minha conta" (texto). Texto: "Sua conta e seus registros serão apagados, também deste iPhone. Esta ação é permanente." e, menor, "Quer uma cópia? Exporte antes, em Conta e dados." Ao confirmar, o botão vira "Excluindo conta…", chama `rpc/excluir_minha_conta`, sai, limpa o aparelho e volta às Boas-vindas com a pílula "Conta excluída." Sem internet ou erro do servidor: aviso âmbar "Não deu para excluir agora. Confira a conexão. Nada foi apagado." e nada é removido do aparelho. Onda 4.3b: quem entrou com Apple confirma com a Apple antes (para revogar o token). Protótipo: telas `excluirconta` e `excluirerro`.
- **Um botão só para apagar:** "Excluir conta e dados" (Ajustes > Conta e dados). O antigo "Apagar tudo" saiu (nasceu quando o app era só local).
- **Sincronização:** ao voltar ao primeiro plano, 3 s depois de cada mudança e ao entrar. Sem internet nada se perde; tenta no próximo gatilho.
- **Aceite:** caixa "Li e concordo com os Termos de Uso e a Política de Privacidade" (desmarcada) acima dos botões; sem marcar, "Aceite os termos para continuar." em âmbar. Termos reais: onda de documentação; "Termos atualizados" e "Ler texto completo" ainda não existem no app.
- Botão do Google só aparece com `Configuracao.googleAtivo`.
- Erros em âmbar, sem vermelho.

- Diário (22/12): só anotações livres; Momentos (recaída/vitória) aparecem no Calendário, Padrões e SOS. Padrões e "Seus últimos 7 dias" abrem/ficam no Progresso.

- Chave (E2): Conta e dados > Chave de recuperação; "Guarde sua chave" (convite, só na E3); "Digitar a chave" (aparelho sem a chave, só na E3). Sair e Excluir lembram de ver a chave.

- Chave na sincronização (E3): conta nova ou antiga cria a chave no 1º uso e mostra "Guarde sua chave" (uma vez). Aparelho novo da mesma conta Apple recebe a chave pelo iCloud (espera até 5 s); sem ela, "Digite sua chave" (12 palavras). "Começar de novo" apaga os itens da conta no servidor (`recomecar_conta`).
