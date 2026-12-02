#ddev-generated
#annertech-ddev

# Helpers for running Teamwork commands without a terminal (AI agents, CI, pipes).
# There, prompts and fzf cannot be answered, so every input must come from flags.

# True when stdin is a terminal, so prompts and fzf can be used.
tw_has_tty() { [ -t 0 ]; }

# Exits with a clear error when a prompt would be needed but there is no terminal.
# Args: $1 - what is missing, $2 - how to pass it.
tw_need_flag() {
    echo "Error: no terminal to prompt for $1. Pass $2." >&2
    exit 1
}
