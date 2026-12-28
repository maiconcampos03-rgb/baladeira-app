# Baladeira V1.0

Aplicativo Android recreativo para o esporte de baladeira (estilingue), com palpites feitos exclusivamente com pontos virtuais.

## Regras essenciais
- Sem compra, depósito, saque, conversão em dinheiro ou prêmio de valor real.
- Cada jogador começa com rating 1000; confronto sem histórico começa em 50/50.
- Cada usuário começa com 1000 pontos virtuais.
- Um palpite por usuário por confronto; limite de 30% do saldo disponível.
- Cota congelada na confirmação do palpite.
- Fundo virtual recebe 20% apenas do lucro positivo.
- Empate não resolvido ou confronto anulado: reembolso integral.
- Operações sensíveis devem ser validadas e registradas no servidor.

## Tecnologia planejada
- Flutter (Android)
- Firebase Authentication com Google
- Cloud Firestore
- Cloud Functions
- Firebase Storage

## Segurança
O aplicativo cliente solicita operações; o servidor valida e decide. Saldos, palpites, liquidação, rating e permissões administrativas não podem ser alterados diretamente pelo cliente.

## Próximas etapas
1. Completar a base Flutter e validar compilação.
2. Configurar o projeto Firebase e autenticação Google.
3. Implementar jogadores e confrontos.
4. Implementar palpites e carteira virtual com transações atômicas.
5. Implementar resultados, rating, fundo, rankings e auditoria.
6. Testar regras de segurança antes de qualquer distribuição.
