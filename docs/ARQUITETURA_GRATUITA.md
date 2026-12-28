# Arquitetura sem cobranças — Baladeira V1.0

## Decisão do proprietário

O projeto não pode ativar Firebase Blaze nem qualquer plano pago. Não cadastrar cartão, não habilitar faturamento e não permitir serviços com cobrança automática. Se uma cota gratuita for atingida, a operação deve falhar de forma segura e aguardar a renovação da cota, sem migrar automaticamente para plano pago.

## Arquitetura escolhida para a próxima fase

- Aplicativo: Flutter para Android.
- Identidade: Firebase Authentication com Google, mantendo o fluxo já iniciado.
- API confiável: Cloudflare Workers no plano Free.
- Banco de dados: Cloudflare D1 no plano Free.
- Configuração: variáveis e secrets do Worker, nunca no aplicativo nem no Git.
- Firebase Cloud Functions e Firebase Blaze: não utilizar.

A API Cloudflare validará os tokens de identidade do Firebase Authentication antes de aceitar qualquer operação. A validação deve verificar assinatura, emissor, audiência/projeto, expiração e UID. Não confiar em UID, email, saldo ou papel administrativo enviados pelo cliente.

## Limites e comportamento

Os limites gratuitos publicados pela Cloudflare incluem 100.000 requisições de Worker por dia, 5 milhões de linhas lidas por dia e 100.000 linhas escritas por dia no D1, com armazenamento gratuito limitado. Os limites podem mudar; revisar a página oficial antes de publicar e monitorar uso.

Quando a cota gratuita acabar:
- não executar operação parcialmente;
- não permitir saldo negativo ou liquidação duplicada;
- não aceitar novas apostas se não for possível confirmar atomicamente;
- exibir mensagem de indisponibilidade temporária;
- nunca tentar habilitar cobrança ou atualizar para plano pago automaticamente.

## Segurança do jogo

Toda operação sensível será executada pela API com transação SQL e idempotência:
- criar e atualizar confrontos;
- confirmar resultado;
- aceitar palpites, validar saldo e teto de 30%;
- liquidar vencedores, perdedores e reembolsos;
- calcular rating Elo;
- calcular retenção de 20% somente sobre lucro positivo;
- registrar transações e auditoria;
- administrar jogadores e fundo de bônus.

O cliente não poderá gravar diretamente em tabelas de saldo, palpites, resultados, rating, fundo ou permissões.

## Acesso exclusivo do criador

- Login Google autentica a identidade.
- A API mantém uma autorização administrativa associada ao UID previamente provisionado do criador.
- Uma credencial adicional do criador, se utilizada, será verificada exclusivamente no servidor por secret protegido, com limite de tentativas e auditoria.
- O segredo não será incluído no APK, no código Flutter, no D1 em texto aberto, no GitHub ou em mensagens do ChatGPT.
- O Worker verificará a autorização em cada operação administrativa.
- Nenhum usuário poderá tornar-se administrador editando o próprio perfil.

## Contas e configuração

A infraestrutura ainda não foi implantada. Para publicar a API e criar o banco D1, o proprietário precisará autorizar/conectar uma conta Cloudflare gratuita. Não compartilhar senha, códigos de autenticação ou chaves privadas no chat.

## Aviso

Plano gratuito não é promessa de disponibilidade permanente nem de custo zero ilimitado. O projeto será configurado para usar somente recursos Free e falhar fechado quando houver limites ou indisponibilidade. Não lançar para uso real antes de testar autenticação, autorização, transações concorrentes, backup/exportação e recuperação.
