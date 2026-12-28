# Acesso exclusivo do criador — Baladeira V1.0

## Requisito obrigatório

O criador do aplicativo possui uma área administrativa exclusiva, diferente da experiência dos jogadores. Entrar com Google identifica a conta, mas **não concede automaticamente privilégios administrativos**.

O acesso administrativo deve ser autorizado no servidor. Jogadores comuns nunca podem liberar o próprio acesso, alterar o próprio papel ou chamar operações administrativas.

## Modelo de segurança aprovado

1. **Identidade:** Firebase Authentication autentica o usuário por Google.
2. **Vínculo do criador:** o UID Firebase da conta do criador é cadastrado por um processo confiável, fora do aplicativo público.
3. **Credencial adicional do criador:** se houver uma chave/senha exclusiva para abrir a área do criador, ela será verificada somente por um endpoint de servidor protegido. O segredo fica em armazenamento de segredos do servidor, nunca no Flutter, Firestore público, repositório, APK ou logs.
4. **Autorização:** depois de validar a identidade e a credencial adicional, o servidor concede uma custom claim Firebase, por exemplo `admin: true`, apenas ao UID autorizado.
5. **Verificação:** o aplicativo consulta o token autenticado e mostra a área administrativa somente quando a claim válida estiver presente. O servidor também valida a claim em toda operação privilegiada.
6. **Revogação:** o criador pode revogar o acesso; o servidor remove a claim e registra a ação em auditoria.

## Fluxo de primeiro provisionamento

- O criador autentica-se com Google na conta escolhida.
- O UID é obtido no Firebase Authentication.
- A associação inicial entre UID e criador é feita por procedimento administrativo confiável, nunca por um botão público de “virar administrador”.
- A credencial adicional é configurada diretamente no ambiente seguro do backend; não deve ser enviada ao ChatGPT nem digitada em uma tela que apenas compare um valor embutido no aplicativo.
- Após a implantação do backend, o criador conclui a ativação por uma tela de acesso administrativo que solicita a credencial adicional e recebe do servidor apenas o resultado da autorização.

## Proteções obrigatórias

- Não usar `role: 'admin'` em documento editável pelo cliente como prova de autorização.
- Não colocar chave mestra, senha fixa ou segredo em código Dart, variáveis compiladas no APK, Remote Config ou repositório Git.
- Não registrar credenciais, tokens completos ou códigos de recuperação em logs.
- Aplicar limitação de tentativas e auditoria na validação da credencial adicional.
- Exigir autenticação recente para ações de alto impacto, quando aplicável.
- Todas as alterações de saldo, rating, confrontos, palpites, resultados, fundo de bônus e usuários devem ser validadas por backend e registradas em auditoria.

## Estado de implementação em 28/12/2026

- As regras Firestore já reconhecem a custom claim `request.auth.token.admin == true`.
- O cliente ainda não possui tela de acesso do criador.
- A custom claim ainda não foi provisionada para nenhuma conta.
- O endpoint seguro para validar a credencial adicional ainda não foi implementado.
- Portanto, o acesso exclusivo está **definido como requisito e parcialmente preparado nas regras**, mas ainda não está funcional.

## Dependências e custo

A validação de credencial e a concessão/revogação de custom claims exigem backend confiável com Firebase Admin SDK (por exemplo, Cloud Functions ou serviço próprio). Antes de ativar Cloud Functions, verificar o plano e os requisitos de faturamento do Firebase. Não ativar Blaze nem criar cobrança sem autorização expressa do proprietário.
