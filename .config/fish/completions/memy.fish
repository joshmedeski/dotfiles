# Print an optspec for argparse to handle cmd's options that are independent of any subcommand.
function __fish_memy_global_optspecs
	string join \n v/verbose c/config= color= h/help V/version
end

function __fish_memy_needs_command
	# Figure out if the current invocation already has a command.
	set -l cmd (commandline -opc)
	set -e cmd[1]
	argparse -s (__fish_memy_global_optspecs) -- $cmd 2>/dev/null
	or return
	if set -q argv[1]
		# Also print the command, so this can be used to figure out what it is.
		echo $argv[1]
		return 1
	end
	return 0
end

function __fish_memy_using_subcommand
	set -l cmd (__fish_memy_needs_command)
	test -z "$cmd"
	and return 1
	contains -- $cmd[1] $argv
end

complete -c memy -n "__fish_memy_needs_command" -s c -l config -d 'Override advanced configuration options normally set in memy.toml' -r
complete -c memy -n "__fish_memy_needs_command" -l color -d 'Output colorization' -r -f -a "always\t''
automatic\t''
never\t''"
complete -c memy -n "__fish_memy_needs_command" -s v -l verbose -d 'Enable verbose logging (add multiple times for more verbosity)'
complete -c memy -n "__fish_memy_needs_command" -s h -l help -d 'Print help'
complete -c memy -n "__fish_memy_needs_command" -s V -l version -d 'Print version'
complete -c memy -n "__fish_memy_needs_command" -f -a "note" -d 'Note usage of (add to database) one or more paths'
complete -c memy -n "__fish_memy_needs_command" -f -a "list" -d 'List paths by frecency score'
complete -c memy -n "__fish_memy_needs_command" -f -a "ls" -d 'List paths by frecency score'
complete -c memy -n "__fish_memy_needs_command" -f -a "stats" -d 'Show statistics about noted paths'
complete -c memy -n "__fish_memy_needs_command" -f -a "hook" -d 'Show contents of a memy hook'
complete -c memy -n "__fish_memy_needs_command" -f -a "generate-config" -d 'Generate a default memy.toml config file on stdout'
complete -c memy -n "__fish_memy_needs_command" -f -a "completions" -d 'Generate shell completion scripts'
complete -c memy -n "__fish_memy_needs_command" -f -a "z" -d 'Find most frecent directory/ies matching keywords (zoxide-compatible when used with shell hook aliases)'
complete -c memy -n "__fish_memy_needs_command" -f -a "open" -d 'Open a file with the platform default application (e.g. xdg-open on Linux, open on macOS)'
complete -c memy -n "__fish_memy_needs_command" -f -a "help" -d 'Print this message or the help of the given subcommand(s)'
complete -c memy -n "__fish_memy_using_subcommand note" -s c -l config -d 'Override advanced configuration options normally set in memy.toml' -r
complete -c memy -n "__fish_memy_using_subcommand note" -s v -l verbose -d 'Enable verbose logging (add multiple times for more verbosity)'
complete -c memy -n "__fish_memy_using_subcommand note" -s h -l help -d 'Print help'
complete -c memy -n "__fish_memy_using_subcommand list" -l format -d 'Output format' -r -f -a "plain\t''
csv\t''
json\t''"
complete -c memy -n "__fish_memy_using_subcommand list" -l newer-than -d 'Only show paths noted after a specific time. Accepts duration strings (e.g., \'4d\', \'3h\', \'4d3h\') or ISO-8601 date/time strings (e.g., \'2025-01-01\', \'2025-01-01T12:00:00\')' -r
complete -c memy -n "__fish_memy_using_subcommand list" -l head -d 'Return only the top N most frecent results' -r
complete -c memy -n "__fish_memy_using_subcommand list" -l output-filter-command -l select-filter-command -d 'Output filter command (overrides `MEMY_OUTPUT_FILTER` environment variable and `memy_output_filter` config)' -r
complete -c memy -n "__fish_memy_using_subcommand list" -s c -l config -d 'Override advanced configuration options normally set in memy.toml' -r
complete -c memy -n "__fish_memy_using_subcommand list" -s f -l files-only -d 'Show only files in the list'
complete -c memy -n "__fish_memy_using_subcommand list" -s d -l directories-only -d 'Show only directories in the list'
complete -c memy -n "__fish_memy_using_subcommand list" -s s -l output-filter -l select-filter -d 'Pipe output through a command, defaulting to an interactive filter like `fzf`'
complete -c memy -n "__fish_memy_using_subcommand list" -l zoxide-compatible -d 'Enable zoxide-compatible shortcut behaviours (home dir on no keywords, existing dir passthrough, \'-\' error); intended for use by shell hooks only'
complete -c memy -n "__fish_memy_using_subcommand list" -s v -l verbose -d 'Enable verbose logging (add multiple times for more verbosity)'
complete -c memy -n "__fish_memy_using_subcommand list" -s h -l help -d 'Print help'
complete -c memy -n "__fish_memy_using_subcommand ls" -l format -d 'Output format' -r -f -a "plain\t''
csv\t''
json\t''"
complete -c memy -n "__fish_memy_using_subcommand ls" -l newer-than -d 'Only show paths noted after a specific time. Accepts duration strings (e.g., \'4d\', \'3h\', \'4d3h\') or ISO-8601 date/time strings (e.g., \'2025-01-01\', \'2025-01-01T12:00:00\')' -r
complete -c memy -n "__fish_memy_using_subcommand ls" -l head -d 'Return only the top N most frecent results' -r
complete -c memy -n "__fish_memy_using_subcommand ls" -l output-filter-command -l select-filter-command -d 'Output filter command (overrides `MEMY_OUTPUT_FILTER` environment variable and `memy_output_filter` config)' -r
complete -c memy -n "__fish_memy_using_subcommand ls" -s c -l config -d 'Override advanced configuration options normally set in memy.toml' -r
complete -c memy -n "__fish_memy_using_subcommand ls" -s f -l files-only -d 'Show only files in the list'
complete -c memy -n "__fish_memy_using_subcommand ls" -s d -l directories-only -d 'Show only directories in the list'
complete -c memy -n "__fish_memy_using_subcommand ls" -s s -l output-filter -l select-filter -d 'Pipe output through a command, defaulting to an interactive filter like `fzf`'
complete -c memy -n "__fish_memy_using_subcommand ls" -l zoxide-compatible -d 'Enable zoxide-compatible shortcut behaviours (home dir on no keywords, existing dir passthrough, \'-\' error); intended for use by shell hooks only'
complete -c memy -n "__fish_memy_using_subcommand ls" -s v -l verbose -d 'Enable verbose logging (add multiple times for more verbosity)'
complete -c memy -n "__fish_memy_using_subcommand ls" -s h -l help -d 'Print help'
complete -c memy -n "__fish_memy_using_subcommand stats" -l format -d 'Output format' -r -f -a "plain\t''
json\t''"
complete -c memy -n "__fish_memy_using_subcommand stats" -s c -l config -d 'Override advanced configuration options normally set in memy.toml' -r
complete -c memy -n "__fish_memy_using_subcommand stats" -s v -l verbose -d 'Enable verbose logging (add multiple times for more verbosity)'
complete -c memy -n "__fish_memy_using_subcommand stats" -s h -l help -d 'Print help'
complete -c memy -n "__fish_memy_using_subcommand hook" -s c -l config -d 'Override advanced configuration options normally set in memy.toml' -r
complete -c memy -n "__fish_memy_using_subcommand hook" -s v -l verbose -d 'Enable verbose logging (add multiple times for more verbosity)'
complete -c memy -n "__fish_memy_using_subcommand hook" -s h -l help -d 'Print help'
complete -c memy -n "__fish_memy_using_subcommand generate-config" -s c -l config -d 'Override advanced configuration options normally set in memy.toml' -r
complete -c memy -n "__fish_memy_using_subcommand generate-config" -s v -l verbose -d 'Enable verbose logging (add multiple times for more verbosity)'
complete -c memy -n "__fish_memy_using_subcommand generate-config" -s h -l help -d 'Print help'
complete -c memy -n "__fish_memy_using_subcommand completions" -s c -l config -d 'Override advanced configuration options normally set in memy.toml' -r
complete -c memy -n "__fish_memy_using_subcommand completions" -s v -l verbose -d 'Enable verbose logging (add multiple times for more verbosity)'
complete -c memy -n "__fish_memy_using_subcommand completions" -s h -l help -d 'Print help'
complete -c memy -n "__fish_memy_using_subcommand z" -s c -l config -d 'Override advanced configuration options normally set in memy.toml' -r
complete -c memy -n "__fish_memy_using_subcommand z" -s i -l interactive -d 'Show all matching directories interactively via an output filter (e.g. fzf)'
complete -c memy -n "__fish_memy_using_subcommand z" -s v -l verbose -d 'Enable verbose logging (add multiple times for more verbosity)'
complete -c memy -n "__fish_memy_using_subcommand z" -s h -l help -d 'Print help'
complete -c memy -n "__fish_memy_using_subcommand open" -s c -l config -d 'Override advanced configuration options normally set in memy.toml' -r
complete -c memy -n "__fish_memy_using_subcommand open" -s v -l verbose -d 'Enable verbose logging (add multiple times for more verbosity)'
complete -c memy -n "__fish_memy_using_subcommand open" -s h -l help -d 'Print help'
complete -c memy -n "__fish_memy_using_subcommand help; and not __fish_seen_subcommand_from note list stats hook generate-config completions z open help" -f -a "note" -d 'Note usage of (add to database) one or more paths'
complete -c memy -n "__fish_memy_using_subcommand help; and not __fish_seen_subcommand_from note list stats hook generate-config completions z open help" -f -a "list" -d 'List paths by frecency score'
complete -c memy -n "__fish_memy_using_subcommand help; and not __fish_seen_subcommand_from note list stats hook generate-config completions z open help" -f -a "stats" -d 'Show statistics about noted paths'
complete -c memy -n "__fish_memy_using_subcommand help; and not __fish_seen_subcommand_from note list stats hook generate-config completions z open help" -f -a "hook" -d 'Show contents of a memy hook'
complete -c memy -n "__fish_memy_using_subcommand help; and not __fish_seen_subcommand_from note list stats hook generate-config completions z open help" -f -a "generate-config" -d 'Generate a default memy.toml config file on stdout'
complete -c memy -n "__fish_memy_using_subcommand help; and not __fish_seen_subcommand_from note list stats hook generate-config completions z open help" -f -a "completions" -d 'Generate shell completion scripts'
complete -c memy -n "__fish_memy_using_subcommand help; and not __fish_seen_subcommand_from note list stats hook generate-config completions z open help" -f -a "z" -d 'Find most frecent directory/ies matching keywords (zoxide-compatible when used with shell hook aliases)'
complete -c memy -n "__fish_memy_using_subcommand help; and not __fish_seen_subcommand_from note list stats hook generate-config completions z open help" -f -a "open" -d 'Open a file with the platform default application (e.g. xdg-open on Linux, open on macOS)'
complete -c memy -n "__fish_memy_using_subcommand help; and not __fish_seen_subcommand_from note list stats hook generate-config completions z open help" -f -a "help" -d 'Print this message or the help of the given subcommand(s)'
