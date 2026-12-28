# Login Google — preparação da impressão digital SHA-1

## Situação
O provedor Google ainda não deve ser ativado no Firebase: o Console solicita a impressão digital SHA-1 do certificado Android.

O aplicativo é Flutter e o repositório ainda precisa de um ambiente Android de build validado. Não inventar nem reutilizar uma SHA-1 de outro aplicativo.

## Plano técnico
1. Gerar/validar a estrutura Android do projeto Flutter.
2. Usar o Gradle `signingReport` no ambiente de build para obter a SHA-1 do certificado de debug.
3. Cadastrar essa SHA-1 em Firebase Console > Configurações do projeto > Seus apps > app Android > Impressões digitais SHA.
4. Ativar o provedor Google em Authentication > Método de login e salvar.
5. Antes de distribuir a versão de produção, cadastrar também a SHA-1 do certificado de assinatura de release usado na distribuição (por exemplo, Play App Signing, se aplicável).

## Segurança
- SHA-1 é uma impressão digital pública do certificado; não é senha nem chave privada.
- Nunca enviar ou versionar keystores privados, senhas de keystore, service account JSON ou tokens.
- O arquivo `google-services.json` é configuração do cliente Firebase, mas deve ser mantido fora do Git público conforme o `.gitignore` deste projeto.
- Não ativar o provedor Google até cadastrar a impressão digital correta e confirmar a configuração.

## Limitação atual
Ainda não há uma SHA-1 verificada para este aplicativo. Ela será obtida pelo processo de build do próprio projeto, não estimada manualmente.
