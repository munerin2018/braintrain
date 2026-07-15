// 問題生成・採点（logic.dart）の自動テストです。

import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:braintrain/game/logic.dart';

void main() {
  group('問題生成', () {
    test('選択肢は4つ・重複なし・正解を含む', () {
      final rng = Random(1);
      for (int i = 0; i < 50; i++) {
        final q = generateQuestion(rng);
        expect(q.choices.length, 4);
        expect(q.choices.toSet().length, 4); // 重複なし
        expect(q.choices.contains(q.answer), isTrue);
      }
    });
    test('選択肢に負の数は出ない', () {
      final rng = Random(2);
      for (int i = 0; i < 50; i++) {
        final q = generateQuestion(rng);
        expect(q.choices.every((c) => c >= 0), isTrue);
      }
    });
  });

  group('採点', () {
    test('正解判定', () {
      const q = Question('1 + 1 = ?', 2, [1, 2, 3, 4]);
      expect(isCorrect(q, 2), isTrue);
      expect(isCorrect(q, 3), isFalse);
    });
  });

  group('正答率', () {
    test('割合（四捨五入）', () {
      expect(accuracyPercent(3, 4), 75);
      expect(accuracyPercent(0, 0), 0);
    });
  });
}
