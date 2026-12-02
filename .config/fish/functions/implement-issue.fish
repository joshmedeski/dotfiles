function implement-issue --description "Run claude to implement the GitHub issue referenced by the current branch"
    set -l issue (string match -r '\d+' -- (git branch --show-current))
    if test -z "$issue"
        echo "implement-issue: no issue number in current branch name" >&2
        return 1
    end

    set -l title (gh issue view $issue --json title -q .title)
    or return 1

    claude "Implement issue #$issue: $title"
end
