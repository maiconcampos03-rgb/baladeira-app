import 'package:baladeira_app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('exibe o resumo inicial e o aviso de pontos virtuais', (
    tester,
  ) async {
    await tester.pumpWidget(const BaladeiraApp(firebaseReady: false));

    expect(find.text('BALADEIRA'), findsOneWidget);
    expect(find.text('Seu resumo'), findsOneWidget);

    final disclaimer = find.textContaining(
      'O Baladeira usa apenas pontos fictícios.',
    );
    await tester.scrollUntilVisible(
      disclaimer,
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(disclaimer, findsOneWidget);
  });

  testWidgets('permite navegar pelas quatro áreas principais', (tester) async {
    await tester.pumpWidget(const BaladeiraApp(firebaseReady: false));

    await tester.tap(find.text('Confrontos').first);
    await tester.pumpAndSettle();
    expect(find.text('Todos os confrontos'), findsOneWidget);

    await tester.tap(find.text('Ranking').first);
    await tester.pumpAndSettle();
    expect(find.text('RANKING DE JOGADORES'), findsOneWidget);

    await tester.tap(find.text('Perfil').first);
    await tester.pumpAndSettle();
    expect(find.text('Entrar com Google'), findsOneWidget);

    await tester.tap(find.text('Início').first);
    await tester.pumpAndSettle();
    expect(find.text('Seu resumo'), findsOneWidget);
  });
}
