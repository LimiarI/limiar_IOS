# Limiar: instruções para o Claude

## Ao começar um chat
0. `git pull` (há outro chat, de design e marca, que também envia commits).
1. Leia `RETOMADA.md`, `docs/escopo-v1.md`, `docs/fluxo.md`, `docs/conexoes.md` e `docs/servidor.md`.
2. Continue dos "Próximos passos" da retomada.

## Como trabalhar
- Responder em português, curto e direto (leitura no celular).
- Trabalhar em ondas: um objetivo, 2 a 4 passos, "pronto quando" claro. Mostrar só a etapa atual e o progresso.
- Ao fim de cada etapa, atualizar `RETOMADA.md`.
- Não afirmar que algo está no iPhone da pessoa sem o teste dela.
- Antes de ele testar algo que mexe nos dados ou na conta, pedir um backup (Meus dados > Exportar).
- Nunca pedir nem aceitar no chat senha, `service_role`, chave `.p8` da Apple, segredo do Google ou senha do banco; só URL do projeto e chave pública.

## Compilar e enviar
- Sem Mac: GitHub Actions. `Compilar` roda no push em `main` (testa o Core e compila). Subir `MARKETING_VERSION` em `project.yml` a cada versão.
- O arquivo `App/Configuracao.swift` fica vazio no repositório: o CI o preenche com os segredos `SUPABASE_URL` e `SUPABASE_PUBLISHABLE_KEY` (em `build.yml` e `testflight.yml`). Sem eles o app sai sem conta.
- O Core é compilado junto com o app (sem módulo): não usar `import LimiarCore` em `App/`. Só o CI compila; erros de Swift só aparecem lá.
- SQL novo: testar num Postgres 16 local (ver `supabase/README.md`), depois ele roda no SQL Editor e relata.
- Se a fila cancelar por falta de máquina, disparar `build.yml` de novo por `workflow_dispatch`.
- `Enviar ao TestFlight` é manual. Autorizado em 17/12/2026: disparar sempre que preciso, sem perguntar, depois que `Compilar` passar. Avisar qual versão foi.
- Envio para a App Store continua pedindo aprovação.
- Commit só de documentos ou protótipo leva `[skip ci]`.

```
gh api -X POST repos/LimiarI/limiar_IOS/actions/workflows/testflight.yml/dispatches -f ref=main
```

## Regras do produto
- Sem culpa: nada de vermelho de punição (o botão SOS pode usar cor quente), "você falhou" ou aviso de sequência perdida.
- O total acumulado nunca diminui.
- Comida fica fora do contador: nunca contar jejum, calorias ou peso.
- Não rotular a pessoa de viciada nem prometer cura.
- Dados no aparelho primeiro (tudo funciona offline); cópia na conta do servidor (Supabase), com login obrigatório, sem criptografia de ponta a ponta (decidido em 18/12/2026). Público adulto.
- Sincronização: nunca enviar antes de baixar com sucesso; aparelho novo adota a conta; comparar JSON de forma semântica; "Sair" só remove dados do aparelho depois de guardar tudo.
- Servidor: regra de acesso por linha (RLS) em toda tabela, só o dono lê e grava o que é dele; a chave privilegiada (`service_role`) nunca vai no app; testar que uma conta não enxerga a outra. Exclusão de conta dentro do app.
- Não gravar dados pessoais de ninguém neste repositório (é público). Segredos só no GitHub. Backups do servidor ficam fora daqui, em local privado.

## Conexões
- Tudo que a pessoa informa precisa voltar para ela (única exceção possível: texto livre do diário). Nada só para lançar.
- Ao criar ou mudar tela, rotina ou função, atualizar `docs/conexoes.md`, `docs/fluxo.md` e a tela "Mapa do fluxo" do protótipo.
- Campos novos em `Dados` são opcionais, para os dados já salvos continuarem abrindo.

- Todo dado informado responde na hora com `loja.avisar(...)`. Exceção: quando o efeito já aparece na própria tela (humor no cartão "Hoje está …", vitória, plano feito, recaída desfeita no lugar do botão, meta alcançada no lugar da próxima meta). O aviso é uma pílula pequena e clara, acima do menu inferior, que some em 3 s.
- Função nova declara a técnica e o que medir na tabela de `docs/conexoes.md`.

## Textos
- Palavras que a pessoa já usa; não criar nomes próprios (nada de "onda" ou "ofensiva" na tela).
- Claro e profissional: curto, sem explicar demais, sem tom infantil.
- Uma coisa, um nome: "anotação", "vontade vencida", "dias seguidos".

## Design
- Prototipar e aprovar cada tela num artefato (Design) antes de codar. Fonte: `design/gerar.py` (editar o gerador, nunca os arquivos em `design/project/`).
- Fontes: Sora só no nome "Limiar"; contadores do app na fonte do sistema; o widget usa fonte mais leve. Não trocar fonte de contador sem ele pedir.
- Interface limpa, harmoniosa, confortável e simples. Princípios sólidos de UX/UI.
- Sem estética genérica de IA: nada de excesso de gradiente, brilho ou enfeite.
- Ícones de traço fino; emoji só em troféu e pódio.
- Textos neutros: não repetir avisos como "não é tratamento".
- Movimento suave e curto (0,2 a 0,4 s), conforme `docs/fluxo.md`; respeitar "Reduzir movimento".
- Botão SOS: terracota `#C2452A` com texto branco (`Color.sosBotao`), igual no Início e no widget.
- Voz de conversa só nos momentos sensíveis (SOS, recaída, registro, avisos): acolher, devolver a escolha à pessoa, sem cobrar, sem prometer e sem se passar por uma pessoa. No resto, texto direto.
