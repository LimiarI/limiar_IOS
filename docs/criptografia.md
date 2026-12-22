# Criptografia dos dados: auditoria e proposta (22/12/2026)

Só análise. Nada foi implementado. Baseada no código real (`DadosSync`, `Sincronia`, `ServidorItens`, `Sincronizar`, migrações 0001 a 0003, `Conta`, `Dados`) e em documentação oficial (links no fim). Onde algo vem de fora do código, está dito.

## 1. Diagnóstico da arquitetura atual
- **Aparelho:** `Dados` em UserDefaults; fila de sincronização em `Application Support/limiar-sync.json` (cópia dos itens, em claro). Os dois ficam com a proteção padrão do iOS (cifrados em repouso, liberados depois do primeiro desbloqueio). O widget só recebe início, tema e luz (`Resumo`), sem hábito nem diário. A sessão fica no Keychain (`ThisDeviceOnly`). O arquivo de Exportar usa `completeFileProtection`. Não há `print` nem log de conteúdo no app.
- **Servidor:** tabela `itens` (`user_id`, `chave`, `valor jsonb`, `apagado`, `atualizado_ms`, `dispositivo`, `recebido_em`). Leitura só do dono (RLS `auth.uid() = user_id`); escrita só por `enviar_itens` (security definer, `search_path` vazio, dono vem do login); `excluir_minha_conta` apaga `auth.users` e os itens vão em cascata. `aceites` guarda prova do aceite sem dono depois de excluir (inclui IP e navegador).
- **O servidor não processa o conteúdo:** só guarda, compara data e devolve. Por isso dá para cifrar no aparelho sem mudar a lógica do servidor.

**O que está legível no banco hoje (tudo):**
| Onde | O que se lê |
| --- | --- |
| `valor` | Texto das anotações, sentimento, lugar, pensamento e resposta; planos "se/então"; hábitos, motivos, horários, gatilhos, motivo próprio; nome, nome e telefone do contato; humor; preferências. Tudo em JSON aberto. |
| `chave` | **Nomes de hábitos** (`contagem:<hábito>`, `recaida:<hábito>\|<ms>`, `marco:<hábito>`, `boa:<dia>\|<nome>`, `alivioUsado:<dia>\|<nome>`) e **a data e hora de cada recaída, SOS e onda** (`sos:<ms>`, `onda:<ms>`). Ou seja, mesmo que só o `valor` fosse cifrado, o histórico de recaídas e o hábito continuariam visíveis. |
| Metadados | `user_id`, `atualizado_ms`, `recebido_em`, identificador do aparelho; e-mail em `auth.users`; IP e navegador em `aceites`. |

**O que já protege:** TLS no trânsito; RLS (outra conta não lê); disco do Supabase cifrado em repouso; `service_role` fora do app; testes de isolamento entre contas.

## 2. Riscos reais
Não presumo que RLS ou a cifra em repouso do Supabase barrem quem tem privilégio.
1. **Quem controla o projeto lê tudo:** dono da conta Supabase (hoje só ele, com MFA), a chave `service_role`, a senha do banco e o próprio pessoal do Supabase. Uma conta Supabase invadida ou uma chave vazada expõe todos os dados em claro. É o risco principal.
2. **Cópias do banco** (backup do Supabase, o backup diário que ainda vamos criar, dump de depuração) têm o conteúdo legível. O backup nosso será cifrado com `age`, o do Supabase não depende de nós.
3. **Quem desenvolve** (ele ou eu, ao depurar) consegue ler dados reais.
4. **Falha de RLS ou de função** (baixa, mitigada por testes): exporia conteúdo legível.
5. **Metadados e nomes de chave** revelam hábito, frequência e horários mesmo com o texto cifrado.
6. **Contexto legal:** hábitos e compulsões podem se enquadrar como dado sensível (LGPD, art. 11). Cifrar não é exigência expressa, mas pesa a favor na avaliação de risco. Confirmar com advogado.

## 3. Alternativas
**A. Segurança nativa do Supabase (como está).** Protege contra: outras contas (RLS), interceptação (TLS), roubo do disco. Não protege contra: acesso administrativo, credencial vazada, acesso interno do fornecedor, ordem judicial ao fornecedor.

**A+. A com endurecimento (sem cifra de ponta a ponta).** Passkey ou MFA forte na conta Supabase e GitHub, quase ninguém com acesso, nenhum conteúdo em logs, backup cifrado fora do repositório, arquivos locais com proteção maior, Política dizendo com franqueza o que a equipe técnica consegue ver. Reduz a chance de vazamento; não elimina o acesso de quem controla o projeto.

**B. Cifra no app, chave só no aparelho.** Protege contra todos os itens da seção 2. Custo: trocar de aparelho ou perder o aparelho perde os dados, a menos que a chave tenha recuperação.

**C. B com chave guardada por serviço do sistema e chave de recuperação.** A chave mestra (256 bits, aleatória) fica no Keychain sincronizável do iCloud (iOS) e no Block Store (Android), e existe uma chave de recuperação para os casos em que isso não basta. É o que recomendo (seção 5).

**D. Chave derivada da senha do login.** Descartada: login com Apple não tem senha, e redefinir a senha por e-mail (ou perder o e-mail) apagaria o acesso aos dados.

**E. Passkey com extensão PRF (chave derivada da passkey).** Promissora, mas hoje não resolve o nosso caso: no iOS exige iOS 18 (o app é iOS 17) e a saída só se repete entre aparelhos da mesma "família" de gerenciador de passkeys; entre iPhone e Android só com gerenciador de terceiros. Fica para reavaliar.

**F. Cifra no servidor (Supabase Vault/pgsodium).** Descartada: protege só disco e backup, a chave é do projeto e quem tem acesso administrativo consegue usar a função de decifrar; além disso o pgsodium está em fase de descontinuação.

**G. Chave guardada no servidor (custódia).** Recuperação sempre funciona, mas quem controla o servidor consegue decifrar: é o mesmo que A. Só serve se decidirmos abrir mão da proteção contra administrador.

## 4. Comparação
| | Protege de quem | Perde dados se... | Esforço de código | Manutenção |
| --- | --- | --- | --- | --- |
| A (atual) | outras contas, disco roubado | nunca | 0 | 0 |
| A+ | A + menos chance de vazar | nunca | baixo | baixa |
| B | tudo da seção 2 | perde o aparelho | médio | média |
| C | tudo da seção 2 | perde chave do sistema e a de recuperação | médio a alto | média |
| D | tudo, mas inviável com Apple | troca/perde a senha | alto | alta |
| E | tudo | perde a passkey; cruzar iOS e Android é frágil | alto | alta |
| F | só disco/backup | nunca | médio | média (descontinuação) |
| G | como A | nunca | médio | média |

Sem alternativa mágica: **proteger o conteúdo de quem controla o servidor exige que alguma chave fique só com a pessoa**, e isso sempre traz risco de perda. A escolha é onde colocar esse risco.

## 5. Recomendação
Duas etapas, na ordem:
1. **A+ já** (pouco esforço, vale com ou sem a etapa 2).
2. **C, antes de publicar na loja.** Hoje só existem contas de teste dele, então migrar agora custa quase nada; depois de usuários reais, custa bem mais. Detalhe:
   - Uma **chave mestra** aleatória de 256 bits por conta, gerada no primeiro login. Dela saem, por HKDF, uma chave de valores e uma de nomes de item.
   - **Cada item é cifrado antes de ir:** o conteúdo (`chave` e `valor` juntos, para o nome real da chave também ir cifrado) em AES-256-GCM; no banco a `chave` vira um identificador opaco (HMAC do nome) e o `valor` vira `{v, n, c}`. O aparelho que baixa decifra e vê o nome verdadeiro dentro do conteúdo. O servidor, a RLS e `enviar_itens` seguem iguais.
   - **Chave no sistema:** Keychain sincronizável do iCloud no iOS (cifrado de ponta a ponta pela Apple) e Block Store no Android.
   - **Chave de recuperação** (24 palavras), mostrada depois do primeiro uso, com lembrete leve até a pessoa guardar ou dispensar. É o que cobre iPhone para Android, perda do acesso ao iCloud e Google, e Keychain desligado.
   - **Se tudo se perder:** o app oferece "Começar de novo": apaga os dados da conta no servidor e mantém o login. Dizer isso com clareza.
   - **Não precisa** de senha extra no uso normal, QR Code nem passos técnicos.

## 6. Experiência da pessoa
- Conta nova: cria a conta, usa o app. A chave é criada e guardada sozinha. Depois do guia ou de alguns dias, um cartão discreto: "Guarde sua chave de recuperação" (ver, copiar, "Agora não", "Não mostrar mais").
- Aparelho novo do mesmo ecossistema: entra na conta, os dados voltam sozinhos (a chave chega pelo iCloud ou Google).
- Aparelho de outro ecossistema, ou sem Keychain: depois do login o app diz "Falta a chave de recuperação" e pede as 24 palavras uma vez.
- Troca de senha ou perda do e-mail: não mexe nos dados (a chave não depende do login).

## 7. Recuperação (iOS e Android)
| Situação | O que acontece |
| --- | --- |
| Troca de iPhone | iCloud Keychain traz a chave; nada a fazer. Exige iCloud Keychain ligado. |
| Troca de Android | Block Store traz a chave. A cifra de ponta a ponta dele exige Android 9 ou mais e bloqueio de tela. |
| iPhone para Android (ou o contrário) | Digita a chave de recuperação uma vez. |
| Perde o aparelho antigo | Igual a trocar de aparelho. |
| Esquece "senha de recuperação" | Não há senha para decorar. Se perdeu a chave de recuperação mas o sistema ainda tem a chave (aparelho ou iCloud/Google), dá para ver a chave de novo em Ajustes. |
| Perde o e-mail ou troca a senha | Dados intactos. |
| Perde tudo (aparelhos, iCloud/Google e a chave de recuperação) | Os dados no servidor ficam ilegíveis para todos, inclusive para nós. Saída: "Começar de novo". **Limite real, sem solução sem dar a chave ao servidor.** |

## 8. Bibliotecas
- **iOS:** CryptoKit (sistema Apple, sem dependência): AES-GCM, HKDF, HMAC. Não faz Argon2 nem PBKDF2, mas não precisamos, porque a chave de recuperação é aleatória, não uma senha.
- **Android:** `javax.crypto` (AES/GCM/NoPadding) ou Tink (Google, mantida). O ponto crítico é a **interoperabilidade**: usar o AES-GCM puro (nonce 12 bytes + texto cifrado + etiqueta de 16 bytes) e testar com os **mesmos vetores de teste** nos dois lados. Evitar o formato próprio do Tink (cabeçalho com id de chave) para não quebrar o cruzamento. Há uma ressalva do Tink: em Android 4.4 sem Google Play Services o AES-GCM não funciona direito, irrelevante para o público atual.
- **Chave do sistema:** Keychain com `kSecAttrSynchronizable` (iOS); Block Store (Android). A Google indica Restore Credentials (Credential Manager) como caminho novo para restaurar login; checar qual vale para guardar uma chave de app na hora de implementar.
- Nada de primitiva criptográfica própria. Não adicionar biblioteca de terceiros no iOS.

## 9. Plano gradual
| Onda | O quê | Pronto quando |
| --- | --- | --- |
| E0 (já) | A+: arquivos locais com proteção maior, regras de conta e acesso no Supabase e GitHub, nenhum conteúdo em log, texto honesto na Política | lista conferida por ele |
| E1 | `Core`: envelope AES-GCM, HKDF, HMAC dos nomes, vetores de teste fixos (também para o Android no futuro) | testes do Core passam no CI |
| E2 | Chave mestra, Keychain sincronizável, chave de recuperação (24 palavras), "Começar de novo"; protótipo e aprovação antes | telas aprovadas e chave criada e recuperada num teste |
| E3 | Sincronização cifra ao enviar e decifra ao baixar; item-verificador `cofre`; migração das contas de teste (reenvia cifrado e apaga os itens legíveis por função do servidor, 0004) | contas de teste só com itens cifrados no banco; outra conta continua isolada |
| E4 | Tela e cartão de chave de recuperação, entrada com a chave num aparelho sem Keychain | teste de aparelho novo |
| E5 | Android: Block Store e os mesmos vetores de teste | iPhone cifra, Android decifra |

A migração em E3 deve: nunca enviar antes de baixar (regra já existente), manter `enviar_itens` aceitando itens legados até o fim, e **excluir de vez** as linhas legíveis (não só marcar "apagado", porque as chaves antigas com o nome do hábito ficariam no banco).

## 10. Riscos, limites e decisões nossas
**O que a cifra não esconde:** existência da conta, e-mail, quantidade e tamanho dos itens, horário de cada gravação e aparelho. Dá para ver que a pessoa usa o app e com que frequência, não o que escreveu nem o hábito. Aceitável.

**Perda de dados é possível** no pior caso descrito na seção 7. Não prometer recuperação garantida.

**Backups antigos** do Supabase podem reter por um tempo dados legíveis anteriores à migração.

**Decisões dele:**
1. Cifra de ponta a ponta **padrão ligada** (recomendo, antes da loja), **opcional** ("Proteção extra", ligada por escolha) ou **nenhuma** (só A+)?
2. A chave de recuperação aparece como **lembrete** que se pode dispensar (recomendo) ou como **passo obrigatório** (mais seguro contra perda, menos fluido)?
3. Aceita o limite de "Começar de novo" como saída final?
4. Fazer isso antes de publicar, adiando o resto um pouco, ou publicar com A+ e cifrar depois (mais difícil de migrar)?

## Fontes
- Android Block Store: https://developer.android.com/identity/block-store
- Segurança do iCloud (cifra de ponta a ponta do Keychain): https://support.apple.com/102651 e https://support.apple.com/guide/security/sec0a319b35f
- Passkeys e extensão PRF: https://www.corbado.com/blog/passkeys-prf-webauthn
- Supabase pgsodium em descontinuação e Vault: https://supabase.com/docs/guides/database/extensions/pgsodium
- Tink e AES-GCM no Android antigo: https://developers.google.com/tink/issues/aes_gcm_android_19
