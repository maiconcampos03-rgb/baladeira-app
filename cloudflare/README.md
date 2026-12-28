# Backend Cloudflare — Baladeira V1.0

Este diretório será a API confiável do aplicativo, usando Cloudflare Workers + D1 no plano Free.

## Regra de custo

Não ativar Workers Paid, não cadastrar cartão e não habilitar cobrança automática. Respeitar as cotas Free. Se a Cloudflare solicitar upgrade para continuar uma operação, interromper e informar o proprietário.

## Próximos arquivos

- `wrangler.toml`: configuração do Worker e binding D1.
- `migrations/`: schema SQL versionado.
- `src/index.ts`: endpoints HTTP.
- `src/auth.ts`: validação de token Firebase.
- `src/admin.ts`: autorização do criador.
- `src/game.ts`: operações transacionais do jogo.

## Não publicar segredos

Secrets serão cadastrados diretamente no painel/CLI da Cloudflare pelo proprietário. Nunca commitar tokens, service account, credenciais Google ou chave privada.
