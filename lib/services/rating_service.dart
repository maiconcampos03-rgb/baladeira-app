import 'dart:math' as math;

/// Cálculos Elo para o rating dos jogadores.
///
/// O resultado real deve ser 1.0 para vitória, 0.5 para empate
/// e 0.0 para derrota. A persistência e a confirmação do resultado
/// devem ocorrer no servidor, nunca diretamente pelo aplicativo cliente.
class RatingService {
  const RatingService._();

  static double expectedProbability(double ratingA, double ratingB) {
    if (!ratingA.isFinite || !ratingA.isFinite || !ratingB.isFinite) {
      throw ArgumentError('Os ratings devem ser números finitos.');
    }
    final exponent = (ratingB - ratingA) / 400.0;
    return 1.0 / (1.0 + math.pow(10.0, exponent).toDouble());
  }

  static double updateRating({
    required double currentRating,
    required double opponentRating,
    required double actualResult,
    double k = 32.0,
  }) {
    if (actualResult != 0.0 &&
        actualResult != 0.5 &&
        actualResult != 1.0) {
      throw ArgumentError.value(
        actualResult,
        'actualResult',
        'Use 0.0, 0.5 ou 1.0.',
      );
    }
    if (!k.isFinite || k <= 0.0) {
      throw ArgumentError.value(k, 'k', 'O fator K deve ser positivo e finito.');
    }

    final expected = expectedProbability(currentRating, opponentRating);
    return currentRating + k * (actualResult - expected);
  }
}
