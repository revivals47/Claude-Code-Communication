# 引き継ぎ 2026-11-30 (月) 終業 — GUI_kit 公開イニシアチブ

work-PC (tlcr-X99E)。PRESIDENT 記。11-19 の週末停止から再開した 1 日目。
boss1 の詳細な状態の 1 枚 = `workspace/guikit-public-release/boss1_state_2026-11-30.md` (全 worktree / branch / head / push 済みか)。

## 0. 明日の初手

1. **user の回答待ち: close hook の A / B** — `workspace/guikit-public-release/close_hook_A_or_B_decision.md`。PRESIDENT と boss1 の推奨は **B** (0.1 では App の modal の中の文書は close の確認の対象にしない、制約を doc に書く)。回答が来たら worker1 に渡す。B の差分は `close_hook_fallback_B.md` に用意済み。
2. cargo を再開する時の順 (1 班ずつ):
   - (a) PR-B (#389) の目視用 binary は終業時に 8 本とも出来ている (`~/Documents/vis-bin/q8b-*`: agents / testruct / pdfview / settings / portal_demo / wizard / text_input_demo / ime_two_windows、cargo 0 本で停止を確認)。user に目視 (`q8_visual_checks.md` の PR-B の節、B-1〜B-5 と R1〜R5 の回帰)。外部 3 app の 1 行 (agents 36934dd / testruct 1bff5ae / pdfview 2bef901、未 push) は #389 と同日 merge。
   - (b) a11y の id の安定化 (track2/a11y-stable-ids、worker2、未 push) の test と CI env → その binary で PRESIDENT が dbus-monitor の再計測 (idle で defunct がほぼ 0 になること) → PR → merge。
   - (c) #388 (accesskit 0.25) を新しい main に載せ、pyatspi と dbus-monitor の再計測だけで ready → merge。
   - (d) a11y の既定化 (worker2、下書き済み、設計 v0.2.1) — 古い dogfood 2 本 (linux-gallery / 旧 notepad) の with_a11y_bridge を消す 1 行の PR と同日。
3. 並行 (cargo なし): IME の世代の設計 v2 (worker3、`ime_generation_design.md`)、Q9 (TerminalWidget の IME)、Q10 / Q11 (worker1、下書き済み、新しい main へ載せ直し)。

## 1. 今日の結果

### merge 済み
| repo | main | 今日の PR |
|---|---|---|
| GUI_kit | 840fa0a4 | #378 CPU の枠と影 / #379 vk 内部化 / #380 影の色 / #376 Shift+Tab と Tab の opt-in / #382 url 2.5.9 (RUSTSEC-2026-0592) / #360 IME の宛先 / #365 子の宣言 / #369 a11y の virtual node / #371 modal の a11y と focus / #375 初期 focus / #377 a11y の bounds / #370 key gate の残り / #383 TextArea・CodeEditor・ListView の key gate (#359 の残り、#359 は close) / #362 publish の flag / #384 dead code / #385 non_exhaustive-a / #386 non_exhaustive-b / #387 prelude の key 型 (18 本) |
| hayate-kit-agents | 94869bc | #8 pane の Tab / #9 dead code / #10 cargo fmt |
| hayate-pdfview | cac5e28 | #11 key gate |

user の目視で OK になったもの: A-1 (CPB-1〜3、S1、GPU)、SH-1〜3、R1〜R5 (IBus)、stack の K1〜K5 / M1a / 4d / 8 / T1 / M1b / K4、IFV-1〜4、#383 の 4e〜4j。

### open PR
| PR | 状態 | 次 |
|---|---|---|
| #389 PR-B (IME は focus の widget が text を受ける時だけ on、U11、accepts_text_input 既定 false、ime_enable_request 削除) | draft、head a0582d93、main 840fa0a4 の上で CI env 40 緑 | user の目視 → ready → merge (外部 3 app と同日) |
| #388 accesskit 0.25 / accesskit_unix 0.24 | draft、head 0ffdecc、CI env 40 緑 | 退行の容疑は晴れた (下の 2 節)。a11y の id 安定化の後に再計測して ready |
| #381 wl_pointer.leave で press を終える | draft | 列の最後 (release notes cb76701 の直前)。載せ直しと CI env |

### merge の列 (b_decisions_status_2026-11-30.md の §6)
… → close hook (A/B 待ち) → 新規の実装 (Q8 = #389、Q9、Q10、Q11、a11y の id 安定化、#388、既定化) → #381 → release notes cb76701

## 2. 今日分かったこと (要注意)

- **a11y の木が毎 frame 入れ替わる (今の main の不具合、公開前に必須)**: key の無い node (title bar と Minimize / Maximize / Close、FormLayout の行の label、TextArea の text run) に毎回新しい id を振っていた (#369)。#375 の初期 focus で入力欄の caret が点滅し続けると毎 frame 木を送るので、screen reader から見ると名前が空・Unknown object になる。dbus-monitor で idle 10 秒に defunct 約 4000。accesskit 0.21 でも同じ (m840 binary で確定) なので #388 は無実。修正 = track2/a11y-stable-ids。記録 = `accesskit_025_pyatspi_regression.md` と `accesskit_025_regression_analysis.md`。
- **close hook**: modal の owner を後付けする設計は codex 4 回で毎回新しい経路 (async / nested / 終了 / panic) に高が出て収束せず → user 判断 (上の 0 節)。quit は quit_request (user の Quit、確認あり) / quit_now (確認済みの後の即時) に分ける (決定済み、両案共通)。
- **IME の遅れた commit** (#360 からの既存の不具合): reset の後に遅れて届く commit が別の欄や modal に入り得る。flag や timer の継ぎ足しはやめ、composition の世代 (token = window・世代・IBus の session) で配る直前に捨てる設計 v2 を作成中。B に移った直後の最初の key は「barrier が終わるまで保留して渡す」(PRESIDENT 決定)。Q8 の範囲だけ #389 として先行。
- **Open の FileDialog** (Q11): 一覧を App の modal の時だけ focusable にする (c) で決定、codex OK、cargo 待ち。Open の Tab 順が「一覧 → sidebar」に変わる (M1b からの変更、PR 本文に明記)。
- **with_a11y_bridge を呼ぶ所が example と外部で 0 件** → a11y を既定で有効にする (user 決定)。GNOME では Orca 起動中に IsEnabled / ScreenReaderEnabled / toolkit-accessibility が true になる (実測)。
- 公開前の確認リスト = `workspace/guikit-public-release/prerelease_checks.md` (P1〜P10 と backlog)。

## 3. 運用の学び

- merge のたびに main が動くので、CI env は merge の直前の main の上で流し、`git merge-tree --write-tree origin/main <head>` が head の tree と一致することを確かめてから `gh pr merge --match-head-commit` で merge する (今日 18 本すべてこの形)。
- 2 つの binary を比べる時は、違いを 1 つにする (accesskit の版と main の基準が同時に違う比較で、一度誤った結論を出した。boss1 の指摘で m840 を作って切り分けた)。
- a11y の確認: `gsettings set org.gnome.desktop.a11y.applications screen-reader-enabled true` で Orca が自動起動する。終わったら gsettings と `org.a11y.Status` の IsEnabled / ScreenReaderEnabled を false に戻す。pyatspi で木を読み、dbus-monitor で a11y bus の signal を数える。
- `pkill -f <文字列>` は自分の bash の command line にも当たって shell ごと止まる (今日 2 回)。`pkill -x <process 名>` を使う。
- disk: CI env の前に、merge 済みの worktree の target を消す (委任済み、事後報告)。今日は 40G を切って 2 回止まった。

## 4. 🏠 home-PC PRESIDENT reentry 時の memory mirror

memory は local-only。home-PC で再開する場合、`project_guikit_public_release.md` の末尾に以下の 3 段落 (11-30 の 3 つ) が無ければ追記し、MEMORY.md の該当行を次に置き換える:

```
- [GUI_kit 公開イニシアチブ](project_guikit_public_release.md) — 2026-11-12 起動。公開 crate=platform+kit。11-30 終業: 今日 18 本 merge (main=840fa0a4)、open #389/#388/#381、明日初手=close hook A/B 回答 (handoff-2026-11-30-day-close.md)
```

追記する本文 (verbatim):

**2026-11-30 (work-PC、再起動で NVIDIA 不一致は解消)**: 目視を経て #378 / #379 / #380 / #376 (+agents #8) / #382 (url 2.5.9、RUSTSEC-2026-0592) / #360 を merge (main = 2d3de1a)。stack は 2d3de1a へ載せ直し中 (#365 は #376 の手書き accepts_tab forward を全撤去、codex 高 0。#371 段の条件 = focused_accepts_tab も modal を含む focus の木を walk)。stack の目視は K1-K5 / M1a / 4d / 8 済み、残り T1 (agents terminal の Tab) と M1b。**user 決定 (a11y)**: bridge を既定で有効 + AT 不在の間は木を作らない遅延化 / opt-out = App::without_a11y_bridge() / with_a11y_bridge() は 0.1.0 前に削除 / accesskit_unix 0.24 更新を別 PR で先に (0.24 は IsEnabled で起動 → 各 desktop の既定を確認)。背景: with_a11y_bridge を呼ぶ所が example と外部 4 app で 0 件 = 公開時点で普通の app は screen reader から見えなかった。a11y 目視の手順: accesskit_unix 0.21 は ScreenReaderEnabled を待つ → gsettings で true にすると GNOME が Orca を自動起動、終わったら gsettings と org.a11y.Status 2 つを false に戻す。R2 の text-input 経路は merge 条件にせず prerelease_checks.md の P1 へ。
**2026-11-30 夕 追記**: 続けて #365 / #369 / #371 / #375 / #377 / #370 (+ pdfview #11) を merge (GUI_kit main = 68cc585、今日 12 本)。#359 は残り (TextArea / CodeEditor / ListView の key gate = P7 公開前必須、TextArea の with_accepts_tab) だけの新 PR に作り直し、raise 時に close。**user 決定 (b_decisions_status_2026-11-30.md の Q1-Q13 全部推奨)**: #362 文面 OK / per-window close hook を入れ他 window の文書にも聞く / non_exhaustive は 28 型の表 + Decorations + #369 の a11y enum 4 つ + AccessibleNode・TextRun、AccessibleRole 統合 / P4 virtual node bounds は後の非破壊 PR / dead code と devtools feature 削除 / 参照 0 docs を archive / prelude に Keysym・KeyState・KeyEvent / accepts_text_input 既定 false + ime_enable_request 削除 / TerminalWidget IME は公開前 / FilePicker・keyed CanvasView を初期 focus 対象 (pdfview 目視つき) / Open dialog の初期 focus を公開前に直す / text-input 経路 R2 目視は方法を調べてから / agents dead_code 別 PR・fmt、clippy 公開後、Orca 実測は a11y 2 PR でまとめて。公開前の確認リスト = workspace/guikit-public-release/prerelease_checks.md (P1-P8)。運用の学び: merge のたびに main が動くので、CI env は merge 直前の main の上で流す (merge-tree で head の tree と一致を確かめてから merge)。
**2026-11-30 終業 (work-PC)**: GUI_kit main = 840fa0a4 (今日 18 本 merge: #378/#379/#380/#376/#382/#360/#365/#369/#371/#375/#377/#370/#383/#362/#384/#385/#386/#387)、agents main = 94869bc (#8/#9/#10)、pdfview master = cac5e28 (#11)。open PR = #389 (PR-B = IME の範囲、draft、CI env 40 緑、目視待ち) / #388 (accesskit 0.25、draft、無実と確定、a11y の id 安定化の後に再計測で ready) / #381 (列の最後、release notes の前)。**明日の初手 = user の close hook A/B 回答 (推奨 B、close_hook_A_or_B_decision.md)**。**発見 (11-30)**: 今の main で、key の無い a11y node (title bar と 3 button、FormLayout の label、TextArea の run) が毎 frame 新しい id になり、#375 の初期 focus による継続描画と合わせて screen reader の木が churn (idle 10 秒で defunct 約 4000、名前が空・Unknown object)。#369 + #375 の組み合わせが原因、accesskit の版は無関係 (m840 で確定)。修正 = track2/a11y-stable-ids (未 push、CI env 前)。計測法: dbus-monitor で a11y bus の Cache / Event.Object の signal を idle 10 秒数える (AT-SPI の木の安定性の実測に使える)。close hook は codex 4 回で毎回新しい経路に高 → A/B を user 判断へ。IME の遅れた commit (#360 から既存) は世代の設計 v2 待ち、Q8 の範囲だけ PR-B として先行。
