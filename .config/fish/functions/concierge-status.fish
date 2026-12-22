function concierge-status --description 'コンシェルジュの状況（status.md）を、Markdown のリンクを文字だけのリンクにして出す'
    # fish 関数 concierge が右半分に開くペインで動く。watch は OSC 8 の ESC を落とすので使わない
    set -l f ~/.local/state/concierge/status.md
    set -l last
    while true
        set -l now (stat -c %y $f)
        if test "$now" != "$last"
            set last $now
            # 画面を消してから、ペインの行数より 1 行少なく出す。最後の改行で画面が上に送られ、1 行目が消えないように
            printf '\e[H\e[2J'
            # [文字](URL) を OSC 8 のリンクにする。クリックで開くには、tmux の terminal-features に hyperlinks が要る
            string replace -ra '\[([^]]+)\]\((https?://[^)\s]+)\)' \e']8;;$2'\a'$1'\e']8;;'\a <$f | head -n (math (tput lines) - 1)
        end
        sleep 2
    end
end
