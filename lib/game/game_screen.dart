// =============================================================
// game_screen.dart
// 脳トレゲームの本体（画面と進行）。
//   ・計算／虫食い算をランダム出題、4択で回答
//   ・60秒の制限時間で、正解数と正答率を記録
// 問題生成・採点は logic.dart に分けています。
// =============================================================

import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import 'logic.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final Random _random = Random();

  GameState _state = GameState.ready;
  Question? _q;
  int _correct = 0;
  int _total = 0;
  int _remaining = timeLimitSec;
  Timer? _timer;
  String _feedback = ''; // ○/× の一時表示

  void _start() {
    _timer?.cancel();
    setState(() {
      _correct = 0;
      _total = 0;
      _remaining = timeLimitSec;
      _feedback = '';
      _state = GameState.playing;
      _q = generateQuestion(_random);
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() {
        _remaining--;
        if (_remaining <= 0) {
          _remaining = 0;
          _state = GameState.finished;
          _timer?.cancel();
        }
      });
    });
  }

  void _answer(int choice) {
    if (_state != GameState.playing || _q == null) return;
    final ok = isCorrect(_q!, choice);
    setState(() {
      _total++;
      if (ok) _correct++;
      _feedback = ok ? '⭕ 正解！' : '❌ 不正解（正解 ${_q!.answer}）';
      _q = generateQuestion(_random); // すぐ次の問題
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF13294B),
      body: SafeArea(
        child: Center(
          child: _state == GameState.playing ? _buildPlay() : _buildOverlay(),
        ),
      ),
    );
  }

  Widget _buildPlay() {
    final q = _q!;
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // HUD
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('正解 $_correct / $_total',
                  style: const TextStyle(color: Colors.white, fontSize: 16)),
              Text('残り $_remaining 秒',
                  style: const TextStyle(color: Colors.amber, fontSize: 18)),
            ],
          ),
          const SizedBox(height: 8),
          if (_feedback.isNotEmpty)
            Text(_feedback,
                style: const TextStyle(color: Colors.white70, fontSize: 14)),
          const SizedBox(height: 24),
          // 問題
          Text(q.prompt,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 36,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 28),
          // 4択（2×2）
          GridView.count(
            shrinkWrap: true,
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 2.2,
            children: [
              for (final c in q.choices)
                ElevatedButton(
                  onPressed: () => _answer(c),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber,
                    foregroundColor: Colors.black,
                    textStyle: const TextStyle(
                        fontSize: 26, fontWeight: FontWeight.bold),
                  ),
                  child: Text('$c'),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOverlay() {
    final finished = _state == GameState.finished;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(finished ? '⏰ 終了！' : '🧠 脳トレゲーム',
            style: const TextStyle(
                color: Colors.white, fontSize: 30, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        if (finished)
          Text(
            '正解 $_correct 問 / $_total 問　正答率 ${accuracyPercent(_correct, _total)}%',
            style: const TextStyle(color: Colors.white70, fontSize: 16),
          )
        else
          const Text('60秒で何問解けるかな？\n計算・虫食い算が出ます',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70, fontSize: 16)),
        const SizedBox(height: 24),
        ElevatedButton(
          onPressed: _start,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.amber,
            foregroundColor: Colors.black,
            padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 14),
            textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          child: Text(finished ? 'もう一度' : 'Start Game'),
        ),
      ],
    );
  }
}
