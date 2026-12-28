import 'package:flutter_test/flutter_test.dart';
import 'package:baladeira_app/services/rating_service.dart';

void main() {
  group('RatingService', () {
    test('confronto entre ratings iguais começa com 50% para cada lado', () {
      expect(RatingService.expectedProbability(1000, 1000), closeTo(0.5, 0.000001));
    });

    test('jogador com rating maior tem probabilidade maior', () {
      expect(RatingService.expectedProbability(1200, 1000), greaterThan(0.5));
      expect(RatingService.expectedProbability(1000, 1200), lessThan(0.5));
    });

    test('vitória aumenta rating', () {
      final updated = RatingService.updateRating(
        currentRating: 1000,
        opponentRating: 1000,
        actualResult: 1,
      );
      expect(updated, closeTo(1016, 0.000001));
    });

    test('derrota reduz rating', () {
      final updated = RatingService.updateRating(
        currentRating: 1000,
        opponentRating: 1000,
        actualResult: 0,
      );
      expect(updated, closeTo(984, 0.000001));
    });

    test('empate mantém rating quando os ratings são iguais', () {
      final updated = RatingService.updateRating(
        currentRating: 1000,
        opponentRating: 1000,
        actualResult: 0.5,
      );
      expect(updated, closeTo(1000, 0.000001));
    });

    test('rejeita resultado fora do intervalo permitido', () {
      expect(
        () => RatingService.updateRating(
          currentRating: 1000,
          opponentRating: 1000,
          actualResult: 1.5,
        ),
        throwsArgumentError,
      );
    });

    test('rejeita fator K não positivo', () {
      expect(
        () => RatingService.updateRating(
          currentRating: 1000,
          opponentRating: 1000,
          actualResult: 1,
          k: 0,
        ),
        throwsArgumentError,
      );
    });
  });
}
