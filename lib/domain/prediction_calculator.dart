/// Regras matemáticas do palpite virtual.
///
/// Esta classe calcula valores para apresentação e testes. Ela NÃO autoriza
/// palpites nem altera saldos. A validação definitiva, gravação e liquidação
/// devem ser executadas no servidor em uma operação atômica e idempotente.
class PredictionCalculator {
  const PredictionCalculator._();

  static const double maxStakeFraction = 0.30;
  static const double bonusFundFraction = 0.20;

  static double maximumStake(double availableBalance) {
    if (!availableBalance.isFinite || availableBalance < 0) {
      throw ArgumentError.value(
        availableBalance,
        'availableBalance',
        'O saldo deve ser finito e não negativo.',
      );
    }
    return availableBalance * maxStakeFraction;
  }

  static PredictionSettlement settleWin({
    required double stake,
    required double frozenOdds,
  }) {
    _validateStake(stake);
    if (!frozenOdds.isFinite || frozenOdds <= 1.0) {
      throw ArgumentError.value(
        frozenOdds,
        'frozenOdds',
        'A cota decimal deve ser finita e maior que 1.',
      );
    }

    final grossProfit = stake * (frozenOdds - 1.0);
    final fundContribution = grossProfit * bonusFundFraction;
    final netProfit = grossProfit - fundContribution;

    return PredictionSettlement(
      stake: stake,
      grossProfit: grossProfit,
      fundContribution: fundContribution,
      netProfit: netProfit,
      totalReturn: stake + netProfit,
      refunded: false,
    );
  }

  static PredictionSettlement refund({required double stake}) {
    _validateStake(stake);
    return PredictionSettlement(
      stake: stake,
      grossProfit: 0,
      fundContribution: 0,
      netProfit: 0,
      totalReturn: stake,
      refunded: true,
    );
  }

  static void _validateStake(double stake) {
    if (!stake.isFinite || stake <= 0) {
      throw ArgumentError.value(
        stake,
        'stake',
        'O palpite deve ser finito e maior que zero.',
      );
    }
  }
}

class PredictionSettlement {
  final double stake;
  final double grossProfit;
  final double fundContribution;
  final double netProfit;
  final double totalReturn;
  final bool refunded;

  const PredictionSettlement({
    required this.stake,
    required this.grossProfit,
    required this.fundContribution,
    required this.netProfit,
    required this.totalReturn,
    required this.refunded,
  });
}
