# Retomada

Atualizado em 17/12/2026.

## Situação
- **Versão atual:** 0.9.1, no TestFlight (run 15). Compilou e passou nos testes do Core.
- **Ainda não testada no iPhone.** Último teste confirmado: 0.2 (guia, plano e Face ID). Depois disso houve só retornos pontuais de tela.
- **Onda 5 (código da versão 1):** telas feitas; falta o teste.

| Onda | Tema | Situação |
| --- | --- | --- |
| 1 a 4 | Possibilidades, psicologia, base/TestFlight, protótipo | Concluídas |
| 5 | Código da versão 1 | **Atual** |
| 6 | Testes no TestFlight | Próxima |
| 7 | Lançamento na App Store | Aguardando |

## Próximos passos
1. **Testar a 0.9.1 no iPhone:**
   - texto dentro do círculo; atalhos Respirar, Motivos e Anotar;
   - registro e Diário → Ver calendário;
   - Bons hábitos → Editar lista (ocultar e mostrar);
   - SOS: marcar plano feito e uma ação, conferir no calendário;
   - som de mar e widgets; gestos.
2. **Revisar frases vagas** no app: listar todas de uma vez para aprovação (prometido, ainda não feito).
3. Ajustes que saírem do teste.
4. Aprovar as ondas da revisão (`docs/revisao-0.9.1.md`).

## Pendências e pontos em aberto
- Contador já iniciado na primeira abertura: relatado, não reproduzido no código. Testar com "Apagar meus dados".
- O texto do registro aparece no calendário, não na lista do Diário.
- `Registro.quem` e `Registro.precisa` seguem no modelo sem tela.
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

## Links
- Protótipo: https://claude.ai/artifact/NyW1znDWftUSGzZ2dgPnqn
- Identidade: https://claude.ai/artifact/SHfSRuLZ386kcjf6E6FAyR
