# Handoff 2026-11-19 (work-PC): 週末停止 — GUI_kit 公開準備 (今週 27 PR merge、open 14 本は目視と判断待ち)

## セッション概要
- 今週 (11-12〜11-19) は GUI_kit の公開準備を進め、main に 27 PR を merge した (#341〜#374、origin/main = **bbec719**)。
- **まだ公開していない**: GitHub の repo は PRIVATE、crates.io にも未 publish。公開 (repo の public 化と publish) は取り消せないので user の操作。
- 停止時点: cargo 0 本、boss1 と worker 3 人は待機、df 107G。未 push の作業は下の「local だけの branch」にまとめた。
- **来週の初手 = `workspace/guikit-public-release/morning_brief_2026-11-19.md`** (A 目視 / B 判断 / C 再起動 / D 下書き)。この file を含む workspace/guikit-public-release/ は **git 管理外 (work-PC の local だけ)**。

## 今週 merge したもの (GUI_kit)
| 日付 | PR | 内容 |
|---|---|---|
| 11-12 | #341 #342 | kit の feature 配線 / xdg-shell v3 未満で popup の reposition を出さない |
| 11-16 | #343〜#353 | 既定の title bar、popup 修正 3 件、docs 正本化、workspace/ 剪定、fmt、rustdoc、doc job 必須化、転送漏れの probe、kit の re-export、CI 全 job 緑 |
| 11-16 | #357 #358 #361 #363 #364 #366〜#368 | MSRV 1.89 + Cargo.lock 管理、内部 module 23 個を pub(crate)、README / tutorial、doctest を CI で |
| 11-17 | #354 #355 #356 #372 | CPU 描画の R/B 入れ替わり、子 visitor と walk 一本化、IME Enabled/Disabled + WidgetEvent non_exhaustive、2 枚目以降の window に入力 (WindowId、BREAKING) |
| 11-18 | #373 (23a25ba) #374 (bbec719) | DnD の座標を client 座標に、2 枚目以降の window に既定の title bar (Decorations::AppDefault、BREAKING) |

他の repo: testruct #113〜#117、notepad #1、settings #22、freecell #1 (lock の追従)。

## open の PR と merge の順 (11-19 時点の head)
| 順 | PR | head | base | merge の条件 |
|---|---|---|---|---|
| 1 | #378 CPU 描画の border / focus ring / 影、RenderBackend の黙った既定を削除 (BREAKING) | 8c497f1 | main | 目視 CPB (cpb-before/after-* 8 本)。golden 4 本は user 目視 OK で bless 済み |
| 2 | #379 vk_pipeline / vk_renderer 内部化、VulkanDirect を不透明に、Renderer non_exhaustive (BREAKING) | 4e9d769 | #378 | 目視なし。#378 の後に base を main へ |
| 3 | #380 影を shadow_color で描く (案 A = 0.4 黒を保つ) | 372bb75 | #379 | GPU の目視は再起動の後 |
| 4 | #376 Shift+Tab (ISO_Left_Tab) と accepts_tab + **agents#8** (3dd41d8) | e8deeb4 | main | 目視 S1 (`s1-376-378-pr1_a11y_check` で青い輪が Shift+Tab で戻る)。同日、#376 が先 |
| 5 | #360 IME の宛先 | 3981b30 (統合木 local/360-on-bbec719 = 975c1f9 で CI env 緑) | main | 目視 R1〜R5 (ime-* 4 本、975c1f9 で作り直し済み) |
| 6 | stack #365 → #369 → #371 → #375 | 218859f / 98d398b / 52d7028 / fadbb8d | 連鎖 | 目視 (stk-* / ifv-*、作り直し済み)。#365 は **agents#7** (d9c07a5) と対 |
| 6' | #370 key gate 残り + **pdfview#11** (875eb3e) | 72a5d5c | #365 | 同日、#370 が先 |
| 6'' | #377 a11y の bounds を window 座標に | ae45170 | #369 | 目視なし |
| - | #362 publish の flag と license / description | b071967 | main | user 判断 B-1 (本文の文面) |
| - | #359 Tab の opt-in | b049d0f (local の載せ直し 8982ca7) | main | #376 と stack の後に載せ直し |
| 最後 | #381 wl_pointer.leave で press を終える | fb87be6 | main | 目視なし、内容 OK。**列の最後** (今 main を動かすと他の CI 済みの木が全部やり直し) |

- 各 PR の merge 前に、その時の main との統合木で CI env 42 本 (tmp/ci-env-all.sh) を流す。
- binary と元の commit の表 = morning brief の A 欄の下と `~/Documents/vis-bin/MANIFEST-20261118.md`。

## local だけの branch (未 push、どれも CI env 42 本緑)
| 判断 | branch / head | 上に載る物 |
|---|---|---|
| B-6/7/8 dead code 削除 | local/deadcode-on-bbec719 = 18c6cad | main bbec719 |
| B-9 non_exhaustive (a11y 以外 11 型) | track2/non-exhaustive-a = 898e649 | main bbec719 |
| B-10/11 a11y の型 + AccessibleRole 統合 | local/nonexhb-on-98d398b = b0c03f7 | #369 |
| B-2/3 per-window close hook | local/pwc-on-52d7028 = c95c547 | #371 |
| B-12 agents の dead code | agents chore/remove-dead-code = 420f876 | agents main |
| docs | docs/release-notes-0.1.0 (cb76701)、docs/ai-quickstart (81d2d72)、docs/crate-rustdoc (a9f958f) | stack の merge 後に raise |

## user 待ち (来週)
1. 目視 (morning brief A の順): #378 CPB 8 本 + #376 S1 → #360 → stack → #375
2. 判断 (morning brief B): 1〜16 の未回答、9b (Decorations に non_exhaustive)、20 (IME 範囲の U1 と debug log)、21 (App::ime_enable_request の削除)、22 (terminal の日本語入力を公開前に入れるか)
3. **再起動** (C): 11-17 06:55 に NVIDIA の userspace が 580.178 に上がり、kernel module は 580.173 のまま → Vulkan が llvmpipe → CPU に fallback している。再起動で直る見込み。止める時刻 = A-1 の後か 09:30 の早い方
4. 下書き 5 本の raise の OK (D)

## 11-18 の user 決定
- RenderBackend の黙った既定 (border / shadow / rounded / gradient 4 種 / apply_blur) を削除し実装必須に
- SdfRectInstance に shadow_color の field (#379 で内部の型になったので API 変更でなくなった)
- vk の内部化 P1+P2+P3 (vk_rect_smoke と vk_window の example は削除)
- 影の濃さは案 A (0.4 黒を保つ、button の glow は theme の色)
- IME は text 入力の widget に focus がある時だけ有効 (GTK と同じ形)。#360 の merge 後に別 PR、設計 = ime_focus_scope_design.md v0.2

## 未着手の作業 (公開まで)
- DnD 案 2 (walk で bubbling、旧 3 hook を改名、BREAKING): #365 の merge の後。設計 = dnd_walk_routing_design.md v0.7
- IME の範囲の実装、terminal の日本語入力 (判断 22 次第)
- CHANGELOG の Unreleased を 0.1.0 の release notes に書き直す (下書き = public_release_remaining_draft.md、docs/release-notes-0.1.0)
- SECURITY.md / CONTRIBUTING.md / issue の雛形、building-apps.md の古い所 3 つ
- 0.1.0-rc で空の環境 10 分テスト → 公開 (user の操作)

## 技術要点 (再発見コスト削減用)
1. **focus ring が見えない真因**: CpuBackend が fill_rounded_rect_with_border を override せず、trait の既定が border を捨てていた。GPU では出るので、CPU fallback の機械でだけ露見。golden と HAYATE_SCREENSHOT も CPU なので、headless の確認では見えなかった。#378 で直した
2. **key は届いているかを WAYLAND_DEBUG=client で切る**: wl_keyboard.key の到着と、その後の wl_surface.attach / commit (再描画) を見れば、入力側か描画側かを cargo なしで切れる
3. **IBus は修飾なしの全 key を先に取る**: かなの状態だと checkbox の Space が Mozc に取られる。app だけ IBus を切るには IBUS_ADDRESS=unix:path=/nonexistent で起動 (stderr に input path: text-input)
4. **xdg_toplevel.move の後は release でなく leave が来る**: App が press を持ち続けていた (#381)
5. **oomd の監視対象は user@1000.service** (Memory Pressure Limit 50% / 20s)。cargo の scope の page cache 回収の圧が親に出る。examples の kit で scope avg10 が最大 55、親 full が最大 37 (kill なし)。cargo-peak.sh に親の値の記録、見張り (親 full 40 が 5 秒で cargo の scope を止める)、memory.stat / vmstat の 1 秒標本、CARGO_PEAK_MEMMAX を入れた。examples の 2 job だけ MemoryMax 12G を次の 3 run で試す (案 A、承認済み)
6. **ci-env-all.sh は自前で flock を取る**: 外側で flock を重ねると自分待ちで止まる (11-18 夜に 2 時間停止)。印 CI_ENV_LOCK_HELD と祖先の検出で二重取得を防ぎ、5 分超の待ちで持ち主を log に出す形にした。examples は package ごとに分けて job は 42 本
7. **目視の binary は「merge される形」で作る**: PR の head が古い base の上だと、main に入った変更 (今回は #373 / #374) が binary に入らない。作り直しは統合木か追従後の head で、元の commit を MANIFEST に書く
8. **pkill -f は自分の shell を殺す**: command line に名前が入るため。pkill -x か PID で

## 環境のメモ
- GUI_kit の作業 tree (~/Documents/GUI_kit) の local main は b27dd72 のまま (origin/main は bbec719)。worktree は 27 個あり、target は都度消している (再生可能な物の削除は user の恒久承認)
- この repo (Claude-Code-Communication) の PC 間の同期は remote `userfork` (revivals47/Claude-Code-Communication)。`origin` は upstream (Akira-Papa) なので push しない
- 目視の binary = ~/Documents/vis-bin/ (旧版は old-*、目視の後に消す)

## memory mirror (home-PC 向け)
今週 work-PC で新規または更新した memory は下の 4 file。本文をそのまま写す (verbatim)。

### memory/feedback_regenerable_deletion_ok.md

````markdown
---
name: feedback-regenerable-deletion-ok
description: 2026-11-17 user 恒久承認: 再生可能なもの (cargo target、vis-bin の binary、未 push の作業が無い一時 worktree) は確認なしで削除してよい
metadata:
  type: feedback
---
2026-11-17 夜、user「容量に関しては再生可能なものは削除してOKです」(夜間自走の指示と同時)。

**Why:** ディスク 233G で cargo target が 1 個 30-45G、毎回の削除確認が作業を止めていた (11-17 日中に 8 回確認)。

**How to apply:** target / 目視用 binary / 未 push の commit・stash の無い一時 worktree は、cargo 不使用と git status・push 済みを確認してから削除し、df と一緒に事後報告。未 push の commit や stash を持つ worktree、repo そのもの、user のデータは従来どおり確認する。関連 [[reference_work_pc_disk_target_bloat]] [[feedback_merged_branch_deletion_delegated]]

````

### memory/reference_user_machine_16gb_oom.md

````markdown
---
name: User machine has 16GB RAM, OOM-prone under parallel rustc
description: 2026-04-28 ユーザー共有。16GB RAM 構成。CPU は十分だが rustc + 4 tmux Claude pane + 自セッションで OOM クラッシュ実例あり。並行 cargo test --all-targets は要分散
type: reference
originSessionId: c054fc13-9497-44a9-b4e8-c96d60187076
---
ユーザーマシンは RAM 16GB のみ搭載。CPU は rustc 用途で十分、メモリだけが律速。

**Why:** 2026-04-28 セッションが途中クラッシュ、本人が「メモリ不足だろう、16GB しか載せてない」と root cause を共有。rustc は CPU 余裕でもメモリは食う。

**How to apply:**
- 4 worker (boss1 + worker1/2/3) が同時に cargo test --all-targets --no-fail-fast を走らせると合計 4 worktree × 数 GB = OOM 直撃。並行 dispatch では検証コマンドの起動タイミングを分散させる
- 規範化済 cargo test --all-targets --no-fail-fast (memory: feedback_cargo_test_no_fail_fast.md) はトラックごとに必須だが、boss1 から 3 worker 同時 GO は避け、報告受領 → 次 worker GO の逐次運用 or 「cargo check で先行確認 → cargo test は順次」二段運用が安全
- ローカル開発で `cargo test --all-targets` より `cargo check --all-targets` を先打ちする方が早く軽い (test バイナリ link を省略)
- tmux multiagent ペイン 4 個 + president ペイン + Claude Code 自セッション = 6 Claude プロセス常駐。Claude 1M context 利用時はベース 1-2 GB、Opus フル context だと 4-6 GB に伸びるので残り余裕は数 GB しかない
- **cross-track cargo lane 明示ハンドオフ** (2026-06-18 実証、PRESIDENT track-dtp ルビ ↔ boss1 fix tracks ②#277/③#278 が別 worktree で並走): 2 つの独立トラックが同一 16GB 機で cargo を要する時、cargo lane は常に一方のみ active。受け渡しは agent-send.sh の明示 ack で行う = cargo 専有側が「全 cargo 完了」ack を送る → 受領側が cargo 起動。cargo 完了の境界 (build+test+clippy 全部終わった時刻) を ack に明記し再開 trigger 化。**非 cargo 作業は並行可** (commit/PR/merge/git worktree add・remove/grep/edit は cargo lane を消費しない → lane 専有中でも先行できる)。rebase 自体も非 cargo なので先行可、rebase 後の verify だけ lane 取得。この session で ~6 回ハンドオフ (②verify / ルビverify / rebase後verify / review-fix / ③verify) を contention ゼロで回せた
- クラッシュ後の復帰は worktree commit + memory + ログから状態復元可能 (実例: 2026-04-28 復帰成功)
- ハード増設提案は不要 (ユーザー認知済の制約)

**2026-11-12 追記 (oomd の実態)**: 18:08 の全落ちは systemd-oomd が原因。発動条件は user@1000.service 全体の memory pressure が 50% を超えて 20 秒続くこと (Ubuntu 既定)。今回は 78% で、使用量が最大の tmux scope と init.scope が kill され、GNOME のセッションごと消えた。cargo は flock (tmp/cargo.lock) と -j1 で 1 本だけ動いていた。build の Max RSS は 1.5GB で、cargo の並行が原因ではない。切り分けは journal の "Killed ... due to memory pressure" の行と、target の mtime で行った (推定 2 回を外した後に実測で確定)。28 コア / swap 4G。対策: oomd を 80% にする案は user が保留し、swap の増設を user が検討中。それまでは cargo を 1 本ずつ動かし、headless sway と cargo を同時に動かさない。

**2026-11-16 追記 (2 回目の全落ち)**: 19:13 に oomd がセッションごと kill。ken (Mac 側) の報告では tmux 内の cargo が 12.5G (worker1 の PR 354 CI env 全 job 測り直し中と推定、未検証)。flock + -j1 運用でも起きた → -j1 が全経路に効いていなかった可能性。user 指示で ~/.cargo/config.toml に [build] jobs = 8 を新設 (それまで config 不在) + 「cargo は同時に 1 班だけ」を CLAUDE.md に明文化。各 cargo 前に free -g、available 10G 未満なら始めない。test 実行は RUST_TEST_THREADS も絞る。
**11-16 追記 2**: jobs=8 の cold build (1.89、test --no-run / build --examples) で cgroup anon 8.07-8.12G を実測 (warm だと 2.7G で判断材料にならない)。user 承認で jobs=6 に変更。cargo は systemd-run --user --scope -p MemoryMax=9G -p MemorySwapMax=0 で包む (tmp/cargo-peak.sh)。
**11-16 夜 確定**: jobs=6 の cold (1.89 test --no-run、workspace 全 test bin の並列 link) で anon 最大 5987MiB (jobs=8 は 8.1G)。上限 9G に対し余裕約 3G → jobs=6 確定。cold 2 toolchain で disk 約 35G 消費。

## 2026-11-17 15:08 3 回目 (MemoryMax 9G の scope でも発生)
- #360 の CI env の `build --locked --workspace --examples` (jobs=6、cargo-peak.sh で MemoryMax=9G)。anon は小さいが 200MB 級 debug example の並行 link で scope が上限に張り付き、scope の pressure avg10 87%。親 user-1000.slice の pressure が 50%/20s を超え、oomd は pgscan の多い tmux-spawn scope (worker2/3 の pane) と GNOME System Monitor を kill。cargo の scope ではなかった。
- 教訓: MemoryMax は anon 暴走は止めるが、上限内の回収 stall は親の PSI に積まれ oomd の kill を防げない (推論、journal の数値と整合)。user 単位の cgroup では ManagedOOMPreference=avoid は効かない見込み (root 所有でないため、未検証)。
- 対策 (PRESIDENT 決定): link の多い job は -j 2、cargo-peak.sh で scope の memory.pressure も記録し avg10>30 なら -j 1。systemd の閾値変更は user 判断で保留。

````

### memory/feedback_ci_verify_full_env.md

````markdown
---
name: feedback_ci_verify_full_env
description: CI 関連のローカル検証は ci.yml の env (workflow 全体の RUSTFLAGS 含む) と各 job のコマンド・feature 組合せを丸ごと再現する
metadata:
  node_type: memory
  type: feedback
  originSessionId: 5475969c-7158-4852-a732-3efd57f50abf
  modified: 2026-11-16T09:09:24.347Z
---

CI に関わる検証 (job を必須化する、CI の green を主張する等) は、ci.yml の workflow 全体の env (例: RUSTFLAGS=-D warnings)、job ごとの env (例: RUSTDOCFLAGS)、各 job のコマンド、feature matrix を丸ごと再現してローカルで実測する。部分的な env や `cargo check --all-targets` 1 回で代用しない。

**Why:** 2026-11-16 GUI_kit #349 (rustdoc 修正) で、RUSTDOCFLAGS だけ付けて cargo doc を測り「exit 0」と報告した。実際は workflow 全体の RUSTFLAGS=-D warnings が doc の前に走る rustc にも効き、既存の dead code (draw_vertical_layout) で exit 101 になった。doc job を必須化する PR の段階で初めて判明した。この repo の Actions は credit 不足で実際には走らない ([[reference_github_actions_no_credit]]) ので、ローカルでの再現が唯一の検証になる。PRESIDENT がこれを標準として指示した。

追記 2026-11-16: GUI_kit は Cargo.lock を gitignore しており、CI には lock が無く毎回最新の依存に解決する。worktree に残った古い lock (7 月製) のまま測ると依存の版が CI と違い、cargo-deny の advisories の結果まで変わった (PR 354 で worker1 が発見)。CI 再現の前に、古い lock を `Cargo.lock.stale-日付` へ mv で退避し、flock の下で `cargo generate-lockfile` で作り直す。layer-boundary に必要な rg と cargo-deny 0.20.2 は `tmp/ci-tools/` に置いてある (gitignore 済み)。

**How to apply:** CI 系の dispatch には「ci.yml の env を丸ごと再現し、job ごとのコマンドと結果 (exit code、error 全件) を表にする」を必ず書く。cargo は flock + -j1 ([[reference_user_machine_16gb_oom]])。PR 本文にはローカルで実行したコマンドと結果を載せる。

## 2 回目 (2026-11-17): 人が書いた job 一覧から cargo doc が抜けた
- #371 の「CI env 全 job 緑」報告に doc job (cargo doc --workspace --no-deps, RUSTDOCFLAGS -D warnings) が入っておらず、#369 の private_intra_doc_links 2 error を見逃した。初期 focus の cargo で発覚。
- 対策 (PRESIDENT): ci.yml から job とコマンドを機械で抜き出して流し job ごとの exit を表で出す script を作り、CI env 全 job はそれで流す。報告に「ci.yml の job 数 = 流した job 数」を含めさせる。
- 2026-11-17 script 完成: Claude-Code-Communication/tmp/ci-env-all.sh (+ ci-env-all.py、手順 workspace/guikit-public-release/ci_env_all_howto.md)。対象 worktree の ci.yml を展開し抜け検査 → flock + cargo-peak で流す。main は job 10 / 単位 40 / command 41。古い base の branch は main と merge した worktree で流す。

````

### memory/project_guikit_public_release.md

````markdown
---
name: project_guikit_public_release
description: GUI_kit 公開イニシアチブ (2026-11-12 起動) — 他人に使ってもらう toolkit として GitHub public + crates.io 0.1.0。user 確定事項と Phase 構成
metadata:
  node_type: memory
  type: project
  originSessionId: 64efadc0-5c10-4b2f-97ff-938b6034602d
  modified: 2026-11-12T06:10:32.910Z
---

**2026-11-12 (work-PC) user 確定**: GUI_kit を「他の人に使ってもらう toolkit」として公開する (ブログ添付のソース公開ではない)。

- 公開 crate = **hayate-platform + hayate-kit の 2 本のみ**。hayate-ui (deprecated shim) は公開しない → 残 consumer 移行が前提。
- **既定ウィンドウに標準タイトルバー** (App::new 既定 Borderless をやめる API 挙動変更) を user 承認。
- git 履歴・コミットメールは **そのまま公開で OK**。gitleaks v8.30.1 で全履歴 1204 commit + working tree = no leaks (2026-11-12)。
- 報告窓口 = **GitHub Issues** (user「ISSUE に来るなら問題ない」)。コミットメールは noreply 化せず現状維持。Phase 2 で SECURITY.md (GitHub private vulnerability reporting 案内) + CONTRIBUTING.md + Issue テンプレート (distro/GPU/compositor 記入欄) を追加。
- public 化 / crates.io publish は **user 操作** (取り消し不能のため)。

**Why:** 4 か月停止明けの再開で user が公開を提起。codex 外部開発者監査の判定は「今日は使わない」= 入口の不備 (README Hello World が compile 不能 = TextWidget 不在 / hayate-kit が platform default-features を切らず CPU-only 不成立 / 既定窓にタイトルバー無し) が主因で、設計欠陥ではない。

**How to apply:** Phase 1 = 入口修正 (feature 配線 → 既定 chrome (設計先行) → Quick Start/導入表) / Phase 2 = 剪定 (workspace/ 等を private archive へ) + docs 正本化 + hayate-ui 移行 / Phase 3 = CI matrix・docs.rs・MSRV / Phase 4 = 0.1.0-rc で空環境 10 分テスト。監査原本 = Claude-Code-Communication/workspace/guikit-public-release/ (codex_j3_adoption_report.md ほか)。公開物の判断では「外部者が初見で迷うか」を基準にし、内部用語 (L0/L1/L2・K16・dispatch 等) を公開 doc に出さない。関連 [[project_testruct_public_release]] [[reference_gui_kit_external_audit_2026-06-16]]

**2026-11-12 追記 (進捗)**: Phase 1 は #341 (feature 配線) と #342 (popup の v3 gate) が merge 済み。PR-3 = #343 (既定タイトルバー、popup の click が約 31px ずれる件の修正込み) は、user の GNOME 実機目視を待ってから merge する。後続の未 push: track3/dropdown-paint-popup-gate、track2/popup-dismiss-fix (base は PR-3)。詳細 = Claude-Code-Communication/docs/handoff-2026-11-12-week-close.md

**2026-11-16 追記 (work-PC)**: user の GNOME 目視を経て #343 / #344 / #345 を merge、続けて資料の正本化 #346 も merge (main = 806b974)。Mac 側から外部レビュー 2 便が届いた (workspace/mac-review-2026-11-16/)。user 承認済みの順番 = workspace/ 剪定 PR (保全済み = workspace/guikit-archive/) → kit の見本 11 本を kit だけで書き直す → AI 向けの入口 1 枚 → 資料のコード例を CI でビルド → 子 widget への転送漏れを黙らせない仕組み (設計先行) → 巨大ファイル分割 (backlog)。main で cargo fmt --check が失敗している件 (#344/#345 起因) は fmt PR で修正中。
**2026-11-16 user 決定 (転送漏れ)**: 段階 0 の実測で漏れを確定 (window 系 8 型 / StyledWidget 4 method / focus・a11y・DnD から見えない 11 型)。user は案 A を採用 = 公開前に Widget trait を破壊的に変更し、子の宣言を visitor 1 本にして framework が子を歩く。update の順は親が先 (pre-order。in-tree 25 件中、順序に依存するのは ReactiveList だけで、親が先)。実装の前に設計を確定 → codex → PRESIDENT 合意。段階 PR (trait 追加 → widget 移行 → 旧経路削除)。
**2026-11-16 user 決定 (Cargo.lock)**: root の Cargo.lock を repo で管理する。更新は週 1 回と公開直前に、手作業で cargo update の PR を作り、CI env の全 job で gate する。dependabot / renovate は Actions の credit が戻ってから再検討。MSRV は宣言 1.85 に対し、依存 (cosmic-text 0.18.2 など) が 1.89 を要求している見込みで、実測した値に宣言を合わせる (resolver 3 もあわせて判断)。

**2026-11-16 夜の user 決定 (oomd 再起動後)**: WidgetEvent に non_exhaustive (#356)。cargo jobs=6。hayate-platform は「kit と widget 作者のための低い層」として公開し、未使用の内部 module 23 個を pub(crate) (Vulkan 低層は公開のまま)。使用 0 module は pub(crate) にとどめ削除は別判断。PRESIDENT 判断: IME 閉じた popup 宛て Commit は捨てる / modal 表示時は変換中文字を捨てる / 公開前必須 = IME 宛先修正・key gate 残り 3 件・modal の a11y (PR-2b 直後)・ci-msrv-locked (#358 land)。同日 merge 一覧 = workspace/guikit-public-release/merge_pairs.md (agents↔PR-2a、pdfview↔key gate)。新世代 6 repo は全部 path 依存 → 手元 GUI_kit 更新は要注意。

**2026-11-19 週末停止 (work-PC)**: 今週 GUI_kit main に 27 PR merge (#341-#374、main = bbec719)。open draft の merge 順 = #378 CPU border → #379 vk 内部化 → #380 shadow 案 A / #376 + agents#8 (S1 は s1-376-378 binary で ring 目視) / #360 / stack #365→#369→#371→#375 (#370 は pdfview#11 と同日、#377 は #369 後) / #381 は最後 (main を動かすと他の CI 済み木が全部やり直し)。11-18 の user 決定: RenderBackend の黙った既定を全削除 / SdfRectInstance に shadow_color / vk_pipeline・vk_renderer・VulkanDirect を内部化 + Renderer non_exhaustive / 影は 0.4 黒 (案 A) / IME は text 入力 focus 時のみ (#360 後の別 PR)。発見: 11-17 06:55 の NVIDIA userspace 更新で kernel module と不一致 → Vulkan が llvmpipe→CPU fallback、CPU が border/影を黙って捨てていた (focus ring 不可視の真因)、再起動待ち。次週初手 = morning_brief_2026-11-19.md (A 目視 4 段 / B 判断 / C 再起動 / D 下書き 5 本)。
**2026-11-19 夜 boss1 追記**: B の下書き 5 本は未 push の local branch で今の main / 新 stack の上に載せ直し済み (CI env 42 本緑): local/deadcode-on-bbec719 18c6cad / track2/non-exhaustive-a 898e649 / local/nonexhb-on-98d398b b0c03f7 / local/pwc-on-52d7028 c95c547 / agents chore/remove-dead-code 420f876。目視 binary 16 本は今の head で作り直し済み (vis-bin/MANIFEST-20261118.md)。tmp/ci-env-all.py は lock の二重取得防止 + examples の package 分割 (42 本) + examples だけ MemoryMax 12G (案 A 試験中、3 run で dirty/writeback/pgscan を見る)。tmp/cargo-peak.sh は親 user@1000.service の full avg10 > 40 が 5 秒で scope を止める見張り付き (oomd = 50% / 20s)。外側から flock tmp/cargo.lock を付けて ci-env-all を呼ばない (11-18 に 2 時間の自分待ち)。

````

MEMORY.md の該当行も更新した (GUI_kit 公開イニシアチブ、16GB RAM、CI 検証、再生可能なものの削除)。
