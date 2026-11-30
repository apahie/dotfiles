function review-pr
    set -l pr_ref $argv[1]

    if not test -n "$pr_ref"
        echo "使い方: review-pr <PR URL | owner/repo#N | PR番号>"
        return 1
    end

    set -l repo_name (gh pr view "$pr_ref" --json headRepository --jq .headRepository.name 2>/dev/null)
    if not test -n "$repo_name"
        echo "エラー: PR情報を取得できませんでした: $pr_ref"
        return 1
    end

    # PRのリポジトリと現在地が異なる場合、対応するローカルディレクトリへ移動
    set -l current_repo (basename -s .git (git remote get-url origin 2>/dev/null) 2>/dev/null)
    if test "$current_repo" != "$repo_name"
        set -l repo_dir ~/workspace/$repo_name
        if not test -d "$repo_dir"
            echo "エラー: ローカルリポジトリが見つかりません: $repo_dir"
            return 1
        end
        echo "ディレクトリ移動: $repo_dir"
        cd "$repo_dir"
    end

    # worktree 名は指定しない。レビューは detach で行うため名前は不要で、
    # 指定するとブランチ名との衝突や64文字制限に当たる。
    claude --permission-mode auto "/pr-review-flow $pr_ref" --worktree
end
