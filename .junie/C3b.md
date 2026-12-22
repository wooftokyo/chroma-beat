# Chroma Beat C3b（ポーズ画面のマウス操作の修正）Junie 向け

> English summary (added for publication; the task text below is what Junie received, in Japanese): Task C3b for Junie: make the pause menu work with the mouse again, stop the ship from following the mouse after pausing mid-drag, and make the automatic run wait in real time before quitting so the check is stable.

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

**原因（確認済み）:** 自機はポーズ中に止まっているので、ボタンを離したイベントを受け取れず、`player.is_touching` が `true` のまま残る。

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
