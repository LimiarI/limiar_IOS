# Escopo da versão 1

## Ciclo principal
SOS → registro curto → o app mostra o padrão → a pessoa escreve o plano "se X, faço Y" → o próximo SOS mostra esse plano.

## Entra
- **Início:** contador por hábito (começar, recaída, desfazer, recorde, total, próxima meta), humor do dia. Sem atalhos extras.
- **SOS:** respirar, observar a vontade, motivos, plano e ações, "mais 5 minutos", falar com alguém (CVV 188).
- **Registro:** como estava, onde e texto opcional. Menos de 30 segundos.
- **Diário:** semana com ícone por tipo, resumo dos últimos 7 dias, lista com deslize para apagar, calendário (dia e mês) e padrões (a partir de 3 registros). Lápis flutuante para nova anotação.
- **Planos:** criar, editar e apagar.
- **Bons hábitos:** sugestões e itens próprios (botão "+" abre Novo bom hábito), com edição da lista.
- **Dias seguidos:** dias de participação, folgas, missões e prêmios.
- **Ajustes:** escolhas do guia, lembretes, temas (Maré, Portal, Aurora; claro, escuro, automático), seu nome (opcional), Modo discreto, Face ID, Conta (sair e Excluir conta e dados, único jeito de apagar), Meus dados (exportar e importar backup) e versão do app.
- **Progresso:** somado, recorde, vencidas, melhores tempos e marcos, com explicação curta ao tocar.
- **Widgets:** pequeno e médio, os dois com botão SOS.
- **Avisos:** pílula flutuante em todas as telas, que some em 3 s ou ao arrastar.
- **Ícone do app:** claro e escuro (iOS 18 ou mais); menu com ícones próprios (ver `docs/identidade.md`).

## Entra antes da publicação (decidido em 18/12/2026)
A primeira publicação na loja já sai com conta e servidor; não haverá versão só local.
- **Conta:** login obrigatório (Apple, Google e e-mail), sair, recuperar senha e excluir conta dentro do app.
- **Offline primeiro:** tudo é gravado no aparelho na hora; uma fila envia ao servidor quando houver internet, sem aviso de erro para a pessoa. Primeiro acesso precisa de internet uma vez.
- **Servidor:** Supabase (plano grátis no lançamento; Pro quando houver usuários ou assinantes que sustentem). Sem criptografia de ponta a ponta. Acesso por linha em todas as tabelas. Backup próprio, fora do repositório.
- **Dados atuais:** sobem para a conta no primeiro login.
- **Assinatura mensal e anual:** depois do servidor (ver `docs/ideias.md`).

## Fora
Bloqueio de apps, módulo de comida, Android (trilha à parte, com o mesmo servidor).
