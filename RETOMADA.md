# Retomada

Atualizado em 17/12/2026.

## Situação
- **Versão atual:** 1.0.0, no TestFlight (run 16), com as quatro ondas da revisão (`docs/revisao-0.9.1.md`).
- **Ainda não testada no iPhone.** Último teste confirmado: 0.2.
- **Onda 6 (testes):** atual.

## Próximos passos
1. **Testar a 1.0.0 no iPhone** (roteiro passado no chat: retorno, SOS, registro, avisos, widgets).
2. **Revisar frases vagas** no app: listar todas de uma vez para aprovação (prometido, ainda não feito).
3. Ajustes que saírem do teste.

## Pendências e pontos em aberto
- Protótipo ainda mostra as telas antigas: a 1.0.0 foi codificada antes da aprovação, a pedido. Atualizar `design/gerar.py` (inclusive "Mapa do fluxo") depois do teste.
- Sem tela "Seu dia" e sem recorde no Início (cortes).
- O registro não vem mais pré-marcado; os sentimentos da pessoa só aparecem primeiro.
- Contador já iniciado na primeira abertura: relatado, não reproduzido.
- Antes de abril/2027: compilar com o SDK do iOS 27 (aviso ITMS-90725).

## Ondas 6 e 7
**Onda 6:** uso real por 1 a 2 semanas; convidar poucas pessoas adultas; revisar textos, acessibilidade e tema escuro; decidir login/servidor ou só iCloud.
Pronto quando: uma semana de uso sem erro grave.

**Onda 7:** checar marca (INPI); política de privacidade, textos e imagens da loja; envio à revisão (só com aprovação).
Pronto quando: disponível na App Store.

## Decisões
- Nome **Limiar**; na loja "Limiar: Livre há". Bundle ID `app.limiar` (não mudar).
- iPhone, sem Mac: compilação e envio pelo GitHub Actions.
- Repositório público por enquanto; fechar quando o projeto avançar.
- Identidade oficial: Maré (claro por padrão). Portal e Aurora são temas.
- Telas são prototipadas e aprovadas antes do código.
- Depois da versão 1: bloqueio de apps, login/servidor (ou iCloud) e Android.

## Histórico de versões
| Versão | O que entrou |
| --- | --- |
| 0.1 a 0.2 | Base, TestFlight, guia inicial, plano e Face ID |
| 0.3 a 0.6 | Contador, SOS, registro, diário, padrões, planos, bons hábitos, ofensiva |
| 0.7.x | Ajustes, temas, lembretes, gestos, contador menor, slogan e Face ID |
| 0.8.x | Widgets (pequeno e médio) e som de mar |
| 0.9.0 | Respirar, Motivos no Início, registro simples, calendário, editar lista, conexões |
| 0.9.1 | Nova escala de metas |
| 1.0.0 | Retorno ao usuário, antes e depois no SOS, pensamento e resposta, resumo de 7 dias, avisos, correções |

## Links
- Protótipo: https://claude.ai/artifact/NyW1znDWftUSGzZ2dgPnqn
- Identidade: https://claude.ai/artifact/SHfSRuLZ386kcjf6E6FAyR
