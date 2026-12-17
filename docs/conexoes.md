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

| O que informa | Onde informa | Onde volta |
| --- | --- | --- |
| Hábitos a mudar | Guia, Ajustes | Um contador para cada um (Início); o widget mostra o hábito em tela |
| Motivos | Guia, Ajustes, atalho Motivos | Passo 3 do SOS |
| Horários difíceis | Guia, Momentos difíceis, Lembretes | Hora dos avisos, plano sugerido |
| Sentimentos comuns | Guia, Momentos difíceis | Plano sugerido, pré-seleção e ordem no Registro |
| O que ajuda | Momentos difíceis | Sugestões do SOS e plano sugerido |
| Humor do dia | Início | Calendário, ofensiva |
| Bons hábitos | Aba Bons hábitos | Calendário, ofensiva, tela de recaída |
| Respiração | SOS, Respirar | Calendário, ofensiva |
| Registro (sentimento, lugar) | Diário, SOS, recaída | Diário, calendário, Padrões |
| Registro (texto) | Registro | Calendário e o próprio registro |
| Planos | Planos | SOS |
| Plano marcado como feito | SOS | Calendário |
| Ações marcadas no SOS | SOS (mais 5 minutos) | Calendário e ordem das sugestões |
| Onda atravessada | SOS | Total na vitória, Diário, calendário |
| Recaída | Início, SOS | Contador (total não diminui), Diário, Padrões, calendário |
