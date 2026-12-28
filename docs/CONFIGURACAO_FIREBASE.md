# Configuração Firebase — Baladeira V1.0

## Estado confirmado
- Projeto Firebase **Baladeira V1** criado pelo proprietário.
- Cloud Firestore criado na edição **Standard**, banco **(default)**, região **São Paulo (southamerica-east1)**.
- Firestore iniciado em **modo de produção**.
- Backups programados não ativados; não foi solicitado upgrade para o plano Blaze.

## Próximas etapas no console
1. Registrar o aplicativo Android no projeto Firebase.
2. Usar o identificador Android planejado: `br.com.chamanobadoque.baladeira`. Confirmar esse identificador antes de registrar; não alterá-lo depois.
3. Habilitar Firebase Authentication e o provedor Google.
4. Configurar as regras do Firestore a partir do arquivo versionado `firestore.rules`, depois de revisar e validar as regras.
5. Configurar Cloud Functions para operações sensíveis. Verificar requisitos de faturamento antes de qualquer ativação do plano Blaze.
6. Habilitar Storage somente quando houver necessidade de fotos.

## Não colocar no GitHub
- Arquivos `google-services.json` e `GoogleService-Info.plist`.
- Chaves privadas, tokens, senhas, service account JSON ou credenciais.
- Arquivos locais de configuração com segredos.

## Integração Flutter planejada
- Adicionar dependências oficiais `firebase_core`, `firebase_auth`, `cloud_firestore` e `google_sign_in` em versões compatíveis no momento da implementação.
- Gerar configuração de plataforma com FlutterFire CLI no ambiente de desenvolvimento.
- Inicializar Firebase no bootstrap do app.
- Implementar autenticação Google e criação de perfil no primeiro login.
- Implementar regras Firestore e Cloud Functions; nunca confiar em saldo ou permissões informadas pelo cliente.

## Limitação operacional
O ChatGPT pode preparar e versionar o código no GitHub, mas não tem acesso direto à conta Google/Firebase do proprietário nesta conversa. Ações dentro do Console que exigem a sessão do proprietário precisam ser realizadas por ele. Nunca solicitar senha, código de verificação ou chave privada.

## Próxima ação do proprietário
Registrar o app Android no Firebase usando o identificador planejado acima. Não enviar senha nem códigos de autenticação no chat.
