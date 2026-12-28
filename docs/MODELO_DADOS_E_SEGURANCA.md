# Regras de dados e segurança — Baladeira V1.0

Este documento define a estrutura inicial proposta. Os nomes e campos são uma referência de implementação; a aplicação só deve entrar em produção depois que regras, índices e funções do servidor forem testados no Firebase Emulator.

## Coleções

### users/{uid}
- uid: string (igual ao Firebase Auth UID)
- email: string
- displayName: string
- photoUrl: string opcional
- availablePoints: number (servidor)
- createdAt: timestamp (servidor)
- role: "user" | "admin" (somente servidor)

### players/{playerId}
- displayName: string
- photoUrl: string opcional
- rating: number (servidor; inicial 1000)
- matchesPlayed: integer (servidor)
- wins: integer (servidor)
- losses: integer (servidor)
- draws: integer (servidor)
- active: boolean (admin/servidor)

### matches/{matchId}
- playerAId, playerBId: string
- status: "scheduled" | "predictions_open" | "predictions_closed" | "in_progress" | "finished" | "canceled"
- scheduledAt: timestamp
- createdAt: timestamp
- createdBy: uid
- result: "A" | "B" | "no_result" | null (servidor/admin autorizado)
- resultConfirmedAt: timestamp opcional

### predictions/{predictionId}
- userId, matchId: string
- selection: "A" | "B"
- stake: number
- frozenProbability: number
- frozenOdds: number
- status: "pending" | "won" | "lost" | "refunded"
- createdAt: timestamp
- settledAt: timestamp opcional

### point_transactions/{transactionId}
- userId: string
- type: "initial_credit" | "stake_debit" | "prize_credit" | "refund" | "admin_adjustment"
- amount: number
- balanceAfter: number
- referenceId: string
- createdAt: timestamp
- reason: string opcional

### rating_history/{entryId}
- playerId, matchId: string
- previousRating, newRating, delta: number
- createdAt: timestamp
- reason: string opcional

### bonus_fund/{fundId}
- name, description: string
- active: boolean
- retentionRate: number (padrão 0.20)
- accumulatedPoints: number (servidor)
- updatedAt: timestamp

### bonus_fund_transactions/{entryId}
- matchId, predictionId, userId: string
- amount: number
- createdAt: timestamp

### audit_logs/{entryId}
- actorUid: string
- action: string
- entityType, entityId: string
- before, after: map opcional
- reason: string
- createdAt: timestamp

## Regras obrigatórias de segurança

1. Cliente não escreve diretamente em saldos, previsões, liquidações, rating, papéis ou auditoria.
2. Usuário lê apenas dados próprios sensíveis; dados públicos de jogadores e confrontos podem ser lidos por usuários autenticados.
3. Ações de moderador são verificadas no servidor por custom claim, nunca por campo editável do cliente.
4. Criar palpite deve validar no servidor: autenticação, confronto aberto, um palpite por usuário/confronto, saldo suficiente, limite de 30%, seleção válida e cota congelada.
5. Débito, registro do palpite e transação de pontos precisam ser atômicos/idempotentes.
6. Confirmar resultado deve validar permissão, estado e resultado; atualizar rating, estatísticas, previsões, saldo e fundo sem duplicar efeitos.
7. Correção de resultado exige motivo, valores anteriores/novos, autor e data, com recálculo rastreável.
8. Valores monetários não existem no produto. Pontos não podem ser comprados, sacados, convertidos ou trocados por bens/serviços.

## Importante
As regras Firestore atuais são conservadoras e bloqueiam gravações do cliente. Isso é intencional até as Cloud Functions e regras finais serem implementadas e testadas. Não abrir permissões genéricas para facilitar o desenvolvimento.
