// =============================================================
// logic.dart
// 脳トレの「問題生成」と「採点」だけを集めた純粋ロジック。
// 画面には触れないので、自動テストもしやすくなっています。
// =============================================================

import 'dart:math';

// 進行状態
enum GameState { ready, playing, finished }

const int timeLimitSec = 60;

// 1問
//   prompt  … 問題文（例: "7 + 5 = ?"）
//   answer  … 正解の数
//   choices … 4つの選択肢（正解を含む・シャッフル済み）
class Question {
  final String prompt;
  final int answer;
  final List<int> choices;
  const Question(this.prompt, this.answer, this.choices);
}

// 問題を1つ作る（種類はランダム）
Question generateQuestion(Random rng) {
  return rng.nextBool() ? _arithmetic(rng) : _missing(rng);
}

// 四則計算（＋ − ×）
Question _arithmetic(Random rng) {
  final ops = ['+', '-', '×'];
  final op = ops[rng.nextInt(ops.length)];
  int a = 1 + rng.nextInt(20);
  int b = 1 + rng.nextInt(20);
  int answer;
  switch (op) {
    case '+':
      answer = a + b;
      break;
    case '-':
      if (b > a) {
        final t = a;
        a = b;
        b = t;
      } // マイナスにならないよう大小を入れ替え
      answer = a - b;
      break;
    default: // ×
      a = 1 + rng.nextInt(9);
      b = 1 + rng.nextInt(9);
      answer = a * b;
  }
  return Question('$a $op $b = ?', answer, _choices(answer, rng));
}

// 虫食い算（□ + b = c の □ を答える）
Question _missing(Random rng) {
  final a = 1 + rng.nextInt(20);
  final b = 1 + rng.nextInt(20);
  final c = a + b;
  // a を隠す
  return Question('□ + $b = $c　□は？', a, _choices(a, rng));
}

// 正解＋近い数の選択肢を4つ作る（重複なし・シャッフル）
List<int> _choices(int answer, Random rng) {
  final set = <int>{answer};
  while (set.length < 4) {
    final delta = rng.nextInt(11) - 5; // -5〜+5
    final v = answer + delta;
    if (delta != 0 && v >= 0) set.add(v);
  }
  final list = set.toList()..shuffle(rng);
  return list;
}

// 採点
bool isCorrect(Question q, int choice) => choice == q.answer;

// 正答率（%）。回答0なら0。
int accuracyPercent(int correct, int total) {
  if (total == 0) return 0;
  return (correct * 100 / total).round();
}
