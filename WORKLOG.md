# 作業ログ（Chroma Beat ハッカソン更新版）

> **English summary.** This is the work log for the hackathon update of Chroma Beat, written in Japanese as the work happened. Each step was one task file in `.junie/` (C1, C2, C3, C3b, C7). A reviewer AI wrote the task and committed it ("Prepare ..."), Junie in JetBrains Rider implemented it, ran `tools\check.cmd` and committed ("C1: ..." and so on), and the reviewer AI then ran that commit, including the Web build in Chrome and Brave, and recorded the result here ("実行型レビュー" = execution review). An operator AI started each Junie session in Rider, and a human lead set the scope, played the builds and made the decisions. The story in English is in [AI_SHOWCASE.md](AI_SHOWCASE.md).
>
> For publication, the model names of the reviewer AIs were left out, and names of people, machines and an unrelated folder path were replaced: 責任者 = the human lead, 操作役の AI = the operator AI, レビュー役の AI = the reviewer AI, Windows PC = the Windows machine that ran Godot and Rider. An unused image made with Gemini that this log mentions (`assets/Gemini_Generated_Image_fvd1elfvd1elfvd1.png`, deleted in C2) was removed from this public history. Hashes quoted below are from the private working repository. They map to this repository as follows:
>
> | Working repository | This repository |
> |---|---|
> | `3dd8563` | `435a320` |
> | `c380f20` | `b7740a7` |
> | `0bd969e` | `76081c7` |
> | `45d4587` | `8c4ee8f` |
> | `e138920` | `8df0b44` |
> | `0eb079b` | `5f29809` |
> | `f882f84` | `7787099` |
> | `311011f` | `e8c72e7` |
> | `edcc23f` | `8aa11ef` |
> | `09926f7` | `5b68ac4` |
> | `0f9aa9f` | `939b4cb` |
> | `622f685` | `56ada89` |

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

## 2026-12-20 C1 実装（Junie / gpt-6-luna）

- Godot 4.7.1、Compatibility、MP3、Web プリセット、自動プレイ、スモークテストを実装した。
- Godot 4.7.1 のインポート時に AdMob アドオンが不足 iOS 拡張の取得を試み、実行時にもプラグイン未使用の警告が出たため、`project.godot` でエディタプラグインだけを無効にした。広告コードとアドオンファイルは変更していない。
- Compatibility レンダラでの見た目は目視確認していない。`tools\check.cmd` は headless で全工程成功した。
- 自動プレイはゲームオーバーで終了し、続行/広告画面の表示を出力した。終了時に Godot が `4 ObjectDB instances were leaked` の警告を出したが、`ERROR:` / `SCRIPT ERROR` はなく、チェックは成功した。

### C1 タスク全文（`.junie/C1.md`）

```md
# Chroma Beat C1（Godot 4.7.1 と Web 版、確認の仕組み）Junie 向け

このプロジェクトは、発売済みの縦画面シューティング Chroma Beat（Godot、GDScript）です。ハッカソンに向けて大きく更新します。コマンドと守ることは .junie/guidelines.md にまとめてあります。今回は最初の作業として、Godot 4.7.1 で開けて Web で動く形にし、毎回の確認に使うテストと自動プレイを作ります。遊び方は変えません。

## 始める前の確認
先に .junie/guidelines.md と WORKLOG.md を読んでください。最新のコミットの件名が「Prepare C1: Godot 4.7.1 and Web build task (by reviewer AI)」で、.idea/ と export/ の外に未コミットの変更が無いことを確かめてください。違う場合は何もせず、そのことだけ報告してください。

## 背景
タグ `baseline-store` のコミットが、発売版をそのまま取り込んだものです（広告 ID の文字列を空にした以外は手を入れていません）。発売版は Godot 4.6、レンダラは mobile で、Web では動きません。BGM は元の WAV が大きすぎるので取り込んでおらず、レビュー役の AI が同じ曲を MP3 にして `assets/audio/` に置きました。

## 1. Godot 4.7.1 で開ける形にする
- Godot 4.7.1 で開き、project.godot の features を 4.7 にする。
- レンダラを Compatibility（`gl_compatibility`、モバイル用の設定も同じ）にする。Web 版は Compatibility でしか動かないため。見た目が大きく変わる所があれば直さずに WORKLOG.md に書く。
- 画面の大きさ（720×1280）、縦向き、引き伸ばしの設定は変えない。
- AdMob のエディタ用プラグインが 4.7.1 の読み込みでエラーを出す場合だけ、project.godot でそのプラグインを無効にする（ファイルは消さない）。広告そのものを外すのは次の C2 でやる。

## 2. BGM を MP3 にする
- scripts/autoload/bgm_manager.gd の3つの曲の場所を、次の MP3 にする。
  - タイトル: `res://assets/audio/new_orbit_startup.mp3`
  - ステージ: `res://assets/audio/pixel_drift_armada.mp3`
  - ボス: `res://assets/audio/final_wave.mp3`
- 曲の終わりで頭から鳴らし直す今の動きは変えない。読み込みで作られる `.mp3.import` もコミットする。

## 3. Web の書き出し設定
- export_presets.cfg に「Web」という名前の設定を1つ作る。書き出し先は `export/web/index.html`、スレッドは使わない（`variant/thread_support=false`）、拡張機能なし、`tests/*` と `export/*` は入れない。キャンバスは画面に合わせて大きさを変える（`html/canvas_resize_policy=2`）、始まった時にキャンバスへ入力を向ける（`html/focus_canvas_on_start=true`）。
- 鍵、パスワード、署名の設定は書かない。Android と iOS の書き出し設定は作らない。

## 4. 自動プレイ（`-- --autotest`）
- コマンドラインに `--autotest` がある時は、スプラッシュ、イントロ、タイトル、ステージ選択を飛ばし、ステージ1を機体 VIPER、AUTO（今ある `auto_play`）で始める。
- 乱数は固定の種 20261220 で始める（Godot の全体の乱数 `seed()` と、使っている RandomNumberGenerator があればそれも）。同じ版なら毎回同じ結果になるようにする。
- 保存データ（`user://save_data.json`）は読みも書きもしない。ハイスコア、コイン、解放などは保存しない。
- ゲームの中の時間で120秒たつか、ゲームオーバーかステージクリアになったら終わる。速く終わらせるために `Engine.time_scale` を4まで上げてよい。
- 終わる時に次の行を出してから終了する（数字は例）:
  - `AUTOTEST RESULT score=12345 hp=60 level=7 wave=9 outcome=TIME`（outcome は TIME、GAME_OVER、CLEAR のどれか）
  - `AUTOTEST SKILLS points=6 shot_spread=1 guard_orbs=0 homing=2 ...`（13種類すべての Lv）
  - `AUTOTEST DONE`
- レベルアップの3択は、AUTO の時に今のゲームが選ぶやり方があればそれを使う。無ければ、いつも左のカードを選ぶ。
- コンティニューや広告の画面が出る場面では、何も選ばずに終わりにする（出たことを `AUTOTEST` の行に書く）。

## 5. スモークテスト（tests/smoke.gd と tests/smoke.tscn を新しく作る）
- 次の各画面のシーンを1つずつ読み込んで置き、少しの間（60フレームくらい）動かして外す: splash、intro、title、stage_select、hangar、settings、game。
- 3つの MP3 が AudioStream として読み込めること。
- project.godot のレンダラが Compatibility であること。
- 保存データを書き換えないこと（テストの前後で `user://save_data.json` の有無と中身が変わらない）。
- 1つ確かめるごとに結果を出し、最後の行に `SMOKE TESTS failures=N` を出して終了する。
- 書き出し設定の除外で、tests/ は Web 版に入らない。

## 6. 実行と記録
- `tools\check.cmd` を実行し、`CHECK ALL PASSED` になるまで直す。
- WORKLOG.md の末尾に、このファイルの全文、check.cmd の結果の行（SMOKE と AUTOTEST の各行、CHECK）、4.7.1 と Compatibility にして見た目や動きが変わった所を書く。
- ローカルで1回コミットする。.idea/ と export/ は入れない。件名は `C1: Godot 4.7.1, Web build and checks`。本文の最後に `Agent: Junie (<Junie に表示されているモデル名>) in JetBrains Rider 2026.3.1` を書く。
- 最後に、変えたファイル、テスト出力、コミットのハッシュ、できなかったこと（目で確かめていないなど）を短く報告する。

## 守ること
- .junie/guidelines.md の Rules をすべて守る。
- 指示にない機能は足さない。遊び方、難しさ、画面の文字は変えない。広告の仕組みは C2 で外すので、今回は触らない（上の 1 のプラグインの無効化を除く）。途中で使える量の上限に達しそうなら、変更を消さずに止まり、どこまでできたかを報告する。
```

### 最終チェック結果

```text
SMOKE TEST scene=res://scenes/splash.tscn PASS
SMOKE TEST scene=res://scenes/intro.tscn PASS
SMOKE TEST scene=res://scenes/title.tscn PASS
SMOKE TEST scene=res://scenes/stage_select.tscn PASS
SMOKE TEST scene=res://scenes/hangar.tscn PASS
SMOKE TEST scene=res://scenes/settings.tscn PASS
SMOKE TEST scene=res://scenes/game.tscn PASS
SMOKE TEST audio=res://assets/audio/new_orbit_startup.mp3 PASS
SMOKE TEST audio=res://assets/audio/pixel_drift_armada.mp3 PASS
SMOKE TEST audio=res://assets/audio/final_wave.mp3 PASS
SMOKE TEST renderer=Compatibility PASS
SMOKE TEST save_data unchanged PASS
SMOKE TEST Web preset excludes tests and export PASS
SMOKE TESTS failures=0
AUTOTEST PROMPTS continue=true ad=true
AUTOTEST RESULT score=600 hp=-5 level=1 wave=3 outcome=GAME_OVER
AUTOTEST SKILLS points=0 shot_spread=0 guard_orbs=0 homing=0 exp_up=0 speed_up=0 magnet=0 regen=0 piercing=0 laser=0 bomb=0 shield=0 luck=0 slow=0
AUTOTEST DONE
CHECK ALL PASSED
```

## 2026-12-20 C1 実行型レビュー（レビュー役の AI）

- 確認した版: `0bd969e`「C1: Godot 4.7.1, Web build and checks」（親 `c380f20`）。作業ツリーは `.idea/` だけが追跡外。
- 判定: 合格。Godot 4.7.1 で読み込め、Compatibility で動き、Web 版も起動した。下の「見つけたこと」は C2 で直す。

### 環境と手順
- Windows PC: `tools\check.cmd`（Godot 4.7.1 console）。rc=0、`CHECK ALL PASSED`。スモークテスト13件すべて PASS。自動プレイは `AUTOTEST RESULT score=500 hp=0 level=1 wave=3 outcome=GAME_OVER`（Junie の記録では 600 点）。
- Mac: `git archive 0bd969e` を取り出し、Godot 4.6.2 で読み込んで `-- --autotest` を2回実行した。500 点と 600 点で、2回とも GAME_OVER。
- Mac の作業用の写し（コミットしない）で `Engine.time_scale` を 1.0 にすると、120秒たって outcome=TIME、6500 点、HP 80。さらに `--fixed-fps 60` を付けると、2回とも 6300 点、HP 60、レベル 5、ウェーブ 7、outcome=TIME で同じ結果になり、1回約5秒で終わった。
- Movie Maker（30 fps、720×1280）で、タイトルとステージ1の自動プレイを書き出した。発売版のストア用スクリーンショット（タイトル、ステージ1）と比べて、ロゴ、夕日、グリッド、敵、弾の見た目に違いは見えなかった。
- Web: Windows PC の `export/web` を Mac の 127.0.0.1 で配り、Chrome で開いた。スプラッシュ → タイトル → イントロ → ステージ選択 → ステージ1まで進んだ。コンソールに出たのは AdMob の「Plugin not available」の警告だけで、スクリプトのエラーは無かった。`index.pck` は 39.7MB。

### 見つけたこと（C2 で直す）
- 自動プレイの `Engine.time_scale = 4.0` で、1コマの動きが大きすぎて AUTO が避けきれず、ウェーブ3で倒れる。コマの長さも毎回違うので、結果が毎回違う。check.cmd の自動プレイに `--fixed-fps 60` を付け、time_scale は 1.0 に戻す。
- 横長のブラウザでは、遊ぶ画面とボタンが左の 720px に寄る（`keep_height`）。`keep` にして真ん中に置く。
- 日本語のブラウザで開くと、イントロが日本語で出る。初回は英語にする。
- 使われていない Gemini の画像（7.6MB）が残っていて、読み込みのたびに追跡外の `.import` ができる。
- `export/web` の中の画像にも `.import` ができていた（Godot が export/ を読み込んでいる）。check.cmd で `export\.gdignore` を作るようにした。

### 動かせなかった範囲
- Windows PC のウィンドウでの手での操作と、タッチ以外の操作（キーボード、パッド）。キーボードとパッドは C3 で入れる。
- 音は聞いていない（MP3 が AudioStream として読み込めることはスモークテストで確かめた）。

## 2026-12-20 C2 準備（レビュー役の AI）

- `.junie/C2.md` を置いた。C1 の直し4つ（自動プレイの time_scale、横長の画面、初回の言語、使われていない画像）のあと、AdMob のプラグインと AdManager を外し、SHUFFLE、CONTINUE、AUTO を広告なしで使えるようにする。
- `tools/check.cmd` の自動プレイに `--fixed-fps 60` を付け、`export\.gdignore` を作るようにした。

## 2026-12-20 C2 実装（Junie / gpt-6-luna）

- C1 の修正と広告なしの CONTINUE、AUTO、SHUFFLE を実装し、AdMob をプロジェクトから削除した。
- 削除したもの: `addons/admob/` 全体、`scripts/autoload/ad_manager.gd` と `.uid`、`scripts/mock_ad_overlay.gd` と `.uid`、`assets/Gemini_Generated_Image_fvd1elfvd1elfvd1.png` と `.import`。
- `tools\check.cmd` はすべて成功した。自動プレイは `outcome=TIME`。終了時に ObjectDB インスタンス8件のリーク警告が出たが、`ERROR:` / `SCRIPT ERROR` は無かった。
- ユーザー指示により、インポート時に再生成された `.translation` ファイルの差分はコミット対象に含めない。Godot 画面の目視確認はしていない。

### C2 タスク全文（`.junie/C2.md`）

```md
# Chroma Beat C2（大会用ビルドから広告を外す、C1 の直し）Junie 向け

このプロジェクトは、発売済みの縦画面シューティング Chroma Beat（Godot 4.7.1、GDScript）のハッカソン更新版です。コマンドと守ることは .junie/guidelines.md にまとめてあります。今回は、C1 の直しを4つしてから、広告（AdMob）をこのビルドから外します。広告で解放していた機能は、広告なしで使えるようにします。

## 始める前の確認
先に .junie/guidelines.md と WORKLOG.md を読んでください。最新のコミットの件名が「Prepare C2: remove ads task (by reviewer AI)」で、.idea/ と export/ の外に未コミットの変更が無いことを確かめてください。違う場合は何もせず、そのことだけ報告してください。

## 背景
レビュー役の AI が C1（0bd969e）を動かして確かめた結果は、WORKLOG.md の「C1 実行型レビュー」にあります。チェックは通り、見た目は発売版のスクリーンショットと同じでした。ただし、自動プレイと横長の画面に問題があります（下の 0）。

## 0. 先に C1 の直し（4つ）
- 自動プレイで `Engine.time_scale = 4.0` にしているため、1コマで動く量が4倍になり、AUTO の避ける動きが追いつかずにウェーブ3で倒れる（500〜600点、レベル1）。また、コマの長さが毎回違うので結果も毎回違う。`Engine.time_scale` は変えない（1.0 のまま）。かわりに レビュー役の AI が tools/check.cmd の自動プレイを `--fixed-fps 60` で動かすようにした（コマの長さが固定になり、速く、毎回同じ結果になる）。レビュー役の AI が Mac で time_scale 1.0、`--fixed-fps 60` で動かすと、120秒たって outcome=TIME、6300点、HP 60、レベル 5、ウェーブ 7 で、2回とも同じだった（Godot 4.6.2 なので、4.7.1 では数字が少し違ってよい）。
- Web 版を横長のブラウザで開くと、遊ぶ画面とボタンが左の 720px に寄り、右側には背景の一部だけが広がる（`window/stretch/aspect="keep_height"` のため）。`window/stretch/aspect` を `"keep"` にして、縦の画面を真ん中に置き、左右は黒い帯にする。画面の中の座標は変えない。左右の帯に何かを出すのは C5 でやる。
- 保存された言語が無い時（初めて遊ぶ時）は、端末の言語ではなく英語（`en`）で始める。設定画面で言語を選んだら、今と同じくその言語を保存して使う。Web 版を日本語のブラウザで開くと、今はイントロなどが日本語で出る。
- `assets/Gemini_Generated_Image_fvd1elfvd1elfvd1.png` はどこからも使われていない（7.6MB）。消す。読み込みのたびに .import ができて作業ツリーに残る問題もなくなる。

## 1. 広告を外す
- 自動読み込みの AdManager（project.godot の `[autoload]` の行）、`scripts/autoload/ad_manager.gd` とその `.uid`、`addons/admob/` のフォルダ全部を消す。project.godot の `[editor_plugins]` に AdMob が残っていれば消す。`scripts/mock_ad_overlay.gd` がどこからも使われていなければ、それも消す。
- 広告を呼んでいた3か所を、広告なしの動きにする:
  - レベルアップのカードの SHUFFLE: 今と同じく、1回のレベルアップにつき1回だけ選び直せる。押したらすぐ選び直す。
  - ゲームオーバーの CONTINUE: 1プレイにつき1回だけ、押したらすぐ復活する（今の `_continue_game()`）。CONTINUE の下の「WATCH AD」の行は描かない。2回目のゲームオーバーでは CONTINUE を出さない（今と同じ）。
  - AUTO のボタン: 押すたびにすぐ入と切が替わる。
- 翻訳の `WATCH_AD` の行は使わなくなるので texts.csv から消し、読み込みで作り直される `.translation` もコミットする。ほかの画面の文字は変えない。
- 消した後に、`scripts/`、`scenes/`、`project.godot` に `AdManager`、`admob`、`RewardedAd`、`MobileAds` の文字が残っていないこと。

## 2. テスト（tests/smoke.gd に足す）
- project.godot に AdManager の自動読み込みが無く、`addons/admob/` が無いこと。`scripts/` の .gd に上の4つの文字が無いこと。
- `window/stretch/aspect` が `keep` であること。
- 保存データが無い時に、言語が `en` になること（保存データには触らない形で確かめる）。
- ゲームオーバーで CONTINUE を押すと復活し、2回目のゲームオーバーでは CONTINUE が出ないこと。
- AUTO のボタンを押すと入になり、もう一度押すと切になること。
- SHUFFLE を押すとカードが選び直され、同じレベルアップでは2回目ができないこと。
- 今までのテストは消さない。最後の行は今と同じく `SMOKE TESTS failures=N`。

## 3. 実行と記録
- `tools\check.cmd` を実行し、`CHECK ALL PASSED` になるまで直す。自動プレイの outcome が GAME_OVER になったら、直さずにその行を WORKLOG.md と報告に書く。
- WORKLOG.md の末尾に、このファイルの全文、check.cmd の結果の行（SMOKE と AUTOTEST の各行、CHECK）、消したファイルの一覧を書く。
- ローカルで1回コミットする。.idea/ と export/ は入れない。件名は `C2: remove ads and fix C1 issues`。本文の最後に `Agent: Junie (<Junie に表示されているモデル名>) in JetBrains Rider 2026.3.1` を書く。
- 最後に、変えたファイル、消したファイル、テスト出力、コミットのハッシュ、できなかったこと（目で確かめていないなど）を短く報告する。

## 守ること
- .junie/guidelines.md の Rules をすべて守る。この作業では、上に書いたファイルは消してよい。
- 指示にない機能は足さない。遊び方、難しさ、上に書いた以外の画面の文字は変えない。途中で使える量の上限に達しそうなら、変更を消さずに止まり、どこまでできたかを報告する。
```

### 最終チェック結果

```text
SMOKE TEST scene=res://scenes/splash.tscn PASS
SMOKE TEST scene=res://scenes/intro.tscn PASS
SMOKE TEST scene=res://scenes/title.tscn PASS
SMOKE TEST scene=res://scenes/stage_select.tscn PASS
SMOKE TEST scene=res://scenes/hangar.tscn PASS
SMOKE TEST scene=res://scenes/settings.tscn PASS
SMOKE TEST CONTINUE works once without ads PASS
SMOKE TEST AUTO toggles immediately PASS
SMOKE TEST SHUFFLE works once per level-up PASS
SMOKE TEST scene=res://scenes/game.tscn PASS
SMOKE TEST audio=res://assets/audio/new_orbit_startup.mp3 PASS
SMOKE TEST audio=res://assets/audio/pixel_drift_armada.mp3 PASS
SMOKE TEST audio=res://assets/audio/final_wave.mp3 PASS
SMOKE TEST renderer=Compatibility PASS
SMOKE TEST AdManager autoload and AdMob add-on removed PASS
SMOKE TEST AdMob APIs absent from scripts PASS
SMOKE TEST stretch aspect=keep PASS
SMOKE TEST fresh locale=en without save access PASS
SMOKE TEST save_data unchanged PASS
SMOKE TEST Web preset excludes tests and export PASS
SMOKE TESTS failures=0
AUTOTEST PROMPTS continue=false ad=false
AUTOTEST RESULT score=6300 hp=60 level=5 wave=7 outcome=TIME
AUTOTEST SKILLS points=4 shot_spread=0 guard_orbs=1 homing=0 exp_up=1 speed_up=1 magnet=0 regen=0 piercing=0 laser=0 bomb=1 shield=0 luck=0 slow=0
AUTOTEST DONE
CHECK ALL PASSED
```

## 2026-12-20 C2 実行型レビュー（レビュー役の AI）

- 確認した版: `e138920`「C2: remove ads and fix C1 issues」（親 `45d4587`、Junie `gpt-6-luna` 実装と別系統で確認）
- 環境と前提:
  - Windows 11 側（Windows PC `C:\work\chroma-beat`、Godot 4.7.1.stable）
  - Mac 側（`/tmp/c9v/cb/c2r/proj` へ `git archive e138920` で取り出し、Godot 4.6.2.stable + Chrome / Playwright headless、HTTP ローカル配信、横長 1280×720、`locale="ja-JP"`・保存データなし）
- 差分とコード確認:
  - `addons/admob/` 全体、`scripts/autoload/ad_manager.gd`（`.uid`）、`scripts/mock_ad_overlay.gd`（`.uid`）、`assets/Gemini_Generated_Image_fvd1elfvd1elfvd1.png`（7,630,149 bytes）、`translations/texts.csv` の `WATCH_AD` が削除済み。`scripts/`・`scenes/`・`project.godot` に `AdManager` / `admob` / `RewardedAd` / `MobileAds` / `WATCH_AD` の残存 0 件。
  - `project.godot`: `window/stretch/aspect="keep"` へ変更済み。
  - `scripts/autoload/game_data.gd`: `locale = "en"` を初期値とし、`load_data()` でも空文字なら `"en"` に補う。
  - `scripts/game_main.gd` / `scripts/ui_overlay.gd`: `Engine.time_scale = 4.0` を削除し、`CONTINUE`（1プレイ1回、`continue_used`）・`SHUFFLE`（レベルアップ毎1回）・`AUTO` が広告なしで動作。
- 実行したコマンド・操作と結果:
  1. Windows PC `tools\check.cmd`:
     - `import` / `smoke`（20項目すべて PASS、`SMOKE TESTS failures=0`、ただし終了時 `WARNING: 8 ObjectDB instances were leaked at exit`）を通過。
     - `autotest` は `AUTOTEST PROMPTS continue=false ad=false`、`AUTOTEST RESULT score=6300 hp=60 level=5 wave=7 outcome=TIME`、`AUTOTEST DONE` まで完了したが、終了時に `WARNING: 36 ObjectDB instances were leaked at exit` と `ERROR: 1 resources still in use at exit` が出て `CHECK FAILED: errors in autotest output` で停止（rc=1）。単独再実行でも `WARNING: 26 ObjectDB instances were leaked at exit` + `ERROR: 1 resources still in use at exit` を再現。
  2. Mac Godot 4.6.2 headless:
     - `--import` rc=0、`smoke.tscn` rc=0（20項目 PASS、`SMOKE TESTS failures=0`）。
     - `--fixed-fps 60 -- --autotest` 2回実行: `score=6300 hp=60 level=5 wave=7 outcome=TIME`、`AUTOTEST DONE` で決定的に一致。1回目は警告・エラーなし、2回目は Windows PC と同じ `ERROR: 1 resources still in use at exit` が再現。`--verbose` 実行で原因が `res://assets/audio/pixel_drift_armada.mp3`（`BgmManager` 再生中ストリーム）と `SfxManager` の `AudioStreamWAV` / `AudioStreamPlaybackWAV` リークであることを特定。
  3. Chrome Web 版（Windows PC `export/web` 18:35 書き出し、`index.pck` 35,349,556 bytes、`index.wasm` 39,513,091 bytes）:
     - `1280×720`・`locale="ja-JP"`・初回起動で `PAGE_ERRORS: 0`、コンソールに `AdMob` / `AdManager` 警告・エラーなし。
     - スクリーンショットでスプラッシュ→タイトル（`SKILLS` / `V0.1`、720×1280 縦画面が左右黒帯の中央に配置）→イントロ（`Year 2187 A.D.` / `TAP TO SKIP`、初回英語）→ステージ選択（`SELECT STAGE` / `STAGE 1` / `PLAY`）→ゲーム画面（`STAGE 1`、右下にポーズ、左下に `AUTO`）を確認。
     - `AUTO` ボタンを1クリックして広告なしで緑枠の有効状態になり、自機が自動移動して敵を撃破（`SCORE 100`）することを確認。
  4. 動かせなかった範囲: ゲームオーバー画面の `CONTINUE` とレベルアップ画面の `SHUFFLE` の Web 画面上での目視クリック確認（Mac/Windows PC の `tests/smoke.gd` 内のシーン実体化クリックテスト `_test_game_actions` でのみ確認。また `QUIT` 実行経路は未実行で、コード読み取りで `BgmManager.stop()` の未定義呼び出し3か所を確認）。
- 判定: **条件付き合格（C3 の最初で直す）**。ゲーム本体の C2 要件（広告除去・中央寄せ・初回英語・等倍60fpsオートプレイ・Web 動作）はすべて満たしている。`autotest` 終了時の音声リソース残りによる `check.cmd` 間欠失敗と、既存の `BgmManager.stop()` 未定義呼び出し3か所は `.junie/C3.md` の「0. 先に C2 の直し」で必ず直す。

## 2026-12-20 C3 準備（レビュー役の AI）

- `.junie/C3.md` を置いた。C2 レビューの直し2つ（`BgmManager`/`SfxManager` 終了時片付けによる `autotest` リソース残り解消、`BgmManager.stop()` 修正）の後、PC 操作（矢印/WASD・マウス・ゲームパッド、全画面操作、ポーズ中設定の入力分離、操作ヒント、未翻訳文字列の `tr()` 化）を実装する。
- Windows PC の作業ツリーに残っていた C2 `texts.csv` 由来の `.translation` 更新10件（Godot 4.7.1 `--import` 済み）を準備コミットに含め、C1 由来の古い `export/web/*.import` 3件を掃除して `.idea/` のみ未追跡の状態に整えた。

## 2026-12-20 C3 実装（Junie / gpt-6-luna）

- 矢印/WASD・ゲームパッド移動、タイトル／設定／ステージ／ハンガー／ゲーム内メニューのフォーカス移動と決定・戻る操作を実装。既存のクリック、ドラッグ、ホイール操作は維持した。
- イントロ・タイトル・レベルアップ・ポーズ等に操作ヒントとフォーカス枠を追加し、画面に出る英語を翻訳キー経由に統一。CSV と Godot 4.7.1 が生成する全10言語の `.translation` ファイルを更新した。
- BGM/SFX の終了時ストリーム解放を追加。`autotest` 終了時は音声サーバーが解放を処理する10フレームを待って終了する。
- `tools\check.cmd` は終了コード0、`CHECK ALL PASSED`。スモークテストは `SMOKE TESTS failures=0`、自動プレイは `AUTOTEST DONE`（score 6300、HP 60、level 5、wave 7、outcome TIME）。`ERROR:` / `SCRIPT ERROR` は発生していない。
- Web export はエラーなく完了。Godot 画面の目視確認はしていない。

### C3 タスク全文（`.junie/C3.md`）

```md
# Chroma Beat C3（PC 操作対応・操作説明・英語化の続き、C2 の直し）Junie 向け

このプロジェクトは、発売済みの縦画面シューティング Chroma Beat（Godot 4.7.1、GDScript）のハッカソン更新版です。コマンドと守ることは `.junie/guidelines.md` にまとめてあります。今回は、C2 の実行型レビューで見つかった2点を直してから、キーボード・マウス・ゲームパッドでの全画面操作と PC 向け操作表示を実装します。

## 始める前の確認
先に `.junie/guidelines.md` と `WORKLOG.md` を読んでください。最新のコミットの件名が「Prepare C3: PC controls and input hints (by reviewer AI)」で、`.idea/` と `export/` の外に未コミットの変更が無いことを確かめてください。違う場合は何もせず、そのことだけ報告してください。

## 背景
C2（`e138920`）の実行型レビューでは、広告除去・中央寄せ・初回英語・AUTO 60fps 固定・Web Chrome 起動の動作は合格でした。一方、後の再検証で `autotest` 終了時の音声リソース残りが間欠的に `tools\check.cmd` を失敗させることと、既存の `QUIT` 処理に未定義メソッド呼び出しがあることが見つかりました。まずこれを直してから C3 を進めます。

## 0. 先に C2 の直し（2つ）
1. **`autotest` 終了時の音声リソース残り対策（重要）**
   - `e138920` の `tools\check.cmd` を後から再実行したところ、`autotest` 終了時に `ERROR: 1 resources still in use at exit`（`res://assets/audio/pixel_drift_armada.mp3`）および `AudioStreamWAV` 等のリーク警告が間欠的に発生し、`check.cmd` が `CHECK FAILED: errors in autotest output` で止まりました（Mac でも再現）。
   - `scripts/autoload/bgm_manager.gd` と `scripts/autoload/sfx_manager.gd` に、再生停止とストリーム解放を行う片付け処理（例: `cleanup()`。`BgmManager` は `stop_bgm()` に加えて `_player.stream = null`、`SfxManager` は `_pool` 全プレイヤーを `stop()` して `stream = null`）を用意してください。
   - `scripts/game_main.gd` の `_autotest_finish()`（`get_tree().quit()` の直前）と `tests/smoke.gd` の両方からこの片付け処理を呼ぶようにし、`tools\check.cmd` が毎回 `ERROR:` なしで通るようにしてください。
2. **QUIT ボタンの `BgmManager.stop()` 呼び出しバグ（既存バグ）**
   - `scripts/game_main.gd`（ステージクリア QUIT、ゲームオーバー QUIT）と `scripts/ui_overlay.gd`（ポーズ QUIT）で `BgmManager.stop()` を呼んでいますが、`scripts/autoload/bgm_manager.gd` には `stop_bgm()` しかなく `stop()` がありません。
   - `bgm_manager.gd` に `func stop() -> void: stop_bgm()` を追加し、呼び出し側の3か所も `BgmManager.stop_bgm()` に揃えてください（どちらで呼ばれてもエラーにならないようにします）。

## 1. PC 操作（キーボード・マウス・ゲームパッド）
既存のタッチ／マウスドラッグ操作とクリック操作を壊さずに、すべての画面をキーボードとゲームパッドでも操作できるようにしてください。

### 1-1. ゲーム中の自機操作（`scripts/player.gd`、`scripts/game_main.gd`、`scripts/ui_overlay.gd`）
- **自機移動（`scripts/player.gd`）:**
  - 既存の左ドラッグ（ぷにこん操作）はそのまま維持する。
  - 矢印キー（上下左右）と WASD で移動できるようにする。斜め移動は正規化し、`speed * delta` で移動して画面内（x: `20 .. DrawUtil.vw - 20`, y: `100 .. DrawUtil.vh - 20`）にクランプする。
  - ゲームパッドの左スティック（`JOY_AXIS_LEFT_X`, `JOY_AXIS_LEFT_Y`、デッドゾーン 0.2 程度）および十字キー（`JOY_BUTTON_DPAD_LEFT/RIGHT/UP/DOWN`）でも同じように移動できるようにする。
  - `auto_play` が `true` の間は、キーボード・ゲームパッド・マウスによる移動入力で位置を上書きしない（`autotest` に影響させない）。
- **プレイ中のショートカット（`scripts/ui_overlay.gd` / `scripts/game_main.gd`）:**
  - `Esc` または `P` またはゲームパッド `Start`（`JOY_BUTTON_START`）でポーズを切り替えられるようにする（レベルアップ中・ゲームオーバー中・ステージクリア中は除く）。
  - `Tab` または `F` またはゲームパッド `Y`（`JOY_BUTTON_Y`）で `AUTO` を切り替えられるようにする（マウスクリックでも従来どおり切り替え可）。

### 1-2. 全画面のメニュー・オーバーレイ操作
各画面でキーボード（矢印キー / WASD、決定: `Enter` / `Space`、戻る: `Esc` / `Backspace`）とゲームパッド（十字キー / 左スティック方向入力、決定: `JOY_BUTTON_A`、戻る: `JOY_BUTTON_B`）が使えるようにしてください。左スティックでのメニュー移動には連続入力を防ぐ短いクールダウンを入れるか、しきい値超えの1回判定にしてください。マウス操作（クリック、ドラッグ、ホイール）もすべてそのまま動くようにします。現在のフォーカス位置には、枠線や色変化で分かるハイライトを描画してください。

- **スプラッシュ（`scripts/splash.gd`）:**
  - 従来の自動遷移はそのまま維持する（必要なら短い保持後にクリック/Enter/Space/A でスキップ可）。
- **イントロ（`scripts/intro.gd`, `scripts/intro_ui.gd`）:**
  - `skip_timer <= 0` の後、クリックに加えて `Enter` / `Space` / `Esc` / ゲームパッド A・B でスキップできるようにする。
- **タイトル（`scripts/title.gd`, `scripts/title_ui.gd`）:**
  - 通常時: 開始（メイン）、`SKILLS`、`SETTINGS`（歯車）、解放時は `RAINBOW MODE`（および未解放クリア後エンブレム）の間を方向キー/WASD/`Tab`/パッドで移動し、`Enter` / `Space` / A で決定できるようにする。初期フォーカスは「開始」にし、タイトルで `Enter` / `Space` を押せばすぐゲーム開始へ進めるようにする。
  - スキル図鑑表示中（`show_skills == true`）: 上下キー / W・S / パッド上下 / マウスホイールで `skill_scroll`（`0.0 .. 800.0`）をスクロールできるようにし、`Esc` / `Backspace` / `Enter` / `Space` / パッド B・A（または `BACK` クリック）で図鑑を閉じる。
- **ステージ選択（`scripts/stage_select.gd`, `scripts/stage_select_ui.gd`）:**
  - 上段の `BACK`・`HANGAR`、2列×5行のステージ 1〜10、解放時は `CHROMA VOID`（Stage 11）を方向キー/WASD/パッドで移動できるようにする。初期フォーカスは解放済みの最新ステージ（または Stage 1）。
  - `Enter` / `Space` / A で決定（未解放ステージは開始せず効果音または無反応にとどめる）。`Esc` / `Backspace` / B でタイトルへ戻る。
- **ハンガー（`scripts/hangar.gd`, `scripts/hangar_ui.gd`）:**
  - `BACK` と機体カード（5機または6機）を上下/W・S/パッドで移動し、`Enter` / `Space` / A で装備・解放（購入）または戻る。`Esc` / `Backspace` / B でステージ選択へ戻る。
- **設定（`scripts/settings.gd`）:**
  - `BGM` スライダー、`SE` スライダー、言語 5×2 グリッド、`BACK` を上下左右/WASD/パッドで移動できるようにする。
  - スライダー選択中に左右/A・D/パッド左右で 0.05〜0.1 刻みで音量を変更し、`BgmManager.apply_volume()` と保存を行う。
  - 言語ボタン上で `Enter` / `Space` / A を押すと言語を切り替えて保存する。
  - `Esc` / `Backspace` / B（または `BACK` 選択決定）で保存して戻る（`_from_pause` 時は `queue_free()`、それ以外は `title.tscn`）。
- **ゲーム内オーバーレイ（`scripts/game_main.gd`, `scripts/ui_overlay.gd`）:**
  - **重要（入力の二重反応防止）:** ポーズ中から設定画面（`_settings_node`）を開いている間は、`ui_overlay.gd` の `_input()` は先頭で `if is_instance_valid(_settings_node): return` としてキー・マウス入力を拾わないようにする。
  - **レベルアップ選択中（`paused_for_levelup`）:** 左右/A・D/パッド左右で 3 枚のカードを選択、下/S/パッド下で `SHUFFLE` ボタンへ移動（`not levelup_shuffled` の時）、上/W/パッド上でカードへ戻る。`Enter` / `Space` / A で決定（数字キー `1` / `2` / `3` で直接カード選択も可）。
  - **一時停止メニュー（`paused_menu`）:** 上下/W・S/パッド上下で `RESUME` / `SETTINGS` / `QUIT` を移動し、`Enter` / `Space` / A で決定。`Esc` / `P` / B でゲーム再開。
  - **ステージクリア（`stage_cleared`）とゲームオーバー（`game_over`）:** 上下/W・S/パッド上下で `CONTINUE`（ゲームオーバー時は `not ui_node.continue_used` の場合のみ）と `QUIT` を移動し、`Enter` / `Space` / A で決定。

## 2. 操作表示の PC 対応と英語化の続き
1. **PC 向けの操作説明表示**
   - タイトル画面の開始表示や下部ヒント、イントロのスキップ表示などに、クリック／キーボード（矢印・WASD・Enter・Esc）が分かる表示を出してください（元の画面デザインや 720×1280 レイアウトを崩さない簡潔な表記にする）。
   - レベルアップカードや一時停止メニュー・AUTO ボタン付近にも、邪魔にならない範囲で対応キーが分かる表示（例: `[1-3]`、`[ESC]`、`[F]` 等や下部ヒント）を出して構いません。
2. **訳を通していない画面文字の整理（`translations/texts.csv` と `tr()`）**
   - 以下のような `tr()` を通っていない画面表示を調べ、すべて `tr()` 経由にして `translations/texts.csv` に登録してください（既存キーを壊さず、新しいキーは英語と他言語列を埋める）：
     - `scripts/intro_ui.gd`: `"TAP TO SKIP"`（クリック・キー対応のスキップ表記に更新）
     - `scripts/title_ui.gd`: `"TAP_TO_START"` の文言更新（または PC 対応の開始ヒント追加）、`"RAINBOW MODE: ON"` / `"RAINBOW MODE: OFF"`
     - `scripts/stage_select_ui.gd`: `"LOCKED"`、`"STAGE 11"`
     - `scripts/hangar_ui.gd`: `"SPD "`
     - その他 `ui_overlay.gd` 等の画面に直書きされた英語表記（あれば）

## 3. テストとチェック（`tests/smoke.gd` と `tools\check.cmd`）
1. `tests/smoke.gd` に C3 用の確認項目を追加してください（既存テストは削らない、`user://save_data.json` を変更しない）：
   - `player.gd` にキーボード（矢印 / WASD）またはゲームパッド入力を与えた時に自機位置が移動し、`auto_play = true` の時は移動入力で動かないこと。
   - Title / Stage Select / Hangar / Settings / Game（レベルアップ選択、一時停止トグル、ゲームオーバーのキー操作、一時停止からの QUIT でエラーが出ないこと）のキー・パッド操作が `SCRIPT ERROR` / `ERROR:` なしで通ること。
   - 終了前に `BgmManager` / `SfxManager` の片付けが行われ、終了エラーが出ないこと。
2. `tools\check.cmd` を実行し、以下すべてを確認してください：
   - `SMOKE TESTS failures=0`
   - `AUTOTEST DONE`（`ERROR:` やリソースリークが無いこと）
   - Web 書き出しがエラーなしで完了すること
   - `CHECK ALL PASSED`
3. 確認した出力の要点と C3 タスク全文を `WORKLOG.md` に記録してください。
4. `translations/texts.csv` を更新したことで `tools\check.cmd`（`--import`）が再生成した `translations/texts.*.translation` がある場合は、それも含めてローカルコミットしてください（`.idea/` と `export/` はコミットしない）。コミットメッセージの件名は `C3: ...` で始め、末尾に `.junie/guidelines.md` の `Agent: Junie ...` 行を入れてください。
```

### C3 最終チェック結果

```text
SMOKE TEST scene=res://scenes/splash.tscn PASS
SMOKE TEST scene=res://scenes/intro.tscn PASS
SMOKE TEST title keyboard focus and skill scrolling PASS
SMOKE TEST scene=res://scenes/title.tscn PASS
SMOKE TEST stage select keyboard and stick navigation PASS
SMOKE TEST scene=res://scenes/stage_select.tscn PASS
SMOKE TEST hangar keyboard navigation PASS
SMOKE TEST scene=res://scenes/hangar.tscn PASS
SMOKE TEST settings keyboard grid navigation PASS
SMOKE TEST scene=res://scenes/settings.tscn PASS
SMOKE TEST CONTINUE works once without ads PASS
SMOKE TEST CONTINUE works with keyboard PASS
SMOKE TEST AUTO toggles immediately PASS
SMOKE TEST AUTO keyboard and controller toggles PASS
SMOKE TEST player keyboard movement, AUTO guard and mouse drag PASS
SMOKE TEST pause keyboard and controller actions PASS
SMOKE TEST pause QUIT stops BGM without error PASS
SMOKE TEST SHUFFLE works once per level-up PASS
SMOKE TEST level-up keyboard focus PASS
SMOKE TEST level-up number-key selection PASS
SMOKE TEST stage clear and game over keyboard selection PASS
SMOKE TEST scene=res://scenes/game.tscn PASS
SMOKE TEST audio=res://assets/audio/new_orbit_startup.mp3 PASS
SMOKE TEST audio=res://assets/audio/pixel_drift_armada.mp3 PASS
SMOKE TEST audio=res://assets/audio/final_wave.mp3 PASS
SMOKE TEST audio managers release playback streams PASS
SMOKE TEST renderer=Compatibility PASS
SMOKE TEST AdManager autoload and AdMob add-on removed PASS
SMOKE TEST AdMob APIs absent from scripts PASS
SMOKE TEST stretch aspect=keep PASS
SMOKE TEST fresh locale=en without save access PASS
SMOKE TEST save_data unchanged PASS
SMOKE TEST Web preset excludes tests and export PASS
SMOKE TESTS failures=0
AUTOTEST PROMPTS continue=false ad=false
AUTOTEST RESULT score=6300 hp=60 level=5 wave=7 outcome=TIME
AUTOTEST SKILLS points=4 shot_spread=0 guard_orbs=1 homing=0 exp_up=1 speed_up=1 magnet=0 regen=0 piercing=0 laser=0 bomb=1 shield=0 luck=0 slow=0
AUTOTEST DONE
Web export completed without errors
CHECK ALL PASSED
```

## 2026-12-21 C3 実行型レビュー（レビュー役の AI）

- 確認した版: `f882f84`「C3: Add keyboard and gamepad controls」（親 `0eb079b`。実装は Junie `gpt-6-luna`、レビューは別系統のモデル）
- 結果: **条件付き合格**。ポーズ画面のマウス操作の不具合と、`check.cmd` が安定して通らない件を C3b で直す。
- きっかけ: 責任者 が 2026-12-21 01:00 JST に Windows PC の Brave で C3 の Web 版を遊び、「いいと思う」との評価と、ポーズ画面でどのボタンも押せないという不具合の報告があった。
- 環境と前提:
  - Windows PC（Godot 4.7.1.stable）: `git archive f882f84` で取り出した使い捨てのフォルダ。このリポジトリの作業フォルダでは実行していない。
  - Mac（Chrome と Brave、Playwright headless、ローカル配信、保存データなし）: Windows PC の `export/web`（`index.pck` の SHA-256 は `401f2432…fa611c7`）。責任者 が遊んだビルドと同じ物。ゲームパッドは、ブラウザの Gamepad API に仮想のパッドを差し込んで試した。
- 確かめたことと結果:
  1. ポーズメニュー（Chrome 1920×1080）: キーとパッドは全項目が動く。マウスは RESUME、SETTINGS、QUIT、右下の一時停止ボタン（閉じる）の4つとも反応しない。30項目中26項目が期待どおり。
     - 原因: C3 で `scripts/ui_overlay.gd` の `_input()` に足した `if game.paused_menu:` のブロックが必ず `return` し、下のマウス処理に届かない。C2（`e138920`）の Web 版では同じクリックが全部効いた。ポーズを開くクリックは C3 でも効くので、横長画面の座標のずれではない。
  2. ドラッグ中に Esc でポーズし、ポーズ中にボタンを離して再開すると、ボタンを押していないのに自機がマウスを追う。
  3. ポーズ以外の画面（Chrome 1920×1080）: タイトル、スキル図鑑、設定（音量のクリックとドラッグ、言語、再読み込み後の保存）、イントロ、ステージ選択、ハンガー、プレイ中の移動と AUTO、レベルアップ4回（マウス、キー、数字キー、パッド）、ゲームオーバー（CONTINUE 1回だけ、QUIT）の48項目すべてが期待どおり。
  4. Windows PC で `smoke` と `--autotest` を5回ずつ: `smoke` は5回とも `failures=0`。`--autotest` は5回とも `score=6300 hp=60 level=5 wave=7 outcome=TIME` で同じ結果だが、5回とも終了時に `ERROR: 1 resources still in use at exit`（`pixel_drift_armada.mp3`）が出る。C3 の報告の `CHECK ALL PASSED` は再現しなかった。
     - 原因: 片付けの後に60フレーム待っているが、`--fixed-fps 60` の早回しでは一瞬で過ぎ、実時間で動く音声の処理が間に合わない。
- 直し方の候補を使い捨てのフォルダで確かめた（本体のコードは変えていない）:
  - 1 と 2 の候補を入れた Web 版で、ポーズメニューの32項目が Chrome 1920×1080 と Brave 1920×969 の両方ですべて期待どおり。コンソールのエラーは0件。
  - 4 の候補（実時間で1秒待つ）で `--autotest` を10回: エラー0回、結果は同じ。
- 見つけたが C3b には入れていないもの:
  - プレイ中の左下で、AUTO のキー案内 `[F/TAB/Y] AUTO TOGGLE` が AUTO ボタンの文字に重なる。
  - ポーズ以外でも、キーやパッドで画面を切り替えると、Web のコンソールに `ERROR: Condition "!is_inside_tree()" is true.` が出る（遊びには影響しない）。
- 確かめていない範囲: 実物のゲームパッド、タッチ操作、ステージ2以降とステージクリア画面の Web 版での目視。

## 2026-12-21 計画の変更

- 責任者 の判断で、C4（ブースモード）以降の追加開発はしない。C3b でポーズ画面を直し、検証が通ったら提出の準備（README、CHANGELOG、LICENSE、クレジット、動画の計画、提出文の下書き）へ進む。
- 公開リポジトリの作成、itch.io への掲載、動画の公開、Devpost への提出は、出す直前に最終形を 責任者 が確認してから行う。

## 2026-12-21 C3b 実装（Junie / gpt-6-luna）

- ポーズ中は左クリックだけを既存のクリック処理へ通し、RESUME / SETTINGS / 右下の一時停止ボタンをマウスで操作できるようにした。右クリックとホイールは処理しない。
- キーと一時停止ボタンのポーズ開始を `_open_pause_menu()` にまとめ、RESUME を初期選択にし、自機のドラッグ状態を解除する。決定入力は選択処理より先に handled にする。
- 自動プレイの終了待ちを実時間約1秒にし、AUTO キー案内の x 座標だけを 120 から 220 に変更した。
- スモークテストにポーズボタン、RESUME、SETTINGS 往復、右クリック/ホイールの無反応、ドラッグ解除を追加した。修正前のテスト実行は未実施。修正後は追加した5項目すべて PASS。
- 追加依頼全文: 「加えて、scripts/ui_overlay.gd の AUTO_KEY_HINT の表示位置を右へずらし、AUTO ボタン（x 10〜90）の文字と重ならないようにしてください。変えるのは位置だけです。」

### C3b チェック結果

```text
実行1・実行2（両方同じ結果）:
SMOKE TEST scene=res://scenes/splash.tscn PASS
SMOKE TEST scene=res://scenes/intro.tscn PASS
SMOKE TEST title keyboard focus and skill scrolling PASS
SMOKE TEST scene=res://scenes/title.tscn PASS
SMOKE TEST stage select keyboard and stick navigation PASS
SMOKE TEST scene=res://scenes/stage_select.tscn PASS
SMOKE TEST hangar keyboard navigation PASS
SMOKE TEST scene=res://scenes/hangar.tscn PASS
SMOKE TEST settings keyboard grid navigation PASS
SMOKE TEST scene=res://scenes/settings.tscn PASS
SMOKE TEST CONTINUE works once without ads PASS
SMOKE TEST CONTINUE works with keyboard PASS
SMOKE TEST AUTO toggles immediately PASS
SMOKE TEST AUTO keyboard and controller toggles PASS
SMOKE TEST player keyboard movement, AUTO guard and mouse drag PASS
SMOKE TEST pause keyboard and controller actions PASS
SMOKE TEST pause stops active player drag PASS
SMOKE TEST pause button mouse toggles PASS
SMOKE TEST pause RESUME mouse click PASS
SMOKE TEST pause SETTINGS mouse open and return PASS
SMOKE TEST pause ignores right-click and wheel PASS
SMOKE TEST pause QUIT stops BGM without error PASS
SMOKE TEST SHUFFLE works once per level-up PASS
SMOKE TEST level-up keyboard focus PASS
SMOKE TEST level-up number-key selection PASS
SMOKE TEST stage clear and game over keyboard selection PASS
SMOKE TEST scene=res://scenes/game.tscn PASS
SMOKE TEST audio=res://assets/audio/new_orbit_startup.mp3 PASS
SMOKE TEST audio=res://assets/audio/pixel_drift_armada.mp3 PASS
SMOKE TEST audio=res://assets/audio/final_wave.mp3 PASS
SMOKE TEST audio managers release playback streams PASS
SMOKE TEST renderer=Compatibility PASS
SMOKE TEST AdManager autoload and AdMob add-on removed PASS
SMOKE TEST AdMob APIs absent from scripts PASS
SMOKE TEST stretch aspect=keep PASS
SMOKE TEST fresh locale=en without save access PASS
SMOKE TEST save_data unchanged PASS
SMOKE TEST Web preset excludes tests and export PASS
SMOKE TESTS failures=0
AUTOTEST PROMPTS continue=false ad=false
AUTOTEST RESULT score=6300 hp=60 level=5 wave=7 outcome=TIME
AUTOTEST SKILLS points=4 shot_spread=0 guard_orbs=1 homing=0 exp_up=1 speed_up=1 magnet=0 regen=0 piercing=0 laser=0 bomb=1 shield=0 luck=0 slow=0
AUTOTEST DONE
Web export completed without errors
CHECK ALL PASSED
```

### C3b タスク全文（`.junie/C3b.md`）

````md
# Chroma Beat C3b（ポーズ画面のマウス操作の修正）Junie 向け

このプロジェクトは、発売済みの縦画面シューティング Chroma Beat（Godot 4.7.1、GDScript）のハッカソン更新版です。コマンドと守ることは `.junie/guidelines.md` にまとめてあります。今回は小さな修正だけです。

## 始める前の確認
先に `.junie/guidelines.md` と `WORKLOG.md` の最後の節（C3 実行型レビュー）を読んでください。最新のコミットの件名が「Prepare C3b: pause menu mouse fix (by reviewer AI)」で、`.idea/` と `export/` の外に未コミットの変更が無いことを確かめてください。違う場合は何もせず、そのことだけ報告してください。

## 変えてよいファイル
`scripts/ui_overlay.gd`、`scripts/game_main.gd`（`_autotest_finish()` の中だけ）、`tests/smoke.gd`、`WORKLOG.md` の4つだけです。ほかの画面、見た目、文字、翻訳、操作の割り当ては変えないでください。

## 1. ポーズメニューがマウスで押せない（`scripts/ui_overlay.gd`）
**症状:** ポーズ中、RESUME / SETTINGS / QUIT と右下の一時停止ボタンが、マウスのクリックに反応しない。キーボードとゲームパッドでは全部動く。

**原因（確認済み）:** C3 で `_input()` に足した `if game.paused_menu:` のブロックが、最後に必ず `return` している。そのため、同じ関数の下にある `InputEventMouseButton` の処理（一時停止ボタンと、ポーズメニューの3つのボタン）まで届かない。座標のずれではない。

**直し方:**
1. ポーズ中でも、マウスの**左ボタン**のイベントだけは、下にある今のクリック処理へ進むようにする。それ以外（左以外のボタン、ホイール、マウスの移動、ほかのキー）は、これまでどおりここで `return` する。ホイールや右クリックで QUIT などが動かないようにするためです。
2. ボタンの位置と大きさ、クリックした時の動き、効果音は変えない。
3. ポーズを開く処理は、キー（Esc / P / Start）と右下の一時停止ボタンの2か所にある。1つの関数（例: `_open_pause_menu()`）にまとめ、どちらで開いても最初の選択が RESUME（`_pause_focus_index = 0`）になるようにする。
4. 決定キーの処理では、`get_viewport().set_input_as_handled()` を `_activate_pause_option()` より**先に**呼ぶ。今の順番だと、QUIT で画面が切り替わった後に呼ばれ、Web のコンソールに `ERROR: Condition "!is_inside_tree()" is true.` が出る。

## 2. ドラッグ中に Esc でポーズすると、再開後に自機がマウスを追い続ける（`scripts/ui_overlay.gd`）
**症状:** マウスで自機をドラッグしながら Esc を押し、ポーズ中にボタンを離して、Esc か Enter で再開すると、ボタンを押していないのに自機がマウスについてくる。

**原因（確認済み）:** 自機はポーズ中に止まっているので、ボタンを離すイベントを受け取れず、`player.is_touching` が `true` のまま残る。

**直し方:** 1-3 のポーズを開く関数の中で `game.player.is_touching = false` にする。`scripts/player.gd` は変えない。

## 3. 自動プレイの終了時に出る `ERROR: 1 resources still in use at exit`（`scripts/game_main.gd`）
**症状:** Windows PC で `--autotest` を繰り返すと、`AUTOTEST DONE` の後にこのエラーが出て、`tools\check.cmd` が `CHECK FAILED: errors in autotest output` で止まる（C3 の `f882f84` で5回中5回）。

**原因（確認済み）:** `_autotest_finish()` は、音声を片付けた後に60フレーム待って終了する。しかし `--fixed-fps 60` の早回しでは60フレームが一瞬で過ぎ、実時間で動く音声の処理が片付けに間に合わない。

**直し方:** フレームの数ではなく、実時間で約1秒待ってから `quit()` する。例:

```gdscript
var wait_until: int = Time.get_ticks_msec() + 1000
while Time.get_ticks_msec() < wait_until:
	await get_tree().process_frame
get_tree().quit()
```

`print` の行と、片付けの呼び出し（`BgmManager.cleanup()`、`SfxManager.cleanup()`）はそのまま残してください。

## 4. テスト（`tests/smoke.gd`）
今ある確認は消さず、弱めないでください。`_test_game_actions()` のポーズの確認の後に、次を足します。どれも `ui.call("_input", ...)` で、本物と同じ入口から入力を渡します。
- 右下の一時停止ボタン（675, 1240）のクリックでポーズが開き、選択が RESUME になる。もう一度クリックすると閉じる。
- ポーズ中に RESUME（360, 605）をクリックすると閉じて、`get_tree().paused` が `false` になる。
- ポーズ中に SETTINGS（360, 675）をクリックすると、設定画面が開く（`_settings_node` が有効）。設定画面を閉じるとポーズメニューに戻り、その後 RESUME のクリックで再開できる。
- ポーズ中に、RESUME / SETTINGS / QUIT の上で右クリックとホイールを送っても、何も起きない（ポーズのまま、設定画面も開かない）。
- `player.is_touching` を `true` にしてから Esc でポーズすると、`false` になる。
- QUIT のクリックは、シーンが切り替わってテストが止まるので入れない（レビュー役の AI が Web 版で確かめる）。

テストの後は、ポーズを解除し、変えた値を元に戻してください。

## 5. チェックと記録
1. `tools\check.cmd` を**2回続けて**実行し、2回とも `CHECK ALL PASSED` になることを確かめる。`AUTOTEST RESULT` が `score=6300 hp=60 level=5 wave=7 outcome=TIME` のままなら、ゲームの動きは変わっていません。違う値になったら、直さずに報告してください。
2. `WORKLOG.md` に、変えた所、このタスクの全文、2回分のチェック結果の要点を書く。
3. ローカルに1回コミットする。件名は `C3b: ...` で始め、末尾に `.junie/guidelines.md` の `Agent: Junie ...` の行を入れる。push はしない。
````

## 2026-12-21 C3b 実行型レビュー（レビュー役の AI）

- 確認した版: `edcc23f`「C3b: Fix pause menu mouse controls」（親 `311011f`。実装は Junie `gpt-6-luna`、レビューは別系統のモデル）。変更は指定の4ファイルだけ。
- 結果: **合格**。
- 環境と前提:
  - Windows PC（Godot 4.7.1.stable）: `git archive edcc23f` で取り出した使い捨てのフォルダ（確認後に削除）。このリポジトリの作業フォルダでは実行していない。
  - Mac（Chrome と Brave、Playwright headless、ローカル配信、保存データなし）: Windows PC の `export/web`（2026-12-21 19:32 書き出し、`index.pck` の SHA-256 は `e9409c46…c410660`）。使い捨てのフォルダで書き出し直した版と、スクリプトは全部一致した。ゲームパッドは、ブラウザの Gamepad API に仮想のパッドを差し込んで試した。
- 確かめたことと結果:
  1. ポーズメニュー（マウス、キー、パッドで RESUME、SETTINGS、QUIT、右下の一時停止ボタン）: Chrome 1920×1080 と Brave 1920×969 の両方で32項目すべて期待どおり。コンソールのエラーは0件（C3 は30項目中26項目）。
  2. ドラッグ中にポーズして再開（Esc→Esc、P→Enter、パッドの Start→RESUME のクリック）: 3通りとも、再開後に自機はマウスを追わない。その後のドラッグは効く。
  3. ポーズ中のホイール、右クリック、中クリック: RESUME、SETTINGS、QUIT のどの上でも何も起きない。
  4. タッチ（Chrome のタッチ操作の模擬、450×800）: 一時停止ボタンで開閉、RESUME、SETTINGS、BACK、QUIT の6項目が期待どおり。
  5. ポーズ以外の画面（Chrome 1920×1080、48項目）: 2回実行して 48/48 と 47/48。外れた1件は「レベルアップでパッドの右」。同じ操作を単独で120回（C3 では60回）繰り返して取りこぼしは0回。C3b はこの処理を変えていないので、ブラウザを2つ同時に動かした負荷によるとみる。この前の1回（42/46）は、AUTO が早く倒れて試験の手順が崩れたためで、手順を直してやり直した。
  6. Windows PC で `smoke` と `--autotest` を10回ずつ: `smoke` は10回とも38項目 PASS、`failures=0`。`--autotest` は10回とも `score=6300 hp=60 level=5 wave=7 outcome=TIME`、終了時のエラー0件。`tools\check.cmd` を2回続けて実行し、2回とも `CHECK ALL PASSED`。
  7. 追加した smoke テスト5件を C3 の `scripts/ui_overlay.gd` に当てると、5件とも FAIL（`failures=5`）。不具合が戻れば気づける。
  8. AUTO のキー案内は AUTO ボタンの文字から離れ、重ならない（修正前後の画面で確認）。
- 見つけたが直していないもの: ポーズ以外で画面を切り替えた時に、Web のコンソールへ `ERROR: Condition "!is_inside_tree()" is true.` が出る（C3 からある件。遊びには影響しない）。
- 確かめていない範囲: 実物のゲームパッドとスマートフォン、ステージ2以降とステージクリア画面の Web 版での目視。

## 2026-12-22 C7 の準備

- BGM 3曲は、AI の音楽サービス Suno の有料プランで作ったもの（責任者 が回答）。権利は woof inc. にある。Suno の利用規約では、有料プラン（Pro か Premier）の加入中に作った曲は利用者の物になり、有料プランでダウンロードした曲は商用利用できる。
- クレジットの名義は woof inc.、版の表示は `WEB EDITION 1.0` にする。
- 公開リポジトリでは、コードを MIT License にし、`assets/` の音楽、ロゴ、画像は MIT の対象から外す予定（README に書く）。
- C7 では、タイトルにクレジット画面を足し、`V0.1` の表示をやめる。指示は `.junie/C7.md`。

## 2026-12-22 C7 実装（Junie / gpt-6-luna）

- タイトルに SKILLS と同じ見た目の CREDITS ボタンを追加し、キーボード・パッド・マウスで開けるクレジット画面を実装した。画面中は BACK 以外の操作を遮断し、指定の表記と翻訳キーを追加した。`V0.1` 表示は削除した。
- タイトル遷移とクレジット画面のスモークテストを追加した。`translations/texts.csv` から10言語の `.translation` を再生成した。
- `tools\check.cmd` を2回続けて実行し、両方とも `CHECK ALL PASSED`。各回とも `SMOKE TESTS failures=0`、自動プレイは `score=6300 hp=60 level=5 wave=7 outcome=TIME`。

### C7 タスク全文（`.junie/C7.md`）

````md
# Chroma Beat C7（クレジット画面）Junie 向け

このプロジェクトは、発売済みの縦画面シューティング Chroma Beat（Godot 4.7.1、GDScript）のハッカソン更新版です。コマンドと守ることは `.junie/guidelines.md` にまとめてあります。今回はタイトル画面にクレジット画面を足すだけです。

## 始める前の確認
先に `.junie/guidelines.md` と `WORKLOG.md` の最後の節（C3b 実行型レビュー）を読んでください。最新のコミットの件名が「Prepare C7: credits screen (by reviewer AI)」で、`.idea/` と `export/` の外に未コミットの変更が無いことを確かめてください。違う場合は何もせず、そのことだけ報告してください。

## 変えてよいファイル
`scripts/title.gd`、`scripts/title_ui.gd`、`translations/texts.csv` と、そこから再生成される `translations/*.translation`、`tests/smoke.gd`、`WORKLOG.md` だけです。ほかの画面、ゲームの動き、操作の割り当ては変えないでください。

## 1. タイトルに CREDITS ボタンを足す
- 画面の下、SKILLS（x 20〜160）と歯車（x 620〜700）の間に `CREDITS` のボタンを置く。位置は x 290、y 1190、幅 140、高さ 50。見た目（枠、背景、文字の大きさと色）は SKILLS と同じにする。
- 今その場所にある `V0.1` の表示（`scripts/title_ui.gd`）は消す。版はクレジット画面に出す。
- キーとパッドの選択順は、`start`、`skills`、`credits`、`settings`、その後に今ある `emblem` と `rainbow`（出る条件は今のまま）にする。選択中の枠も SKILLS と同じ形で描く。
- マウスのクリックでも開く。タイトルは、ボタン以外の所をクリックするとゲームが始まる作りなので、CREDITS ボタンの判定はその前に置く。

## 2. クレジット画面
- SKILL GUIDE（`show_skills`）と同じ作りにする。`show_credits` のような変数で、タイトルの上に暗い背景を重ねて描き、左上に同じ BACK ボタン（x 20〜140、y 20〜70）を置く。
- 閉じる操作: Esc、Backspace、Enter、Space、パッドの A と B、BACK のクリック。閉じる時の効果音は SKILL GUIDE と同じ。
- 開いている間は、BACK 以外のクリックとほかのキーで何も起きないようにする。特に、画面のどこかをクリックしてもゲームが始まらないこと。
- 出す文は次のとおり。中央そろえで上から並べる。一番上の `CHROMA BEAT` は SKILL GUIDE の題名と同じくらい、見出し（MUSIC、FONT、ENGINE、BUILT WITH）は SKILLS の文字と同じくらいで色を付け、ほかの行は SKILL GUIDE の説明文と同じくらいの灰色にする。720×1280 の画面に収め、スクロールはしない。

```text
CHROMA BEAT
WEB EDITION 1.0

MUSIC
Made with Suno
Rights held by woof inc.

FONT
Noto Sans CJK SC  (c) 2014-2021 Adobe
SIL Open Font License 1.1

ENGINE
Godot Engine  (MIT License)

BUILT WITH
JetBrains Rider and Junie

(c) 2026 woof inc.
```

- ボタンの `CREDITS` と、見出しの `MUSIC`、`FONT`、`ENGINE`、`BUILT WITH` は、`translations/texts.csv` に行を足して `tr()` で出す（全部の言語に英語を入れる）。ほかの行は名前とライセンス名なので、文字列のまま書いてよい。
- 音楽は AI の音楽サービス Suno で作ったものです。作曲者がいるような書き方に変えないでください。Suno のロゴは使わず、文字だけにしてください。画像の出どころは確認中なので、書き足さないでください。

## 3. テスト（`tests/smoke.gd`）
今ある確認は消さず、弱めないでください。タイトルの確認（`_test_title_navigation()`）の後に、次を足します。どれも `_unhandled_input` に入力を渡し、本物と同じ入口から確かめます。
- `focus_index` を 0 にして Down を2回送ると、選択が `credits` になる。Enter で開き（`show_credits` が `true`）、Esc で閉じる。
- CREDITS ボタン（360, 1215）のクリックで開き、BACK（80, 42）のクリックで閉じる。
- 開いている間に Down とパッドの十字キーを送っても、`focus_index` が変わらない。
- `_get_menu_options()` が `start`、`skills`、`credits`、`settings` の順で始まる。
- 画面が切り替わるクリック（開いている間に BACK 以外の場所をクリックする確認など）は、テストが止まるので入れない（レビュー役の AI が Web 版で確かめる）。

テストの後は、開いた画面を閉じ、変えた値を元に戻してください。

## 4. チェックと記録
1. `tools\check.cmd` を**2回続けて**実行し、2回とも `CHECK ALL PASSED` になることを確かめる。`AUTOTEST RESULT` が `score=6300 hp=60 level=5 wave=7 outcome=TIME` のままなら、ゲームの動きは変わっていません。違う値になったら、直さずに報告してください。
2. `WORKLOG.md` に、変えた所、このタスクの全文、2回分のチェック結果の要点を書く。
3. ローカルに1回コミットする。件名は `C7: ...` で始め、末尾に `.junie/guidelines.md` の `Agent: Junie ...` の行を入れる。push はしない。
````

### C7 チェック結果

- 1回目: `SMOKE TESTS failures=0`、`AUTOTEST PROMPTS continue=false ad=false`、`AUTOTEST RESULT score=6300 hp=60 level=5 wave=7 outcome=TIME`、`AUTOTEST SKILLS points=4 shot_spread=0 guard_orbs=1 homing=0 exp_up=1 speed_up=1 magnet=0 regen=0 piercing=0 laser=0 bomb=1 shield=0 luck=0 slow=0`、`AUTOTEST DONE`、Web 書き出し成功、`CHECK ALL PASSED`。
- 2回目: `SMOKE TESTS failures=0`、`AUTOTEST PROMPTS continue=false ad=false`、`AUTOTEST RESULT score=6300 hp=60 level=5 wave=7 outcome=TIME`、`AUTOTEST SKILLS points=4 shot_spread=0 guard_orbs=1 homing=0 exp_up=1 speed_up=1 magnet=0 regen=0 piercing=0 laser=0 bomb=1 shield=0 luck=0 slow=0`、`AUTOTEST DONE`、Web 書き出し成功、`CHECK ALL PASSED`。

## 2026-12-22 C7 実行型レビュー（レビュー役の AI）

- 確認した版: `0f9aa9f`「C7: Add credits screen」（親 `09926f7`。実装は Junie `gpt-6-luna`、レビューは別系統のモデル）。変更は指定のファイルだけ。
- 結果: **合格**。
- 環境と前提:
  - Windows PC（Godot 4.7.1.stable）: `git archive 0f9aa9f` で取り出した使い捨てのフォルダ（確認後に削除）。このリポジトリの作業フォルダでは実行していない。
  - Mac（Chrome と Brave、Playwright headless、ローカル配信、保存データなし）: Windows PC の `export/web`（2026-12-22 15:27 書き出し）。使い捨てのフォルダで書き出し直した版と、スクリプトは全部一致した。
- 確かめたことと結果:
  1. クレジット画面（マウス、キー、パッドで開閉、開いている間の入力、SKILLS・設定・開始の動き）: Chrome 1920×1080 と Brave 1920×969 の両方で32項目すべて期待どおり。開いている間に BACK 以外をクリックしても、ゲームは始まらない。
  2. 表示: 文は指示どおりで、720×1280 に収まる。`V0.1` は消えた。1280×720 の横長の画面と、タッチ操作の模擬（450×800）でも開閉できる。
  3. ほかの画面（48項目の手順、AUTO が早く倒れたため45項目）とポーズメニュー（32項目）: すべて期待どおり。
  4. Windows PC で `smoke` と `--autotest` を10回ずつ: `smoke` は10回とも41項目 PASS、`failures=0`。`--autotest` は10回とも `score=6300 hp=60 level=5 wave=7 outcome=TIME`、エラー0件。`tools\check.cmd` を2回続けて実行し、2回とも `CHECK ALL PASSED`。
- 気づいたこと（直していない）: タイトルのボタンは右クリックでも反応する（SKILLS と開始は発売版から同じ作りで、CREDITS もそれに合わせた形）。画面の切り替えで Web のコンソールに `ERROR: Condition "!is_inside_tree()" is true.` が出る件は C3 から変わらず（遊びには影響しない）。
- 確かめていない範囲: 実物のゲームパッドとスマートフォン。
