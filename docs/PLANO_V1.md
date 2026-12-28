# Baladeira V1.0 — Plano de implementação

## Produto
Aplicativo Android recreativo para o esporte de baladeira (estilingue), com palpites usando pontos estritamente virtuais. Não haverá compra, depósito, saque, conversão em dinheiro ou prêmio de valor real.

## Escopo funcional
1. Login com Google e criação de perfil público.
2. Cadastro e consulta de jogadores.
3. Criação e acompanhamento de confrontos.
4. Palpites com pontos virtuais.
5. Rating dos jogadores baseado em Elo.
6. Resultados, histórico e rankings.
7. Área do criador/moderador, configurações e auditoria.

## Regras aprovadas
- Rating inicial de cada jogador: 1000.
- Primeiro confronto sem histórico: probabilidades 50% / 50%.
- Cada usuário começa com 1000 pontos virtuais.
- Um palpite por usuário por confronto.
- Valor máximo do palpite: 30% do saldo disponível no instante da confirmação.
- A cota é congelada quando o palpite é confirmado.
- Retenção do fundo: 20% apenas do lucro positivo, nunca da aposta.
- Empate não resolvido ou confronto anulado: reembolso integral, sem alteração de rating.
- Resultados confirmados geram liquidação, atualização de rating, estatísticas e registros de auditoria.
- Correções de resultado exigem motivo e trilha de auditoria.
- Valores, apostas, liquidação, rating e permissões administrativas devem ser validados pelo servidor.

## Arquitetura proposta
- Flutter para o aplicativo.
- Firebase Authentication (Google).
- Cloud Firestore.
- Cloudflare Workers (Free) para regras de negócio e operações virtuais.
- Cloudflare D1 (Free) como banco transacional.
- Firebase Cloud Functions/Blaze: não utilizar.
- Storage de imagens ficará fora do escopo inicial; não adicionar serviço que possa gerar cobrança.

Princípio de segurança: o cliente solicita; o servidor valida e decide. O cliente nunca pode editar diretamente saldos, apostas, liquidações, rating ou papel de administrador.

## Fases
1. Preparação do repositório e ambiente Flutter.
2. Esqueleto navegável e identidade visual.
3. Autenticação e perfil.
4. Jogadores e confrontos.
5. Implantar API Cloudflare Workers + banco D1 no plano Free, sem cartão ou upgrade.
6. Palpites e carteira virtual com operações SQL atômicas/idempotentes.
7. Resultados, rating Elo, fundo e auditoria.
8. Rankings, histórico e painel administrativo.
9. Testes, regras de segurança e preparação de distribuição.

## Estado
O repositório ainda não contém o código do aplicativo. Esta documentação registra o escopo e as regras para orientar a implementação incremental.
