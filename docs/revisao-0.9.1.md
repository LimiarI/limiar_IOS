# Revisão da 0.9.1 (17/12/2026)

Feita por leitura do código e dos documentos. Não substitui o teste no iPhone.
As quatro ondas foram codificadas na 1.0.0 (falta o teste).

## O que está bom (manter)
- Ciclo SOS → registro → padrão → plano: a espinha está certa.
- Sem culpa: total não diminui, recaída tem desfazer, ofensiva separada do contador.
- Plano se-então, "surfar a onda", expiração longa (4 s / 6 s).
- Dados no aparelho, texto discreto, Face ID, CVV.
- Visual enxuto, um botão principal por tela.

## Erros de rotina (corrigir primeiro)
- E1. Missão "Respirar uma vez" abre o SOS, não a tela Respirar.
- E2. Abrir SOS ou Respirar já marca "respiração feita", sem respirar.
- E3. "Estou melhor" no passo 1, com 2 segundos, conta como onda atravessada.
- E4. Avisos passam do limite de 4 por dia do próprio projeto (até 7). 7:30 e 8:00 quase juntos.
- E5. Avisos só são agendados para 9 dias: quem some para de receber.
- E6. O guia promete agir antes, mas não pede permissão de aviso (só em Ajustes > Lembretes).
- E7. Recaída (inclusive pelo widget) não diz qual hábito vai zerar.
- E8. Com vários planos ativos, o SOS só mostra o primeiro.

## Informação que entra e não volta (fere a regra de conexões)
- C1. Intensidade da vontade no SOS não é gravada ("Média" já vem marcada).
- C2. "O que ajudou?" e "O que passou pela cabeça?" não voltam no SOS.
- C3. "Seu plano está aqui se precisar" (humor Mal): o Início não mostra plano.
- C4. Registro vem pré-preenchido; salvar sem olhar distorce os Padrões.
- C5. Padrões mistura recaída, vitória e anotação, e todos os hábitos. Vitória vazia já conta para os 3 registros.
- C6. "Criar um plano para isso" abre plano em branco, sem usar o padrão.

## TCC: o que é usado
| Técnica | Situação |
| --- | --- |
| Plano se-então | Bom |
| Surfar a onda (prevenção de recaída por atenção plena) | Bom, sem medir antes e depois |
| Recaída sem culpa | Bom |
| Automonitoramento | Parcial: dados pouco confiáveis (C1, C4, E2, E3) |
| Análise situação, pensamento, consequência | Parcial: falta a consequência |
| Motivos e valores | Fraco: lista fixa, 3 na ordem do app |
| Ativação comportamental | Fraco: bons hábitos soltos, sem ligação com o humor |
| Reestruturação de pensamento | Quase ausente |
| Psicoeducação | Quase ausente |
| Revisão de progresso | Ausente |

## No desenvolvimento
- Há base escrita (base-psicologica.md), mas as decisões não apontam para ela.
- As medidas de "Testar no MVP" não têm como ser calculadas: abertura do SOS não é gravada.
- Proposta: em conexoes.md, cada função nova declara técnica, fonte e o que medir.

## O que falta
- F1. Antes e depois da vontade no SOS, com o resultado na vitória.
- F2. "O que já funcionou com você" no SOS.
- F3. Cartão de pensamento: frase permissiva ("só hoje") e a resposta da própria pessoa, mostrada no SOS.
- F4. Resumo semanal: ondas, intensidade, horário difícil, uma sugestão de plano.
- F5. Comemoração ao bater meta e prêmio (hoje não há).
- F6. Apoio quando a vontade está "Forte/Demais" ou o humor fica ruim vários dias: atalho visível para CVV e pessoa de confiança.
- F7. Nome próprio para "Outro" e motivo escrito pela pessoa.

## Para não poluir
- Tirar a tela "Seu dia" (exemplos de avisos).
- Tirar o recorde do Início (já está em Progresso).
- Psicoeducação em uma frase dentro do SOS, sem aba nova.
- Resumo semanal dentro do Diário.
- Mostrar o cartão de pensamento só depois de existir um.

## Evidência (efeitos modestos)
- Monitorar progresso ajuda (d = 0,40; 138 estudos, metas em geral, principalmente saúde): https://eprints.whiterose.ac.uk/91437/
- Intervenções "na hora certa" para uso de substâncias: resultados mistos: https://discovery.ucl.ac.uk/id/eprint/10133803/
- Nada disso valida o Limiar; só o uso real dirá.

## Ondas propostas
1. Consertar: E1 a E8 (E5: reforçar o agendamento, o iOS limita a 64 avisos).
2. Ligar as pontas: C1 a C6, com F1 e F2.
3. Profundidade TCC: F3, F4, F6.
4. Motivação e limpeza: F5, F7, cortes.
Telas novas passam pelo protótipo antes do código.
