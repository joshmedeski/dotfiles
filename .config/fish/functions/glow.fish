function glow --wraps glow
    set -l style dark
    defaults read -g AppleInterfaceStyle &>/dev/null; or set style light
    command glow -s $style $argv
end
