## 完了

* Flutter（Web）プロジェクトの初期化（パッケージ名 `braintrain`）
* 問題生成・採点・正答率（純粋ロジック）
* ゲーム本体（計算/虫食い算の4択出題・60秒・正解数/正答率）
* `flutter analyze` クリア / テスト合格（widget＋ロジック）/ Webビルド成功

## メモ
* 起動: `run.bat` をダブルクリック（または `flutter run -d chrome`）
* 主要コード:
  * `lib/main.dart` … 入口・テーマ
  * `lib/game/logic.dart` … 問題生成・採点・正答率（純粋ロジック）
  * `lib/game/game_screen.dart` … 本体（出題・採点・タイマー）
* テスト: `test/widget_test.dart` / `test/logic_test.dart`

## 未着手（Phase 4）
* [ ] 記憶系（数字を覚える等）の問題形式追加
* [ ] 難易度選択・ハイスコア保存
* [ ] 効果音・連続正解ボーナス
* [ ] Web版最適化
