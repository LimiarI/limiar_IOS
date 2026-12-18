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

## Cuidados
- Notificação discreta por padrão: a tela bloqueada não revela o hábito.
- No máximo 4 notificações por dia.
- Avisos de avanço entram na conta do máximo de 4 por dia e usam o texto discreto por padrão (a tela bloqueada não revela o hábito). Nada depois de recaída além do que a pessoa pedir.
- Nunca ameaçar: nada de "você vai perder" ou contagem regressiva.
