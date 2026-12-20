# 作業ログ（Chroma Beat ハッカソン更新版）

Cloud9 x JetBrains: Sky's The Limit Hackathon 2026（Category 3、Event Mini Game）に向けて、発売済みの Chroma Beat を大きく更新する作業の記録。

## 2026-12-20 発売版の取り込み（レビュー役の AI）

- 責任者 の決定（2026-12-20 09:00 JST）で、提出作を Chroma Beat 本体の大きな更新版にした。縦画面のまま、Web で遊べる形にする。取り出しと BGM の MP3 化は、責任者 が 2026-12-20 10:0x JST に許可した。
- 取り出し元: 社内のアーカイブ（日付 2026-07-25）。Mac の /tmp に、必要なフォルダだけを取り出した。
- このアーカイブの版が、最後にストアへ出した版と同じかはまだ分からない。分かるまでは、この取り込みの版を更新前の基準とする。
- 入れたもの: `addons/`、`assets/`（BGM の WAV を除く）、`scenes/`、`scripts/`、`shaders/`、`translations/`、`project.godot`、`.gitignore`。
- 入れなかったもの: `.git/`（元の履歴。広告 ID が残っているかもしれないため）、`.godot/`、`build/`、`android/`、`ios/`、`fastlane/`、`store_assets/`、`metadata/`、`icons/`、`docs/`、`export_presets.cfg`、ビルド用のシェルスクリプト、鍵のファイル、開発メモ（広告 ID と署名の情報を含むため）。
- 秘密の値の確認: 取り出した中身を、広告 ID の形、API 鍵の形、秘密鍵、署名の鍵、パスワードなどの言葉で検索した。見つかったのは、開発メモ（入れなかった）と `scripts/autoload/ad_manager.gd` の広告 ID の文字列4つだけ。4つは空の文字列に置き換えた。値はどこにも記録していない。置き換えた後にもう一度検索して、0件を確かめた。
- BGM の WAV 3つ（合わせて約105MB）は入れなかった。同じ曲を レビュー役の AI が MP3（LAME VBR V2、48kHz ステレオ）にして、次の準備コミットで `assets/audio/` に置く。元の WAV と、社内の別の試作で MP3 にした時の WAV は、SHA-256 が同じだった。
  - `new_orbit_startup.mp3` 5,116,896 バイト、220.0 秒（New Orbit Startup）
  - `pixel_drift_armada.mp3` 4,779,312 バイト、200.0 秒（Pixel Drift Armada）
  - `final_wave.mp3` 3,005,376 バイト、126.3 秒（Final Wave – Space Invader Boss）
- Windows PC への写しは、Mac と Windows PC の全242ファイルの SHA-256 が同じことを確かめた。
- 最初のコミット `3dd8563`「Import Chroma Beat store version (baseline before 2026-11-17)」に、タグ `baseline-store` を付けた。ここから後のコミットが、ハッカソン期間の更新になる。
- Mac の Godot 4.6.2 で取り込んだ版を読み込んで少し動かした。エラーは、入れていない WAV が見つからないという1件だけだった。
- 素材の出どころ（BGM 3曲、スプラッシュ、アイコン、ロゴの画像、Gemini で作った画像1枚、フォント）は、責任者 の答えを待っている。答えが出るまで、README とクレジットのその部分は書かない。

## 更新の計画（2026-12-20 時点）

| 切片 | 予定 | 中身 |
| --- | --- | --- |
| C1 | 12/21 | Godot 4.7.1、Web で動く Compatibility レンダラ、Web の書き出し、BGM を MP3 に、スモークテストと自動プレイ |
| C2 | 12/22 | 大会用ビルドから広告を外す（AUTO は最初から使える、コンティニューは1回まで広告なし） |
| C3 | 12/23〜24 | キーボード、マウス、ゲームパッドで全画面を操作できるようにする |
| C4 | 12/25〜26 | ブースモード（時間制のスコアアタック、放っておくと流れるデモ、端末の中だけのランキング） |
| C5 | 12/27〜28 | 横長の画面への対応（真ん中に縦の画面、左右に遊び方とランキング）、点滅を弱める設定 |
| C6 | 12/29〜30 | 直しと釣り合い、Web での重さ |
| C7 | 12/31〜1/2 | README、CHANGELOG、LICENSE、クレジット画面 |

英語化（初回起動を英語にし、訳を通していない文字を無くす）は C3〜C5 で一緒にやる。各切片は、レビュー役の AI が `.junie/C*.md` を書いて準備コミットし、操作役の AI が Rider の Junie に1行で渡し、レビュー役の AI が実行型レビューをする。

## 2026-12-20 C1 準備（レビュー役の AI）

- `.junie/guidelines.md`、`.junie/C1.md`、`tools/check.cmd`（読み込み、スモークテスト、自動プレイ、Web の書き出し）を置いた。`.gitignore` に `export/`、Rider の個人用ファイル、鍵や署名のファイルを足した。
- BGM の MP3 3つを `assets/audio/` に置いた（`.import` は C1 で Godot 4.7.1 が作る）。
- guidelines には、自分で起動した Godot 以外のプロセスを止めないことと、止める前に名前と PID を示すことを書いた（社内の別の試作で、中身の分からないプロセス停止の許可を求められたため）。
