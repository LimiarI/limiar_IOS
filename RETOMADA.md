# Retomada

Atualizado em 17/12/2026.

| Onda | Tema | Situação |
| --- | --- | --- |
| 1 | Mapa de possibilidades | Concluída |
| 2 | Estudo de psicologia | Concluída |
| 3 | Base do app e TestFlight | Concluída (17/12) |
| 4 | Protótipo de todas as telas (artefato) | Concluída (primeiro protótipo aprovado em 17/12; ajustes depois) |
| 5 | Código da versão 1 | **Atual** |
| 6 | Testes no TestFlight | Aguardando |
| 7 | Lançamento na App Store | Aguardando |

## Onda 4: protótipo
- Link: https://claude.ai/artifact/NyW1znDWftUSGzZ2dgPnqn (Play na tela "Protótipo navegável").
- Versão 6: 36 telas, identidade Maré, temas Portal e Aurora, tema claro e escuro, ícones de traço fino, Coisas boas, Lembretes, Ofensiva e metas curtas. Fluxo em `docs/fluxo.md`; ecossistema em `docs/ecossistema.md`; ideias em `docs/ideias.md`.
- Decidir: cor do SOS (coral, âmbar ou vermelho; comparar ao lado do mapa do fluxo) e o tom principal.
- Depois da validação: onda de identidade visual (várias versões para escolher).
- Fonte: `design/gerar.py` gera tudo em `design/project/` (editar o gerador, nunca os arquivos gerados).
- Dados do protótipo são de exemplo.
- [x] Primeiro protótipo aprovado em 17/12/2026: 33 telas, guia inicial em 3 passos, menu Início, Planos, Diário, Bons hábitos, Ajustes. Novos ajustes podem vir depois.

## Onda 3: passos
- [x] App mínimo (tela inicial e ícone) compilando no GitHub (v0.1.0, em `App/`).
- [x] Fluxos `Compilar` (automático) e `Enviar ao TestFlight` (manual) criados.
- [x] Bundle ID, app no App Store Connect e segredos criados (17/12).
- [x] Primeiro envio ao TestFlight (v0.1.0) concluído em 17/12.
- [x] v0.1.0 instalada pelo TestFlight; tela inicial conferida no iPhone (tema escuro).

## Plano das ondas (definido em 17/12)

### Onda 5: código da versão 1
| Passo | Versão | Entrega | Situação |
| --- | --- | --- | --- |
| 1 | 0.2 | Guia inicial, Tudo pronto, plano e Face ID | Concluído (testado no iPhone em 17/12) |
| 2 | 0.3 | Contador e Início: começar, recaída, desfazer, recorde, total, metas | Enviado ao TestFlight; falta testar |
| 3 | 0.4 | SOS completo com som da respiração e Falar com alguém | Enviado ao TestFlight; falta testar |
| 4 | 0.5 | Registro, Diário, Padrões e Planos | Enviado ao TestFlight; falta testar |
| 5 | 0.6 | Bons hábitos e Ofensiva | Incluído na 0.7 (sem envio próprio); falta testar |
| 6 | 0.7 | Ajustes, temas, lembretes e notificações, apagar dados | Enviado ao TestFlight (0.7.1 com acertos); falta testar |

Cada passo: compilar, enviar ao TestFlight, testar no iPhone e ajustar.

Antes de abril/2027: compilar com o SDK do iOS 27 (Xcode 27); aviso ITMS-90725 da Apple.

### Onda 6: testes
1. Uso real por 1 a 2 semanas e correções.
2. Convidar poucas pessoas adultas pelo TestFlight.
3. Revisar textos, acessibilidade e tema escuro.
4. Decidir login/servidor ou só iCloud (antes do lançamento).

Pronto quando: uma semana de uso sem erro grave.

### Onda 7: lançamento
1. Checar marca (INPI) e nomes parecidos.
2. Política de privacidade, textos e imagens da loja.
3. Envio à revisão da Apple (só com aprovação).

Pronto quando: o app estiver disponível na App Store.

### Depois da versão 1
Widget, bloqueio de apps, login/servidor e Android, conforme a decisão.

Escolhas feitas no código (revisar no teste):
- Cada hábito tem a própria contagem.
- O som da respiração (mar) toca mesmo no silencioso; o botão desliga e o app lembra.
- Ofensiva: começa com 2 dias de folga e ganha 1 a cada 7 dias (máximo 2).
- Lembretes só ligam depois de tocar em "Ativar lembretes".
- Nome discreto troca o nome do hábito por "Meu foco".
- 0.7.2: botão volta a "SOS · estou com vontade"; progresso do guia centralizado.
- 0.7.3: gestos (borda para voltar, puxar o topo para fechar, deslizar para apagar no Diário e nos Planos). Enviada ao TestFlight em 17/12 (run 15); falta testar.
- 0.7.4: bloco do SOS centralizado, recaída com contorno discreto, confete e pulsar (o artefato do protótipo ainda mostra o rodapé antigo).
- 0.7.5: contador menor, mais espaço no Início e Maré claro como padrão.
- 0.7.6: "Limiar" com L maiúsculo, slogan na tela de bloqueio e Face ID chamado sozinho ao voltar ao app.
- 0.8.0: widgets pequeno e médio com as cores do tema (App Group criado em 17/12); falta testar.
- 0.8.1: som de mar mais suave, aprovado em 17/12 (gerado por `design/som/gerar.py`); falta testar.
- 0.8.1 enviada ao TestFlight em 17/12 (run 13): widgets e som de mar; falta testar.
- 0.9.0: Início (Respirar, Motivos, "próxima meta"), tela Respirar, Registro simples, Momentos difíceis em três itens, Calendário, Editar lista de bons hábitos, plano feito e ações do SOS guardados. Mapa em `docs/conexoes.md`. Enviada em 17/12 (run 14). Falta testar.
- 0.9.1: nova escala de metas (1 h, 3 h, 6 h, 12 h, 1, 2, 3, 5, 7, 10, 14, 21, 30, 45, 60, 90, 120, 180, 270 dias, 1 ano, 1 ano e meio, 2 anos). Enviada ao TestFlight em 17/12 (run 15); falta testar.
- Aguardando teste: contador já iniciado na primeira abertura (não reproduzido no código).

## Decisões
- Nome: **Limiar** (consultar o INPI antes de publicar).
- Plataforma: iPhone. Sem Mac: compilação pelo GitHub Actions.
- Repositório público por enquanto (Actions padrão gratuito); fechar quando o projeto avançar.
- Envio ao TestFlight só manual (`workflow_dispatch`), com XcodeGen.
- Segredos só no GitHub. Nunca no código nem em chats.
- Versão 1: as telas do protótipo aprovado.
- Depois: rotina, registro de pensamentos, frases, notificações, widget e, talvez, bloqueio.
- Identidade oficial: Maré (Portal e Aurora como temas).
- A decidir depois: login/cadastro e servidor, iguais no iOS e num futuro Android, ou só iCloud sem conta. Por enquanto o foco é nas funcionalidades.
- Nome na loja: "Limiar: Livre há". Ícone: "Limiar".
- Todas as telas são prototipadas e aprovadas antes do código.

## Links
- Protótipo: https://claude.ai/artifact/NyW1znDWftUSGzZ2dgPnqn
- Identidade: https://claude.ai/artifact/SHfSRuLZ386kcjf6E6FAyR (Maré oficial; checar marcas parecidas registradas).
