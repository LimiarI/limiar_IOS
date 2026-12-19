# Loja (App Store)

Decidido em 18/12/2026. Tudo aqui é para colar no App Store Connect; revisar antes de enviar.

## Decidido
| Campo | Valor | Limite |
| --- | --- | --- |
| Nome | Limiar: Mudança de Hábitos (26) | 30 |
| Subtítulo | Sua pausa antes de agir (23) | 30 |
| Nome na tela do iPhone | Limiar (`CFBundleDisplayName` no `project.yml`; não muda) | |
| Bundle ID e SKU | `app.limiar` (não mudam) | |

- Por que "Mudança de Hábitos": simples, positivo (muda, não "controla" nem "cura") e sem repetir a palavra "pausa" do subtítulo. "Pausa e Hábitos" e "Hábitos e Impulsos" foram descartados.
- O nome pode ser editado até o app ir para a revisão; depois, só ao criar uma nova versão. O subtítulo pode mudar a cada versão.
- O nome precisa estar livre na loja. Se a loja recusar, tentar "Limiar: Hábitos e Mudança" ou voltar a decidir.

## Onde editar
- **Nome e subtítulo:** App Store Connect > Meus Apps > Limiar > Informações do app (menu lateral, em Geral). Conferir o idioma principal (Português, Brasil) e salvar.
- **Palavras-chave, descrição e texto promocional:** na página da versão (por exemplo "1.0 Preparar para envio").

## Palavras-chave (rascunho, 96 de 100 caracteres)
```
impulso,vício,compulsão,autocontrole,gatilhos,recaída,redes sociais,respiração,diário,foco,metas
```
- Separar por vírgula, sem espaço. Não repetir palavras do nome e do subtítulo (já entram na busca): limiar, mudança, hábitos, pausa, antes, agir.
- Fora de propósito: "ansiedade", "TCC", "tratamento", "terapia" (sugerem tratamento de saúde) e nomes de outras marcas.

## Texto promocional (rascunho, até 170 caracteres)
Sua pausa antes de agir: respire, pense e escolha o que fazer, sem culpa.

## Descrição (rascunho)
Limiar é a sua pausa antes de agir. Quando a vontade aparece, o app ajuda você a respirar, pensar e escolher o que fazer, sem culpa.

O que você encontra:
• Tempo sem recaída: um contador que recomeça na hora, sem cobrança, e guarda o seu total acumulado.
• Botão SOS: respiração guiada, perguntas curtas e ações que já ajudaram você.
• Anotações: registre o que sentiu e o que aconteceu; o app devolve isso em padrões e dicas pessoais.
• Planos: defina o que fazer nos horários mais difíceis do seu dia.
• Bons hábitos e metas curtas: reconheça o que está dando certo.
• Lembretes e widget: acompanhe o contador na tela inicial.

Seus dados ficam no seu aparelho e na sua conta, e o app funciona sem internet.

Regras do texto (do `CLAUDE.md`): não rotular a pessoa de viciada, não prometer cura, não usar "onda" nem "ofensiva", palavras que a pessoa já usa.

## Antes de enviar à revisão (pendente)
- [ ] Checar marcas parecidas no INPI (nome "Limiar").
- [ ] Política de privacidade (URL pública) e URL de suporte (precisa descrever conta, servidor e sincronização; o texto da loja não pode dizer "dados só no aparelho").
- [ ] Excluir conta dentro do app: feita (1.5.x, falta teste dele); falta a revogação do token da Apple (4.3b), exigência da App Store.
- [ ] Conta de demonstração (e-mail e senha) para a revisão da Apple, sem expor segredo neste repositório.
- [ ] Capturas de tela do iPhone nos tamanhos exigidos, geradas do app real ou do protótipo.
- [ ] Categoria (Saúde e fitness ou Estilo de vida) e classificação etária (público adulto).
- [ ] Ícone: já aplicado na 1.2.5 (claro e escuro); a loja usa o claro.
- [ ] Revisar e colar nome, subtítulo, palavras-chave, texto promocional e descrição.
- [ ] Envio à revisão só com aprovação dele.
