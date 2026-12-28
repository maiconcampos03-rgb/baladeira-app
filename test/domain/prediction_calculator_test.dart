import 'package:flutter_test/flutter_test.dart';
import 'package:baladeira_app/domain/prediction_calculator.dart';

void main() {
  group('PredictionCalculator', () {
    test('limite é 30% do saldo disponível', () {
      expect(PredictionCalculator.maximumStake(1000), closeTo(300, 0.000001));
      expect(PredictionCalculator.maximumStake(700), closeTo(210, 0.000001));
    });

    test('liquidação vencedora retém 20% somente do lucro', () {
      final result = PredictionCalculator.settleWin(stake: 100, frozenOdds: 1.43);
      expect(result.grossProfit, closeTo(43, 0.000001));
      expect(result.fundContribution, closeTo(8.6, 0.000001));
      expect(result.netProfit, closeTo(34.4, 0.000001));
      expect(result.totalReturn, closeTo(134.4, 0.000001));
      expect(result.refunded, isFalse);
    });

    test('reembolso devolve somente o valor apostado', () {
      final result = PredictionCalculator.refund(stake: 100);
      expect(result.totalReturn, 100);
      expect(result.grossProfit, 0);
      expect(result.fundContribution, 0);
      expect(result.refunded, isTrue);
    });

    test('rejeita saldo negativo', () {
      expect(() => PredictionCalculator.maximumStake(-1), throwsArgumentError);
    });

    test('rejeita palpite zero ou negativo', () {
      expect(() => PredictionCalculator.refund(stake: 0), throwsArgumentError);
      expect(() => PredictionCalculator.refund(stake: -5), throwsArgumentError);
    });

    test('rejeita cota menor ou igual a um', () {
      expect(
        () => PredictionCalculator.settleWin(stake: 10, frozenOdds: 1),
        throwsArgumentError,
      );
    });
  });
}
