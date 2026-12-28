# Configuração Firebase — Baladeira V1.0

## Estado confirmado
- Projeto Firebase **Baladeira V1** criado pelo proprietário.
- Cloud Firestore criado na edição **Standard**, banco **(default)**, região **São Paulo (southamerica-east1)**.
- Firestore iniciado em **modo de produção**.
- Backups programados não ativados; não foi solicitado upgrade para o plano Blaze.
- Aplicativo Android registrado no projeto Firebase.
- Identificador Android utilizado: `br.com.chamanobadoque.baladeira`.
- Apelido do app no console: `Baladeira V1`.
- Arquivo de configuração `google-services.json` baixado pelo proprietário; ainda precisa ser disponibilizado para a integração Flutter local, sem publicá-lo no GitHub.

## Próximas etapas no console
1. Habilitar Firebase Authentication e o provedor Google.
2. Configurar as regras do Firestore a partir do arquivo versionado `firestore.rules`, depois de revisar e validar as regras.
3. Configurar Cloud Functions para operações sensíveis. Verificar requisitos de faturamento antes de qualquer ativação do plano Blaze.
4. Habilitar Storage somente quando houver necessidade de fotos.

## Integração Flutter planejada
- Adicionar dependências oficiais `firebase_core`, `firebase_auth`, `cloud_firestore` e `google_sign_in` em versões compatíveis no momento da implementação.
- Gerar configuração de plataforma com FlutterFire CLI no ambiente de desenvolvimento.
- Inicializar Firebase no bootstrap do app.
- Implementar autenticação Google e criação de perfil no primeiro login.
- Implementar regras Firestore e Cloud Functions; nunca confiar em saldo ou permissões informadas pelo cliente.

## Não colocar no GitHub
- Arquivos `google-services.json` e `GoogleService-Info.plist`.
- Chaves privadas, tokens, senhas, service account JSON ou credenciais.
- Arquivos locais de configuração com segredos.

## Limitação operacional
O ChatGPT pode preparar e versionar o código no GitHub, mas não tem acesso direto à conta Google/Firebase do proprietário nesta conversa. Ações dentro do Console que exigem a sessão do proprietário precisam ser realizadas por ele. Nunca solicitar senha, código de verificação ou chave privada.
