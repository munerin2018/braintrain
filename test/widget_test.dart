// 開始画面が表示されることを確認する簡単なテストです。

import 'package:flutter_test/flutter_test.dart';

import 'package:braintrain/main.dart';

void main() {
  testWidgets('開始画面にStartボタンが出る', (WidgetTester tester) async {
    await tester.pumpWidget(const BrainTrainApp());
    await tester.pump();

    expect(find.text('Start Game'), findsOneWidget);
    expect(find.text('🧠 脳トレゲーム'), findsOneWidget);
  });
}
