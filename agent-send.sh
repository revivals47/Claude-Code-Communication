#!/bin/bash

# 🚀 Agent間メッセージ送信スクリプト
#
# ============================================================================
# ⚠️ 既知の failure mode 2 件(2026-08-11 記録。★挙動は変更していない★)
# ============================================================================
# 本 script には構造上の欠陥が 2 つ在り、どちらも 2026-08-10 に実際に発生した。
# 直していないのは「今 依存している通信路を、依存しながら書き換えない」という判断による。
# 使う人は、以下を前提に読むこと。
#
# 【欠陥 1】log は送信の ground truth ではない(false negative が在る)
#   main() の順序が send_message(L130 付近) → log_send(L133 付近) である。
#   ∴ 送信処理の途中で process/turn が切れると、★log 行は 1 行も残らない★。
#   ∴ 「log に SENT が無い」は「送っていない」を意味しない。
#   実例: 2026-08-10、boss1 → worker1 の 1 通が log に無いまま受信側の入力欄に残った。
#
# 【欠陥 2】送信は「入力欄に入れる」と「submit する」の 2 段で、間に 2 秒の窓が在る
#   send_message() は  send-keys 本文(L72) → sleep 2(L73) → send-keys C-m(L76)  の順。
#   ∴ この 2 秒の窓で切れると ★本文は入力欄に残るが submit されず、誰にも届かない★。
#   受信側は「何も来ていない」ので沈黙し、送信側は成功したと思う。両側に error が出ない。
#   実例: 上記と同一事象。受信側 worker1 の context に当該 message は存在しなかった。
#         その 1 通の不着が worker1 の 45 分の完全停止を生んだ。
#   【2026-11-16 訂正】「入力欄に残った文」の多くは Claude Code の入力予測 (薄字 ESC[2m の
#   ghost 表示) で、送った文ではない。人の入力でも残留便でもないので、代理送信しないこと。
#   同日、送信前の C-c を廃止 (受信側の turn を中断し tool 却下に見せていた。7/7 時刻一致)。
#   作業中の宛先へは text + C-m で queue され中断しない。入力中の文があれば待ち、
#   AGENT_SEND_WAIT_SEC (既定 120 秒) を過ぎたら HELD を log して exit 3 (再送が必要)。
#   ★止まった便は 復旧不能★: 入力欄に残った文は、後から C-m を送っても submit されない。
#   C-c で消してから入力し直す通常経路でのみ動く。∴ 復旧は不可能で、★再送しか無い★。
#   関連: 第 2 引数を二重引用符で囲まないと word splitting で最初の 1 語に切り詰められる
#         (main() は $# -lt 2 しか見ないため欠落を検出しない)。呼ぶ側は必ず "$(cat file)" の形で。
#
# 【∴ 運用】ground truth は ★受け手が返す通番 echo だけ★。送り手側の log は補助。
#           各便に通し番号を付け、受け手は返信の冒頭に受領した最後の番号を書く。
#           ★応答が無い = 作業中 とは限らない★。送信後 5 分で応答が無ければ
#           tmux capture-pane で受信側の入力欄を確認する。2026-08-10 は「届いたつもりで
#           止まっていた」が 4 件 発生し、うち 1 件は受信側の 45 分の完全停止を生んだ。
#
# 【未実施の修正案(挙動を変えるため保留)】
#   ① log を send より前に書く ② 送信後に完了行を追記 ③ 2 行の対でどこで切れたか判る
# ============================================================================

# エージェント→tmuxターゲット マッピング
get_agent_target() {
    case "$1" in
        "president") echo "president" ;;
        "boss1") echo "multiagent:0.0" ;;
        "worker1") echo "multiagent:0.1" ;;
        "worker2") echo "multiagent:0.2" ;;
        "worker3") echo "multiagent:0.3" ;;
        *) echo "" ;;
    esac
}

show_usage() {
    cat << EOF
🤖 Agent間メッセージ送信

使用方法:
  $0 [エージェント名] [メッセージ]
  $0 --list

利用可能エージェント:
  president - プロジェクト統括責任者
  boss1     - チームリーダー  
  worker1   - 実行担当者A
  worker2   - 実行担当者B
  worker3   - 実行担当者C

使用例:
  $0 president "指示書に従って"
  $0 boss1 "Hello World プロジェクト開始指示"
  $0 worker1 "作業完了しました"
EOF
}

# エージェント一覧表示
show_agents() {
    echo "📋 利用可能なエージェント:"
    echo "=========================="
    echo "  president → president:0     (プロジェクト統括責任者)"
    echo "  boss1     → multiagent:0.0  (チームリーダー)"
    echo "  worker1   → multiagent:0.1  (実行担当者A)"
    echo "  worker2   → multiagent:0.2  (実行担当者B)" 
    echo "  worker3   → multiagent:0.3  (実行担当者C)"
}

# ログ記録(送信前)。2026-08-11 追加。
# 目的: send_message の途中(本文 send-keys 後・C-m 前の 2 秒窓など)で process/turn が
#       切れると、従来は log 行が 1 行も残らず「送っていない」と誤読された。
#       ATTEMPT を先に書くことで「撃った形跡」が必ず残る。
#       ATTEMPT が在り SENT が無い = ★送信の途中で切れた★ = composer に残留している疑い。
log_attempt() {
    local agent="$1"
    local message="$2"
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')

    mkdir -p logs
    echo "[$timestamp] $agent: ATTEMPT - \"$message\"" >> logs/send_log.txt
}

# ログ記録(送信後)。SENT の行形式は従来どおり(既存の grep 互換)
log_send() {
    local agent="$1"
    local message="$2"
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')

    mkdir -p logs
    echo "[$timestamp] $agent: SENT - \"$message\"" >> logs/send_log.txt
}

# 入力欄に人が打った文があるか (薄字の入力予測は除く)。あれば 0 を返す
has_typed_input() {
    local line
    line=$(tmux capture-pane -ep -t "$1" | grep $'\xe2\x9d\xaf' | tail -1)
    # 薄字区間 (ESC[2m ... ESC[0m/ESC[22m) を除き、残りの ANSI と ❯・空白を除く
    line=$(printf '%s' "$line" | perl -pe 's/\e\[2m.*?(\e\[0m|\e\[22m|$)//g; s/\e\[[0-9;]*m//g; s/\x{e2}\x{9d}\x{af}//g; s/\xc2\xa0//g; s/\s+//g')
    [[ -n "$line" ]]
}

# メッセージ送信
send_message() {
    local target="$1"
    local message="$2"
    
    echo "📤 送信中: $target ← '$message'"

    # 2026-11-16: C-c は送らない。C-c は宛先が作業中だと turn を中断し、
    # tool 実行中なら「user が却下した」に見える (PRESIDENT で 7/7 時刻一致を実測)。
    # 作業中の宛先には text + C-m で送れば queue され、中断せずに届く (実測)。
    # 入力欄に人が打ちかけの文があれば、送らずに待つ (混ざる・消すのを防ぐ)。
    # 薄字 (ESC[2m) の入力予測は人の入力ではないので無視する (上書きで消える)。
    local waited=0
    while has_typed_input "$target"; do
        if [[ $waited -ge ${AGENT_SEND_WAIT_SEC:-120} ]]; then
            echo "⏸ 送信保留: $target の入力欄に入力中の文があります (${waited}s 待機)"
            return 3
        fi
        sleep 5
        waited=$((waited + 5))
    done

    # メッセージ送信
    tmux send-keys -t "$target" "$message"
    sleep 2

    # エンター押下
    tmux send-keys -t "$target" C-m
    sleep 0.5
}

# ターゲット存在確認
check_target() {
    local target="$1"
    local session_name="${target%%:*}"
    
    if ! tmux has-session -t "$session_name" 2>/dev/null; then
        echo "❌ セッション '$session_name' が見つかりません"
        return 1
    fi
    
    return 0
}

# メイン処理
main() {
    if [[ $# -eq 0 ]]; then
        show_usage
        exit 1
    fi
    
    # --listオプション
    if [[ "$1" == "--list" ]]; then
        show_agents
        exit 0
    fi
    
    if [[ $# -lt 2 ]]; then
        show_usage
        exit 1
    fi
    
    local agent_name="$1"
    local message="$2"
    
    # エージェントターゲット取得
    local target
    target=$(get_agent_target "$agent_name")
    
    if [[ -z "$target" ]]; then
        echo "❌ エラー: 不明なエージェント '$agent_name'"
        echo "利用可能エージェント: $0 --list"
        exit 1
    fi
    
    # ターゲット確認
    if ! check_target "$target"; then
        exit 1
    fi
    
    # メッセージ送信
    # ログ記録(送信前 = ATTEMPT)。途中で切れても痕跡が残る
    log_attempt "$agent_name" "$message"

    # メッセージ送信
    if ! send_message "$target" "$message"; then
        echo "[$(date '+%Y-%m-%d %H:%M:%S')] $agent_name: HELD - 入力欄に入力中の文があり未送信" >> logs/send_log.txt
        exit 3
    fi

    # ログ記録
    log_send "$agent_name" "$message"
    
    echo "✅ 送信完了: $agent_name に '$message'"
    
    return 0
}

main "$@" 