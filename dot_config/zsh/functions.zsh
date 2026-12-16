# Claude one-shots (non-interactive, no session)
if command -v claude &>/dev/null; then
  # ask: quick question. Pretty markdown when on a terminal, raw when piped.
  function ask() {
    if [[ -t 1 ]] && command -v glow &>/dev/null; then
      claude -p --model haiku "$*" | glow -
    else
      claude -p --model haiku "$*"
    fi
  }
  # please: describe a task, get the command loaded into your prompt buffer
  # (review it, hit Enter to run — never executes blind)
  function please() {
    local cmd
    cmd=$(claude -p --model haiku \
      "Output exactly one ${SHELL:t} command for this task, as raw text: no markdown, no backticks, no explanation. Task: $*") || return
    print -z -- "$cmd"
  }
fi
