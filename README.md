# Limiar

App para iPhone que ajuda a atravessar impulsos e mudar hábitos, sem culpa.
Nome e frase da loja ainda serão trocados. É apoio, não tratamento.

## O que tem hoje (1.5.2, em testes no TestFlight)
- Contador "Seu progresso" por hábito, com recorde, total, metas e widgets com botão SOS.
- SOS em passos e tela Respirar, com som de chuva.
- Diário, calendário, padrões e planos "quando X, vou Y".
- Bons hábitos, dias seguidos, lembretes, temas, nome opcional, Face ID, exportar e importar backup.
- Conta: entrar com Apple ou e-mail, aceite dos termos com prova no servidor, sincronização, sair da conta e excluir conta e dados.

Conta (Apple e e-mail) e sincronização: os dados ficam no aparelho e numa cópia na conta (Supabase). Tudo funciona sem internet.

## Documentos
| Arquivo | Para quê |
| --- | --- |
| [RETOMADA.md](RETOMADA.md) | Onde paramos e o que falta |
| [CLAUDE.md](CLAUDE.md) | Regras de trabalho e comandos |
| [docs/escopo-v1.md](docs/escopo-v1.md) | O que entra na versão 1 |
| [docs/fluxo.md](docs/fluxo.md) | Telas e navegação |
| [docs/conexoes.md](docs/conexoes.md) | O que a pessoa informa e onde volta |
| [docs/base-psicologica.md](docs/base-psicologica.md) | Evidências e cuidados |
| [docs/servidor.md](docs/servidor.md) | Conta, servidor e sincronização |
| [docs/criptografia.md](docs/criptografia.md) | Auditoria e proposta de criptografia (só análise) |
| [docs/loja.md](docs/loja.md) | Textos e checklist da App Store |
| [docs/identidade.md](docs/identidade.md) | Marca, cores e fonte |
| [docs/ideias.md](docs/ideias.md) | Ideias para depois |

## Pastas
- `App/`: o app (SwiftUI, iOS 17).
- `Core/`: lógica pura, com testes (`swift test`).
- `Widgets/` e `Compartilhado/`: widgets e o que dividem com o app.
- `design/`: geradores do protótipo, da identidade e do som.
- `supabase/`: migrações e testes do banco (sem segredos).
- `.github/workflows/`: compilar, enviar ao TestFlight e manter o banco ativo.
- `docs/arquivo/`: documentos antigos, só para consulta.
