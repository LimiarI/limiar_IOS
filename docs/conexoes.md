# Conexões: o que a pessoa informa e onde volta

Regra: tudo que é informado no app precisa voltar para a pessoa (única exceção possível: texto livre do diário).
Atualizar este arquivo e a tela "Mapa do fluxo" do protótipo sempre que nascer ou mudar uma tela ou rotina.

```mermaid
flowchart LR
  subgraph Informa
    H[Hábitos a mudar]; Mo[Motivos]; Ho[Horários]; Se[Sentimentos]; Aj[O que ajuda]
    Hu[Humor do dia]; Bo[Bons hábitos]; Re[Respirar]; Rg[Registro]; Pl[Plano feito]; Ac[Ações no SOS]; Rc[Recaída]
  end
  subgraph Volta
    C[Contadores]; S[SOS]; Av[Avisos]; P[Plano]; Cal[Calendário]; Of[Ofensiva]; Pa[Padrões]; Di[Diário]
  end
  H --> C
  Mo --> S
  Pe[Pensamento e resposta] --> S & Cal
  In[Intensidade] --> Cal & S
  Pc[Pessoa de confiança] --> S
  Ho --> Av & P
  Se --> P & Rg
  Aj --> S & P
  Hu --> Cal & Of
  Bo --> Cal & Of
  Re --> Cal & Of
  Rg --> Di & Cal & Pa
  Pl --> Cal & Of
  Ac --> Cal & S
  Rc --> C & Di & Pa & Cal
  Pa --> P
  P --> S
```

| O que informa | Onde informa | Onde volta | Técnica | O que medir |
| --- | --- | --- | --- | --- |
| Hábitos a mudar (e nome do "Outro") | Guia, Ajustes | Um contador para cada um; recaída pergunta qual | Definição de meta | Metas alcançadas |
| Motivos (lista e com as próprias palavras) | Guia, Ajustes, atalho Motivos | Passo 3 do SOS, na ordem da pessoa | Motivação e valores | — |
| Horários difíceis | Guia, Momentos difíceis, Lembretes | Hora dos avisos, plano sugerido | Antecipação de gatilho | SOS aberto por aviso (ainda não medido) |
| Sentimentos comuns | Guia, Momentos difíceis | Plano sugerido, ordem no Registro | Análise funcional | — |
| O que ajuda | Momentos difíceis | Sugestões do SOS e plano sugerido | Enfrentamento | Ações marcadas |
| Humor do dia | Início | Resposta no próprio cartão ("Hoje está …", altura fixa); "Respirar 1 minuto" se difícil, "Falar com alguém" se pesado; calendário | Automonitoramento | Dias difíceis |
| Bom hábito novo (botão "+") | Bons hábitos | Lista de hoje, calendário, resumo de 7 dias | Ativação comportamental | Dias marcados |
| Bons hábitos | Aba Bons hábitos | Calendário, resumo de 7 dias, recaída | Ativação comportamental | Dias marcados |
| Respiração (3 ciclos) | SOS, Respirar | Calendário, ofensiva | Regulação | — |
| Abertura do SOS | automático | Resumo de 7 dias | Automonitoramento | Uso do SOS |
| Intensidade antes e depois | SOS | Vitória, calendário, resumo de 7 dias | Surfar a onda | A vontade baixou? |
| Vontade vencida (1 min ou mais no SOS) | SOS | Vitória, Diário, calendário | Prevenção de recaída | Vontades vencidas |
| O que ajudou | Registro da onda | Próximo SOS ("Já funcionou com você") | Reforço de estratégia | — |
| Pensamento e resposta | Registro | Próximo SOS, calendário | Reestruturação cognitiva | — |
| Momento (Como foi? após recaída ou vitória: sentimento, lugar, texto) | SOS, recaída | Calendário (Momentos), Padrões do hábito, SOS | Análise funcional | Registros |
| Anotação livre (só texto) | Diário | Diário e Calendário (Anotações) | — (texto livre, exceção prevista) | Anotações |
| Planos | Planos, Padrões | SOS (ativos) | Plano se-então | Plano feito |
| Ações marcadas no SOS | Mais 5 minutos | Calendário, ordem das sugestões, "Já funcionou" | Enfrentamento | — |
| Pessoa de confiança | Falar com alguém | Botão de ligar | Apoio social | — |
| Recaída | Início, SOS, widget | Contador (total não diminui), Diário, Padrões | Sem culpa | Volta no dia |

Toda informação recebe retorno na hora, no mesmo formato (`App/Retorno.swift`): o que aconteceu e onde volta.

## Atualização 1.1.x (17/12/2026)
| Função | Dado informado | Volta para a pessoa como | Técnica (TCC) | O que medir |
|---|---|---|---|---|
| Humor do dia | nível 0–4, um por dia (o novo substitui o do dia) | calendário; missão do dia; aviso "Falar com alguém" (3 de 5 dias difíceis); cartão "Humor e vontades" em Padrões | automonitoramento | dias com humor marcado; vontades em dias "mal" x outros |
| Humor e vontades (Core/Humor.swift) | humor + anotações | frase só com 6+ dias marcados; antes, "poucos dias" | automonitoramento, ligar emoção e comportamento | frase exibida por nível de dados |
| Contexto do momento (Core/Contexto.swift) | anotações e vitórias | SOS (passos 1 e 3), recaída, convite de plano | prevenção de recaída, auto-eficácia | uso do convite; vontades vencidas por faixa |
| Vontade vencida declarada | confirmação da pessoa | total, diário, calendário | auto-eficácia | vontades vencidas |
| Avisos nos horários difíceis | horários das anotações | lembrete antes do horário | intenção de implementação | horários com aviso |
| Exportar meus dados | nenhum | arquivo JSON da pessoa | autonomia | exportações |
| Importar backup | arquivo da exportação | substitui os dados do aparelho (o nome atual fica se o arquivo não tiver); contador volta com o mesmo início | autonomia | importações concluídas |
| Seu nome (guia e Ajustes) | texto opcional, só no aparelho | Vitória, Recaída, SOS passo 1, "Tudo pronto", aviso da manhã; nada no Início/widget; "Modo discreto" esconde | vínculo sem pressão | nome preenchido; frases com e sem nome |
| Versão do app | nenhum | rodapé de Ajustes ("Limiar · versão X (build)") | suporte | — |
| Widget: pílula SOS | toque no widget pequeno | abre o app direto no SOS (destino guardado no grupo do app e lido ao abrir) | acesso rápido na hora da vontade | aberturas do SOS pelo widget (ainda não medido) |
| Calendário (dia e mês) | nenhum (só mostra) | título do dia, linhas com ícone e "No mês": dias com atividade, vontades vencidas, hábito mais marcado | automonitoramento | — |
| Progresso (cartões e títulos) | nenhum (só explica) | texto curto de cada número; "Ver no Diário" nas vencidas | clareza | — |

## Conta e servidor (planejado em 18/12/2026; no app desde a 1.3.0)
| Função | Dado informado | Volta para a pessoa como | Técnica (TCC) | O que medir |
|---|---|---|---|---|
| Conta | e-mail ou Apple/Google | Ajustes > Conta; dados em outro aparelho; recuperar senha | continuidade | contas criadas |
| Sincronização | nenhum (automática) | mesmos dados em qualquer aparelho; "Última sincronização" em Ajustes | continuidade | — |

## Auditoria 18/12/2026 (campos que faltavam na tabela)
| Função | Dado informado | Volta para a pessoa como | Técnica (TCC) | O que medir |
|---|---|---|---|---|
| Aparência | tema e luz | cores do app e do widget na hora | conforto | — |
| Lembretes | avisos de bons hábitos, frase do dia, texto discreto, aviso padrão | notificações nos horários escolhidos | intenção de implementação | avisos ligados |
| Face ID | liga ou desliga | tranca ao abrir o app | privacidade | — |
| Contato (Falar com alguém) | nome e telefone | botão "Ligar para …" na hora, na mesma tela | apoio social | — |

## Conta e sincronização (1.4.x)
| O que a pessoa informa | Volta para ela em | Técnica / o que medir |
|---|---|---|
| E-mail e senha, ou Apple | Conta e dados > "E-mail" e "Entrou com" | — |
| Código de 6 números (quando houver SMTP) | Confirma a conta | — |
| Aceite dos termos (caixa marcada) | Termos de Uso > data do aceite (do servidor); registro de versão, hash e data | Prova no servidor; medir aceites sem falha de rede |
| Login obrigatório (4.3c, 1.5.4) | Tela "Entre na sua conta" quando há dados no aparelho e nenhuma sessão | Depois do login, "Guardando seus dados" e o app abre; dados do aparelho sobem para a conta (mescla pelo carimbo) | Continuidade; medir entradas pelo portão e falhas |
| Todos os dados do app | Voltam ao entrar em outro aparelho; Conta > "Última sincronização" | Fila local e envio em lotes; medir itens pendentes e falhas |
| Sair da conta | Boas-vindas; dados removidos do iPhone e mantidos na conta | — |
| Excluir conta e dados (1.5.x; único jeito de apagar) | Confirmação em "Excluir conta?"; Boas-vindas com a pílula "Conta excluída."; dados apagados da conta e do aparelho; o aceite fica sem dono no servidor; sem internet ou com erro, aviso âmbar e nada é apagado | Autonomia; medir exclusões concluídas |
| Usar outra conta (Boas-vindas, já logado) | Sai da conta, limpa o aparelho e abre Entrar ou criar conta; o e-mail da conta atual aparece acima como "Conectado como" | Evita ficar preso na conta errada; medir usos |

- Diário (22/12): "Para começar" abre Nova anotação com a pergunta; "Há um mês" abre o dia no Calendário; "Seus últimos 7 dias" voltou no Progresso.

- Chave de recuperação (E2, 22/12): criada e guardada no Keychain do iCloud (`GuardaChave`); "Chave de recuperação" em Conta e dados mostra as 12 palavras e copia (some do clipboard em 2 min); lembrete em Sair e Excluir; excluir conta apaga a chave do aparelho. A criação automática e o uso na sincronização vêm na E3.

- Criptografia na sincronização (E3, 22/12): `Loja.sincronizar` abre o cadeado `cofre` do servidor; com chave que confere, tudo vai cifrado (`CifraSync`) e volta aberto. Sem a chave no aparelho, aparece "Digite sua chave" por cima de tudo. A conta antiga migra sozinha: reenvia tudo cifrado e só então chama `limpar_itens_legiveis`.
