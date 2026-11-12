# Handoff 2026-11-12 (work-PC): 週末停止 — GUI_kit 公開 Phase 1 + testruct P1 互換

## セッション概要
- 18:08 に OOM でエージェント全体が落ちた。再起動して復旧してから、作業を進めた。
- 22:15 に boss1 が全 worker を停止させた。cargo も sway も動いておらず、未 commit の変更も無い。WIP は worker1 の 1 件だけ (未 push)。
- user (ken) は不在なので、sudo と実機での目視が必要な作業は来週に回した。

## 着地 (merge 済)
| repo | PR | main HEAD | 内容 |
|---|---|---|---|
| GUI_kit | #341 | ffb6650 | kit の feature 配線。CPU-only 構成が成立する |
| GUI_kit | #342 | b27dd72 | xdg-shell v3 未満では popup reposition を出さない gate (sway 1.9 の crash を修正) |
| testruct | #115 | 5b3db28 | P1 PR-A: 文書骨格 5 型と PageSize::Custom で未知キーを保持する。test 602/0/4。Mac 正典を含む fixture 13 件で、保存 bytes が導入前と一致 |

## 進行中 (来週の再開点)
| # | track | worktree / branch / HEAD | 状態 | 次の一手 |
|---|---|---|---|---|
| 1 | **PR-3 既定タイトルバー** (GUI_kit #343) | GUI_kit-track2 / track2/default-chrome / b11c28c | push 済み、test 緑、popup の click が約 31px ずれる件を修正済み (03fa862) | **user が GNOME 実機で目視** (手順 = workspace/guikit-public-release/pr3_sway_recheck.md の末尾。Dropdown の 3 行目を押して 3 行目が選ばれるか、keyboard 操作) → merge |
| 2 | **map 順の固定** (testruct) | testruct-track1 / track1/deterministic-map-order / 48a0088 (wip、未 push、base 5b3db28) | 3 field を BTreeMap にし、test を追加済み。build/test は未実行 | cargo GO → digest の記入 → 正式 commit → codex → push / PR |
| 3 | **Dropdown の popup 上書き描画** (GUI_kit) | GUI_kit-track3 / track3/dropdown-paint-popup-gate / e0d5656 (未 push) | codex 再査読: 高 0、中 0、低 3 | 低 3 件 (App 本番結線の test 不在 / ContextMenu の test が gate の削除を隠す / test-support が外部から見える) は、対応するか backlog にするかを判断 → push / PR。GNOME での目視は PR-3 と一緒に |
| 4 | **popup dismiss / tick 順序** (GUI_kit) | GUI_kit-track2 / track2/popup-dismiss-fix / c33b69d (未 push、base = track2/default-chrome) | test 2655/0/5、sway で再生成 0・残 object 0。PR 本文の下書き = workspace/guikit-public-release/popup_fix_pr_body_draft.md | codex 査読 (b11c28c..c33b69d) → push / PR。GNOME・Escape・focus 喪失・複数 window は未検証 |
| 5 | **PDF の bytes が実行ごとに変わる可能性** (testruct、未検証) | — | 未着手 | map 順の PR の後で、同じ文書を 2 回出力して bytes を比べる実測から入る |

順序の制約: #4 は #1 の上に乗っている。#1 を merge したら #4 を main へ rebase する。

## user (ken) 待ち
1. PR-3 (と Dropdown の修正) を GNOME 実機で目視する
2. swap の増設を検討する (oomd の閾値を 80% にする案は user が保留)
3. map 順: styles / assets が 2 件以上入った文書を Mac で保存し、キー順を実ファイルで確かめる (user@Mac の live-verify 項目)。compatibility1 の旧経路で大文字 UUID の key の順序がずれる件も同じ (未検証)

## 来週の再開時にやること
- #115 の remote branch track1/unknown-fields-all を、MERGED を確認してから削除する
- 完了報告ルールを全 worker に周知する: 完了報告は agent-send.sh boss1 で送り、あわせて tmp/workerN_done.txt を作る。boss1 は、確認依頼を必ず agent-send.sh president で送る (pane に書くだけにしない)
- GUI_kit-track2-pr5 の worktree (target 13G) を削除するかは、user の確認待ち

## 技術要点 (再発見コスト削減用)
1. **OOM の正体は oomd の pressure 判定**: systemd-oomd が、user@1000.service 全体の memory pressure が 50% を超えて 20 秒続いた時点で発動する (Ubuntu の既定)。今回は 78% だった。kill されたのは使用量が最大の tmux scope と init.scope で、GNOME のセッションごと終了した。cargo は flock と -j1 で 1 本だけ動いていた。build の Max RSS は 1.5GB で、ビルド単体では説明がつかない。原因は推定 2 回 (並行 build → doctest) を外した末に、target の mtime を実測して確定した。この PC は 28 コア / 16GB / swap 4G
2. **cargo の運用**: cargo は 1 本ずつ (flock は tmp/cargo.lock、-j1)。headless sway と cargo も同時に動かさない。merged doctest (edition 2024) は crate ごとに 1 binary なので、doctest は OOM の原因にならない
3. **popup の座標系**: popup_request は with_translate(b, b+csd_h) の下で surface 座標になる。そのため on_popup_configured の geometry は、平台層の 1 か所で client 座標に逆変換する (03fa862)。widget 側で補正しない
4. **Custom chrome は xdg-decoration の ServerSide に追随しない**: 意図的な部分準拠で、PR-3 本文と doc に明記した。SystemLike だけが追随する
5. **testruct の比較基準**: worktree 間で target を共有すると、別 worktree の lib にリンクされる可能性がある。baseline は「Compiling 行の path」と陰性対照の 2 つで検証した
6. **walker の分岐到達表**: REACHED (到達する入力) と PENDING を test で突合する。PR-B/C で分岐を PENDING から外すときは、到達する入力を同じ PR で足す

## memory mirror (home-PC 向け)
work-PC の memory で更新したもの: reference_user_machine_16gb_oom.md (oomd の節を追記)、project_guikit_public_release.md (進捗の節)、project_testruct_public_release.md (P1 の節)。追記した本文は各 file の末尾にある「2026-11-12 追記」の節と同じなので、home-PC には verbatim で写すこと。
