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
