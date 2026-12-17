# Retomada

Atualizado em 17/12/2026.

| Onda | Tema | Situação |
| --- | --- | --- |
| 1 | Mapa de possibilidades | Concluída |
| 2 | Estudo de psicologia | Concluída |
| 3 | Base do app e TestFlight | **Atual** (depois da validação do protótipo) |
| 4 | Protótipo de todas as telas (artefato) | **Pronto para validar** |
| 5 | Código da versão 1 | Depois do protótipo aprovado |
| 6 | Testes no TestFlight | Aguardando |
| 7 | Lançamento na App Store | Aguardando |

## Onda 4: protótipo
- Link: https://claude.ai/artifact/NyW1znDWftUSGzZ2dgPnqn (Play na tela "Protótipo navegável").
- Versão 6: 36 telas, identidade Maré, temas Portal e Aurora, tema claro e escuro, ícones de traço fino, Coisas boas, Lembretes, Ofensiva e metas curtas. Fluxo em `docs/fluxo.md`; ecossistema em `docs/ecossistema.md`; ideias em `docs/ideias.md`.
- Decidir: cor do SOS (coral, âmbar ou vermelho; comparar ao lado do mapa do fluxo) e o tom principal.
- Depois da validação: onda de identidade visual (várias versões para escolher).
- Fonte: `design/gerar.py` gera tudo em `design/project/` (editar o gerador, nunca os arquivos gerados).
- Dados do protótipo são de exemplo.
- [ ] Validar com o dono do projeto e aplicar ajustes.

## Onda 3: passos
- [ ] Registrar o Bundle ID `app.limiar`.
- [ ] Criar o app "Limiar" no App Store Connect.
- [ ] Criar os 4 segredos no GitHub: `ASC_KEY_ID`, `ASC_ISSUER_ID`, `APPLE_TEAM_ID`, `ASC_KEY_P8`.
- [ ] App mínimo + fluxo de envio ao TestFlight.

Pronto quando: o app mínimo abrir no iPhone pelo TestFlight.

## Decisões
- Nome: **Limiar** (consultar o INPI antes de publicar).
- Plataforma: iPhone. Sem Mac: compilação pelo GitHub Actions.
- Repositório público por enquanto (Actions padrão gratuito); fechar quando o projeto avançar.
- Envio ao TestFlight só manual (`workflow_dispatch`), com XcodeGen.
- Segredos só no GitHub. Nunca no código nem em chats.
- Versão 1: contador, SOS e diário de gatilhos.
- Depois: rotina, registro de pensamentos, frases, notificações, widget e, talvez, bloqueio.
- Identidade oficial: Maré (Portal e Aurora como temas).
- A decidir depois: login/cadastro e servidor, iguais no iOS e num futuro Android, ou só iCloud sem conta. Por enquanto o foco é nas funcionalidades.
- Nome na loja: "Limiar: Livre há". Ícone: "Limiar".
- Todas as telas são prototipadas e aprovadas antes do código.

## Para o usuário validar (v6)

- Protótipo: https://claude.ai/artifact/NyW1znDWftUSGzZ2dgPnqn (som da respiração, temas em Ajustes → Aparência, "Bons hábitos").
- Identidade: https://claude.ai/artifact/SHfSRuLZ386kcjf6E6FAyR. Maré é a oficial; slogan "Sua pausa antes de agir." (pode encurtar) e checar marcas parecidas já registradas.
- Depois de aprovado: configuração da Apple e primeira versão no TestFlight.
