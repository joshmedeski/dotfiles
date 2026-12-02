# Share the Turborepo filesystem cache across all git worktrees.
#
# Each worktree is its own turbo repo root, so the default <root>/.turbo/cache
# gives every worktree a cold start. Turbo hashes task inputs by content, not
# path, so a single directory is safe to share between roots.
set -gx TURBO_CACHE_DIR $HOME/.cache/turbo
