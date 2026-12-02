#
# ███████╗██╗███████╗██╗  ██╗
# ██╔════╝██║██╔════╝██║  ██║
# █████╗  ██║███████╗███████║
# ██╔══╝  ██║╚════██║██╔══██║
# ██║     ██║███████║██║  ██║
# ╚═╝     ╚═╝╚══════╝╚═╝  ╚═╝
# A smart and user-friendly command line
# https://fishshell.com/
# cSpell:words shellcode pkgx direnv

# brew shellenv cached in conf.d/brew.fish
# Regenerate with: /opt/homebrew/bin/brew shellenv > ~/.config/fish/conf.d/brew.fish

# if status --is-interactive
#     if not set -q TMUX; and not set -q HERDR_PANE_ID
#         sesh picker --no-cache
#     end
# end

eval (tmuxifier init - fish)
command -q starship; and starship init fish | source # https://starship.rs/
command -q zoxide; and zoxide init fish | source # 'ajeetdsouza/zoxide'
command -q fzf; and fzf --fish | source
command -q fnm; and fnm --log-level quiet env --use-on-cd | source # "Schniz/fnm"
command -q direnv; and direnv hook fish | source # https://direnv.net/
command -q fx; and fx --comp fish | source # https://fx.wtf/
set -g direnv_fish_mode eval_on_arrow # trigger direnv at prompt, and on every arrow-based directory change (default)

# For debugging memory leaks
set -x MAC_M NITOR_MEM_DEBUG 1

set -g fish_greeting # disable fish greeting
set -x BAT_THEME "Catppuccin Latte" # 'sharkdp/bat' cat clone
set -x EDITOR nvim # 'neovim/neovim' text editor
set -x FZF_DEFAULT_COMMAND "fd -H -E '.git'"

set -x FZF_DEFAULT_OPTS (printf '%s ' \
    '--layout=reverse' \
    '--info=hidden' \
    '--ansi' \
    '--pointer=👉' \
    '--gutter=" "' \
    '--color=current-bg:-1' \
    '--color=current-fg:blue' \
    '--color=gutter:-1' \
    '--color=header-bg:-1' \
    '--color=header-border:cyan' \
    '--color=hl+:yellow' \
    '--color=hl:yellow' \
    '--color=input-border:yellow' \
    '--color=list-border:blue' \
    '--color=pointer:blue' \
    '--color=preview-border:cyan' | string collect)

set -e PAGER nvimpager

# golang - https://golang.google.cn/
set -x GOPATH "$HOME/go"
fish_add_path /opt/homebrew/bin
fish_add_path $GOPATH/bin
fish_add_path $HOME/.rustup/toolchains/nightly-aarch64-apple-darwin/bin

fish_add_path $HOME/.config/bin # my custom scripts
fish_add_path $HOME/.config/aerospace/helpers # aerospace helper scripts
fish_add_path $HOME/Library/Python/3.9/bin
fish_add_path $HOME/.local/share/bob/nvim-bin
fish_add_path $HOME/.config/tmux/plugins/tmuxifier/bin

fish_add_path $HOME/.gdvm/bin/current_godot $HOME/.gdvm/bin

# Mole completions cached in completions/mole.fish
# Regenerate with: mole completion fish > ~/.config/fish/completions/mole.fish
function fish_preexec --on-event fish_preexec
    set cmd $argv[1]

    for word in (string match -ra '\S+' -- $cmd)
        set expanded $word

        if string match -q '~*' -- $word
            set expanded (string replace -r '^~' $HOME $word)
        end

        if test -e "$expanded"
            memy \
                --config denied_files_warn_on_note=false \
                --config missing_files_warn_on_note=false \
                note "$expanded" &
        end
    end
end

function _memy_select
    set selected (memy --color always list $argv -s)
    if test -z "$selected"
        return 1
    end
    echo (string replace -r '^~' $HOME -- $selected)
end

function memy-cd
    set selected (_memy_select -d); or return
    cd $selected
end

function memy-open
    set selected (_memy_select -f); or return
    memy open $selected
end

function memy-go
    set selected (_memy_select); or return
    if test -d "$selected"
        cd $selected
    else
        memy open $selected
    end
end

if not functions -q z; and not command -q z
    function z
        if test (count $argv) -eq 1 -a "$argv[1]" = -
            cd $OLDPWD
            return
        end
        set result (memy list -d --head 1 --zoxide-compatible -- $argv)
        and cd $result
    end
end

if not functions -q zi; and not command -q zi
    function zi
        set result (memy list -d --output-filter --zoxide-compatible -- $argv)
        and cd $result
    end
end

# Herdr command tabs (see ~/.config/bin/herdr-tab)
#
# `herdr tab create` has no --command flag, and a brand-new pane drops typed
# keystrokes until fish finishes sourcing, so herdr-tab hands the command over
# in HERDR_TAB_CMD and it runs here — once the shell is fully configured.
if status is-interactive; and set -q HERDR_TAB_CMD
    set -l _herdr_tab_cmd $HERDR_TAB_CMD
    set -e HERDR_TAB_CMD # don't re-run it in child shells
    eval $_herdr_tab_cmd
end
