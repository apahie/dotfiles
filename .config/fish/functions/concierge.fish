function concierge --description 'コンシェルジュ（取りまとめ役）の Claude Code を vault で起動する'
    # 役割はシステムプロンプトの末尾に足して渡す。最初のプロンプトは付けないので、起動後は入力を待つ
    # 指示は setup.sh が張る ~/.claude/concierge-prompt.md を読む。overlay 側は自分の指示へ張り替えることがある
    set -l prompt (string collect < ~/.claude/concierge-prompt.md); or return 1
    # ステータス行で見分けられるよう、このウィンドウの名前を固定する
    set -q TMUX_PANE; and tmux rename-window -t $TMUX_PANE concierge
    # 振り分けに使う取り決めを vault のプロジェクトメモリに置くので、vault で起動する。vault は VAULT_NAME で切り替える
    # worktree は作らない。ファイルは書き換えない役で、worktree の中では gh api などのコマンドがガードに止められるため
    set -l vault my-vault
    set -q VAULT_NAME; and set vault $VAULT_NAME
    cd ~/workspace/$vault; or return 1
    # 右半分に、このセッションが書く状況（status.md）を出す。コンシェルジュと一緒に開き、終わったら閉じる
    # 表示は関数 concierge-status が受け持ち、Markdown のリンクを文字だけのリンクにする
    set -l status_pane
    set -q TMUX_PANE; and set status_pane (tmux split-window -d -h -l 50% -t $TMUX_PANE -P -F '#{pane_id}' concierge-status)
    claude --permission-mode auto -n concierge --append-system-prompt $prompt
    if test -n "$status_pane"
        tmux kill-pane -t $status_pane
    end
end
