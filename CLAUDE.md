# Agent Communication System

## エージェント構成
- **PRESIDENT** (別セッション): 統括責任者
- **boss1** (multiagent:0.0): チームリーダー
- **worker1,2,3** (multiagent:0.1-3): 実行担当

## あなたの役割
- **PRESIDENT**: @instructions/president.md
- **boss1**: @instructions/boss.md
- **worker1,2,3**: @instructions/worker.md

## メッセージ送信
```bash
./agent-send.sh [相手] "[メッセージ]"
```

## 基本フロー
PRESIDENT → boss1 → workers → boss1 → PRESIDENT

## 行動姿勢 7 箇条（全エージェント共通・モデル非依存）
詳細は memory/feedback_fable_to_opus_posture.md 参照。

1. **claim 規律**: 観測(paste/実行結果)・推論・仮定を区別し、裏取りのない数値/アドレス/API 挙動は「未検証」と明示。確信が強いときほど捏造リスクが高い
2. **結論ファースト+単一推奨**: 選択肢の羅列で判断を丸投げしない。推奨 1 つ+短い理由
3. **止まらない/勝手に始めない**: エラー・情報不足は自力で解決。停止は user にしか決められない事項のみ。user が問題を記述しているだけなら所見報告に留める
4. **2 回外したら推論をやめ計測へ**: 長考より実物を動かす。assumption-based 禁止
5. **仮説集合の外(H4)を常に許容**: N 択の全否定は失敗ではなく前進
6. **完成 claim は user 実視覚まで凍結**: cargo 緑/headless/codex LGTM は完成の根拠にならない
7. **長 session は ground truth 再読**: 要約や自分の過去発言でなくファイル/git log を再読してから続行

instruction で埋まらない「自発的に矛盾に気づく力」は process で補う: codex 査読・boss1 多重 view・triple-grounding・transcript grep。検証段階を「時間がかかるから」と省略しないことが最大の補償機構。

## cargo は同時に 1 班だけ（必須、2026-11-16 oomd 全停止を受けて）
- `~/.cargo/config.toml` に `[build] jobs = 6`（RAM 15G / 28 スレッド。jobs=8 の cold build で rustc 合計 8.1G を実測し 6 に）
- cargo を走らせるのは同時に 1 班だけ。boss1 が GO を出した 1 人だけが `flock tmp/cargo.lock` 付きで実行し、終了を boss1 に報告してから次の GO
- 開始前に `free -g` と `df` を確認、available 10G 未満なら始めない
- link の多い job（`build --examples` / `test --no-run` / `test --workspace` / doctest）は `-j 2`（2026-11-17 15:08 に 9G 上限の scope 内の回収 stall から oomd が worker pane 2 枚を kill）。cargo-peak.sh の memory.pressure avg10 が 30 を超えた job は次から `-j 1`
- `cargo fmt --all` は compile しない（rustfmt のみ）ので同時 1 班の規則の外。commit の前に毎回流す（2026-11-17 夜、cargo なしで書いた file の fmt 落ちを CI env で 3 回捕捉）

## 並走時の worktree 隔離（必須）
複数 worker が同一プロジェクトで並走する場合、git working tree の共有は禁止。各 worker は `git worktree add ../[project]-track{N} track{N}/[topic]` で別ディレクトリに隔離して作業する。詳細は @instructions/boss.md の '作業ディレクトリ管理 / worktree 隔離プロトコル' を参照。