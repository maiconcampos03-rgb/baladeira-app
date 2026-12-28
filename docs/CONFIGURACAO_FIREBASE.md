# Configuração Firebase — Baladeira V1.0

## O que será necessário criar no console
1. Projeto Firebase com nome sugerido `baladeira-app`.
2. Aplicativo Android registrado no mesmo projeto.
3. Identificador Android sugerido: `br.com.chamanobadoque.baladeira` (confirmar antes do registro; depois de publicado não deve ser alterado).
4. Habilitar Authentication e o provedor Google.
5. Criar Cloud Firestore em modo produção.
6. Habilitar Storage somente quando houver necessidade de fotos.
7. Configurar Cloud Functions para as operações sensíveis.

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

## Bloqueio atual
A configuração real depende de alguém com acesso à conta Google do proprietário para criar o projeto no Firebase Console, registrar o identificador Android e aceitar os termos aplicáveis. O ChatGPT não tem acesso à conta Google nem deve solicitar senha, código de verificação ou credenciais privadas.

## Próxima ação do proprietário
Quando solicitado, abrir https://console.firebase.google.com/ com a própria conta Google e criar o projeto. Não enviar senha nem códigos de autenticação no chat.
