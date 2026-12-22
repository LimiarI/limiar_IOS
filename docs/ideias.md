# Ideias para depois (a priorizar)

- App aprender os horários de risco pelos registros.
- Responder pela própria notificação.
- Frases de incentivo variadas, com o que a pessoa já fez.
- Avisos pontuais de avanço (18/12): uma notificação rara quando a pessoa alcança uma meta ou marco (ex.: "Você está há 7 dias sem recaída"), para lembrar que está indo bem. Só em metas da lista (`docs/fluxo.md`), nunca diária. Agendar no aparelho para a data da meta; recaída cancela e reagenda. Ligar por escolha em Lembretes.
- Escolha de trilha calma em Ajustes (hoje só chuva, com fade-in).
- Carregamento ao abrir o app (tela com a cor do fundo e fade) quando houver servidor.
- Login/servidor ou só iCloud, para não perder os dados. (Decidido 18/12: servidor com login obrigatório, sem criptografia de ponta a ponta, offline primeiro; fornecedor em análise, Supabase recomendado.)
- Assinaturas (decidido 18/12, depois do servidor): plano mensal e anual, telas de compra e produtos. iOS com StoreKit 2; Android com Google Play Billing; o status da assinatura fica na conta (servidor) para valer nos dois. Falta decidir o que é grátis e o que é pago; o SOS e o contador não devem ficar atrás da assinatura (sem culpa, sem pressão). Tela de compra com preço, período e renovação claros, "Restaurar compras", termos e privacidade. Antes de vender: conferir o enquadramento fiscal (MEI) e o contrato de apps pagos no App Store Connect.
- Bloqueio de apps.
- Android.

## Ideias de 22/12/2026 (pausa para reorganizar; nada codado)
**Ajustes pequenos (onda A, com protótipo antes)**
- Tirar "Já tenho um backup" das Boas-vindas: primeiro conta e login; importar só em Ajustes > Meus dados (já existe). Fecha de vez a ideia de importar sem conta.
- "Novo plano" vira botão flutuante "+" igual ao de Bons hábitos (`BotaoFlutuante`, mesma posição), no lugar da pílula.
- Frase na hora da recaída, só texto, sem notificação (voz de conversa, momento sensível): recomeçar agora vale tanto quanto recomeçar amanhã; a contagem já voltou a andar. Combate a ideia de "só vale começar em data fechada". Sem prometer nada.

**Anel do contador**
- Hoje o anel enche até a **próxima meta** (1 h, 3 h, 6 h, 12 h, 1 dia, 2 dias...) e o número grande já mostra os dias. Recomendação: manter o anel por meta (o "próximo dia" o contador já mostra) e dizer quanto falta ("faltam 2 h para 3 h"), pois hoje só aparece o nome da meta. Decisão dele pendente.

**Diário x tela de anotação (onda D, precisa de decisão e protótipo)**
- Hoje `RegistroView` serve a três situações (Nova anotação do Diário, fim do SOS/vitória, recaída) com as mesmas perguntas (sentimento, lugar, texto, pensamento e resposta). No Diário fica fora de sentido.
- Proposta: **Diário = anotação livre** (texto, data; opcionalmente lugar/sentimento). **Perguntas estruturadas só em vitória e recaída**, que alimentam Padrões e SOS.
- **O que volta ao SOS passa a ser escolha:** a resposta ao pensamento e "o que ajudou" voltam ao SOS; anotação livre nunca vai ao SOS, a não ser que a pessoa marque ("Mostrar no SOS"). É a exceção que o `CLAUDE.md` já prevê (texto livre do diário não precisa voltar).
- "Lembretes" no Diário: fica como ideia (anotação com lembrete), não entra na reorganização.

**Motivação além do SOS (ideias; nada urgente)**
- **(Parado por decisão dele em 22/12: não mexer por enquanto.)** **Aviso 1 hora depois de recair**, em vez de sempre ligado: oferecer na tela de recomeço ("Quer um aviso em 1 hora?"), uma vez só, dentro do máximo de 4 por dia e com texto discreto. Casa com a regra "nada depois de recaída além do que a pessoa pedir" e evita repetição.
- **Usar o que a própria pessoa escreveu** em "o que eu poderia fazer" na recaída: mostrar dentro do app no dia seguinte (cartão no Início), não na notificação (a tela bloqueada é discreta).
- **Impulso que não chega ao SOS** (relato real dele; **em debate**, a primeira proposta de atalhos não o convenceu, falta achar uma solução melhor): atalhos mais perto do dedo: o app já tem um comando de abrir o SOS (`AbrirSOSIntent`), que pode virar atalho da Siri, Botão de Ação e, no iOS 18, controle na Central de Controle e na tela bloqueada. Hoje o app é iOS 17, então o controle precisa de decisão. Também: aviso antes dos horários difíceis (já existe).
- **Convite do widget** depois do guia: cartão dentro do app (não notificação) com 3 passos curtos e as opções "Adicionar agora", "Agora não" e "Não mostrar mais"; volta espaçado (por exemplo, 3 e 10 dias) e para sozinho quando o widget já estiver na tela (o app consegue ver os widgets instalados). O iOS não deixa o app adicionar o widget sozinho.
- **Frases de motivação a partir dos dados** (horários, SOS, recaídas): continua em "frases variadas" acima.

**Criptografia (analisada em `docs/criptografia.md`, aguardando decisões dele)**
- Decisão atual (18/12): TLS e criptografia em repouso do Supabase, sem ponta a ponta. Ele quer um meio-termo simples. Critérios para avaliar as opções: perda de dados se esquecer a senha, vários aparelhos, esforço para a pessoa, e o que a Política de Privacidade vai dizer. Decidir **antes** da onda de documentação, porque a Política depende disso.

## Cuidados
- Notificação discreta por padrão: a tela bloqueada não revela o hábito.
- No máximo 4 notificações por dia.
- Avisos de avanço entram na conta do máximo de 4 por dia e usam o texto discreto por padrão (a tela bloqueada não revela o hábito). Nada depois de recaída além do que a pessoa pedir.
- Nunca ameaçar: nada de "você vai perder" ou contagem regressiva.
