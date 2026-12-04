# Use Gortex first

This project is indexed by Gortex (code knowledge graph, served by the MCP server `gortex`; with the Claude Code plugin
its tools are named `mcp__plugin_gortex_gortex__*`). Whenever a Gortex tool can do the step, use it instead of `Read`,
`Grep`, `Glob` or a shell command that explores the code (`grep`, `rg`, `find`, `ls -R`, `tree`, `cat`, `head`, `tail`,
`sed -n`).

| You want to… | Use… |
| ------------ | ---- |
| find where something is handled, or which files are involved | `explore` (localize), then `search` |
| find a symbol, or a literal text | `search` (symbols, text) |
| read a file or a function | `read` (file, symbol, or a line window), not `cat`, `head` or `sed -n` |
| know who calls or uses a symbol | `relations` (callers, usages, references) |
| know what a change breaks | `change` (impact) before editing, `verify` for a signature change |
| edit | `edit` or `refactor`, then `change` (detect) and its tests |
| hotspots, dead code, architecture | `analyze` |

The exact tool names depend on the Gortex instruction profile: use the ones you are given.

Shell commands are for what Gortex does not serve: running builds, tests and git, and the files that are not indexed.

The graph is not complete. For bash scripts, a call made at the top level of a script or through `source` or `BASH_ENV`
is not seen, so `callers` may report no caller for a function that is called. When a result is empty or doubtful,
confirm it with a text search (still through Gortex) before concluding.

Follow the Gortex hooks: when one blocks a call, use the tool it names. Do not rewrite the command to get around it.
