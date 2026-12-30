#!/usr/bin/env bats
# tests/tmux.bats — rdf run --tmux and rdf attach: launch, dropped terminal, reattach, exit, environment, config
# (C) 2026 R-fx Networks <proj@rfxn.com>
# GNU GPL v2
#
# Hermetic: HOME is a mktemp dir and TMUX_TMPDIR sits inside it, so no real tmux server is reachable.
# An outer tmux ("term") plays the terminal emulator: killing its session is a dropped connection.
#
# shellcheck disable=SC2154,SC2164,SC1090,SC1091,SC2016

RDF_SRC="$(cd "$(dirname "$BATS_TEST_FILENAME")/.." && pwd)"
export RDF_SRC

_rdf() { bash "${RDF_SRC}/bin/rdf" "$@"; }
_in() { tmux -L rdf "$@"; }

# _term NAME [VAR=value...] — a terminal running bash in $W
_term() {
    local n="$1"
    shift
    tmux -L term -f /dev/null new-session -d -s "$n" -x 150 -y 30 -c "$W" \
        env -u TMUX -u TMUX_PANE -u COLORTERM TERM=xterm-256color 'PS1=$ ' "$@" bash --norc --noprofile -i 3>&-
}
_type() { tmux -L term send-keys -t "$1" -l "$2" && tmux -L term send-keys -t "$1" Enter; }
_screen() { tmux -L term capture-pane -p -J -t "$1"; }
_drop() { tmux -L term kill-session -t "$1"; }

# _until CMD... — poll until CMD succeeds, 10 s at most
_until() {
    local i
    for i in $(seq 100); do
        if "$@" >/dev/null 2>&1; then return 0; fi
        sleep 0.1
    done
    echo "timed out: $*" >&2
    return 1
}
_shows() { _screen "$1" | grep -qF -- "$2"; }
_see() { _until _shows "$1" "$2" || { _screen "$1" >&2; return 1; }; }
_pid() { _screen "$1" | sed -n 's/^UP pid=\([0-9]*\) .*/\1/p'; }
_clients() { [ "$(_in list-sessions -F '#{session_name}=#{session_attached}' | grep "^$1=")" = "$1=$2" ]; }

setup() {
    exec </dev/null  # a regression that attaches from the test itself must fail, not hang
    command -v tmux >/dev/null || skip "tmux not installed"
    case "$(tmux -V)" in "tmux "[012].*|"tmux 3."[01]*) skip "tmux older than 3.2" ;; esac
    HOME="$(mktemp -d)"
    export HOME TMUX_TMPDIR="${HOME}/t" RDF="bash ${RDF_SRC}/bin/rdf"
    unset TMUX TMUX_PANE COLORTERM IS_SANDBOX RDF_CLAUDE_ACCOUNT RDF_ACCOUNT CLAUDE_CONFIG_DIR CODEX_HOME \
        ANTHROPIC_API_KEY CLAUDE_CODE_TMUX_TRUECOLOR XDG_CONFIG_HOME
    W="${HOME}/my.app"
    mkdir -p "${HOME}/.claude/projects" "${HOME}/bin" "$TMUX_TMPDIR" "$W"
    cat > "${HOME}/bin/claude" <<'STUB'
#!/usr/bin/env bash
args="" cfg="${CLAUDE_CONFIG_DIR-unset}"
for a in "$@"; do args="${args}${a}|"; done
echo "UP pid=$$ TERM=${TERM} TC=${CLAUDE_CODE_TMUX_TRUECOLOR-unset} VAR=${VAR-unset} ONLY=${ONLY-unset} CFG=${cfg##*/} SB=${IS_SANDBOX-unset} ARGS=${args}"
[ "${1:-}" != --bad ] || { echo "unknown option --bad" >&2; exit 7; }
while IFS= read -r l; do
    case "$l" in bye) echo "resume with: claude --resume 42"; exit 3 ;; *) echo "GOT $l" ;; esac
done
STUB
    chmod +x "${HOME}/bin/claude"
    PATH="${HOME}/bin:${PATH}"
}

teardown() {
    [ -n "${TMUX_TMPDIR:-}" ] || return 0
    tmux -L term kill-server 2>/dev/null || true  # may never have started
    tmux -L rdf kill-server 2>/dev/null || true   # may never have started
    rm -rf "$HOME" 2>/dev/null || true            # cleanup, ignore errors
}

@test "a dropped terminal leaves the tool running; rdf attach returns to it; its exit prints the last screen and status" {
    _term a
    _type a "$RDF c -t -y one"
    _see a "ARGS=--dangerously-skip-permissions|one|"
    pid="$(_pid a)"
    _drop a
    _until _clients my-app 0
    kill -0 "$pid"
    run _rdf attach list
    [ "$status" -eq 0 ]
    [[ "${lines[1]}" =~ ^my-app\ claude\ -\ +-\ +detached\ .*\ ~/my\.app\  ]]
    _term b
    _type b "$RDF attach; echo rc=\$?"
    _see b "UP pid=${pid} "
    _type b hello
    _see b "GOT hello"
    _type b bye
    _see b "rc=3"
    _shows b "resume with: claude --resume 42"
    run _rdf attach
    [ "$status" -eq 1 ]
    [[ "$output" == *"no sessions; start one with: rdf c --tmux"* ]]
}

@test "arguments reach the tool exactly: trailing semicolons, a lone semicolon, spaces, quotes and tmux format characters" {
    _term a
    _type a "$RDF c -t 'fix it;' kill-server '\\;' ';' 'a  b' '\"q\"' '#S' '\$HOME'"
    _see a 'ARGS=fix it;|kill-server|\;|;|a  b|"q"|#S|$HOME|'
}

@test "launches that start the server at the same moment keep their own account and variables" {
    _rdf account add work --primary
    _rdf account add personal
    _term keep
    for i in 1 2 3 4 5 6 7 8; do
        _term a
        _term b VAR=b ONLY=b
        _until _shows a '$'
        _until _shows b '$'
        tmux -L term send-keys -t a -l "$RDF c @work --tmux=a"
        tmux -L term send-keys -t b -l "$RDF c @personal --root --tmux=b"
        tmux -L term send-keys -t b Enter \; send-keys -t a Enter
        _see a "VAR=unset ONLY=unset CFG=unset SB=unset ARGS="
        _see b "VAR=b ONLY=b CFG=.claude-personal SB=1 ARGS="
        server="$(_in display-message -p '#{pid}')"
        _in kill-server
        _until sh -c "! kill -0 ${server}"
        _drop a
        _drop b
    done
}

@test "each launch gets its own shell's environment, not the first one's; truecolor only when the terminal has it" {
    _term a VAR=first ONLY=a
    _type a "$RDF c --tmux"
    _see a "TERM=tmux-256color TC=unset VAR=first ONLY=a"
    _term b VAR=second COLORTERM=truecolor
    _type b "$RDF c --tmux"
    _see b "TERM=tmux-256color TC=1 VAR=second ONLY=unset"
    _clients my-app 1
    _clients my-app-2 1
}

@test "every pane of a session has the picked account: a split gets its config dir and no inherited API key" {
    _rdf account add work --primary
    _rdf account add personal
    _term a ANTHROPIC_API_KEY=leak
    _type a "$RDF c @work --tmux=w"
    _see a "UP pid"
    _term b ANTHROPIC_API_KEY=leak
    _type b "$RDF c @personal --root --tmux=p"
    _see b "UP pid"
    _in split-window -d -t =p: "sh -c 'echo \"CFG=\${CLAUDE_CONFIG_DIR##*/} RA=\$RDF_ACCOUNT KEY=\${ANTHROPIC_API_KEY-unset} SB=\${IS_SANDBOX-unset}\"; sleep 30'"
    _see b "CFG=.claude-personal RA=personal KEY=unset SB=1"
}

@test "list, status line and messages name the tool and account; a session with no account picked shows none" {
    printf '#!/bin/sh\necho CODEX-UP; read -r _\n' > "${HOME}/bin/codex"
    chmod +x "${HOME}/bin/codex"
    _rdf account add work --primary
    _rdf account add personal
    printf '{"claudeAiOauth":{"refreshToken":"r","refreshTokenExpiresAt":%s000}}\n' "$(( $(date +%s) + 9 * 86400 + 600 ))" \
        | tee "${HOME}/.claude/.credentials.json" > "${HOME}/.claude-personal/.credentials.json"
    _term a
    _type a "$RDF c @personal --tmux=one"
    _see a "UP pid"
    _see a "[one] claude @personal "
    _term b
    _type b "$RDF x @work --tmux=two"
    _see b "CODEX-UP"
    _see b "[two] codex @work "
    _term c
    _type c "$RDF c --tmux=three"
    _see c "UP pid"
    _see c "[three] claude 0:"
    _in split-window -t =one: "sleep 30"
    run _rdf attach list
    [[ "${lines[0]}" =~ ^NAME\ +TOOL\ +ACCOUNT\ +EXPIRES\ +STATE\ +STARTED\ +DIRECTORY\ +TITLE$ ]]
    [[ "$output" =~ one\ +claude\ +personal\ +9d\ +attached ]]
    [[ "$output" =~ two\ +codex\ +work\ +-\ +attached ]]
    [[ "$output" =~ three\ +claude\ +-\ +-\ +attached ]]
    _in detach-client -s =one
    _see a "one (claude @personal) is still running; return to it with: rdf attach one"
}

@test "a directory called list gives a session that rdf attach can reach" {
    W="${HOME}/list"
    mkdir -p "$W"
    _term a
    _type a "$RDF c -t"
    _see a "UP pid"
    [ "$(_in list-sessions -F '#{session_name}')" = list-2 ]
}

@test "--tmux=NAME: attaches when running, says so, survives a rename; detaching names the way back; an exited one is replaced" {
    _term a
    _type a "$RDF c --tmux=eva; echo rc=\$?"
    _see a "UP pid"
    pid="$(_pid a)"
    _term b
    _type b "$RDF c --tmux=eva --resume; echo rc=\$?"
    _see b "UP pid=${pid} "
    _see a "rc=0"
    _in rename-session -t =eva ivy
    _in detach-client -s =ivy
    _see b "rc=0"
    _shows b "eva (claude) is already running; attaching to it"
    _shows b "ivy (claude) is still running; return to it with: rdf attach ivy"
    _in send-keys -t =ivy: bye Enter
    _until sh -c 'tmux -L rdf list-panes -a -F "#{@rdf_exit}" | grep -qx 3'
    sleep 0.3
    _in send-keys -t =ivy: C-c
    sleep 0.3
    _in send-keys -t =ivy: C-d
    sleep 0.3
    run _rdf attach list
    [[ "${lines[1]}" =~ ^ivy\ +claude\ -\ +-\ +exited\  ]]
    _type b "clear; $RDF c --tmux=ivy again"
    _see b "ARGS=again|"
}

@test "the exit is never missed: eight sessions in a row end in the calling terminal, reattached or not" {
    for i in 1 2 3 4 5 6 7 8; do
        _term a
        _type a "$RDF c --tmux=n${i}; echo rc=\$?"
        _see a "UP pid"
        if [ $((i % 2)) -eq 0 ]; then
            _drop a
            _term a
            _type a "$RDF attach n${i}; echo rc=\$?"
            _see a "UP pid"
        fi
        _type a bye
        _see a "rc=3"
        _drop a
    done
}

@test "a session left with a split active still returns the tool's screen and status; prefix Ctrl+Z does not freeze the terminal" {
    _term a
    _type a "$RDF c --tmux=s; echo rc=\$?"
    _see a "UP pid"
    _in split-window -t =s: "sleep 30"
    _in detach-client -s =s
    _see a "rc=0"
    _type a "clear; $RDF attach s; echo again=\$?"
    _until _clients s 1
    _in kill-pane -t =s:
    tmux -L term send-keys -t a C-b
    tmux -L term send-keys -t a C-z
    _type a still
    _see a "GOT still"
    _type a bye
    _see a "again=3"
    _shows a "resume with: claude --resume 42"
    run _in list-sessions
    [ "$status" -ne 0 ]
}

@test "a tool that fails at once shows its error and status; a split shell outlives the tool" {
    _term a
    _type a "$RDF c -t --bad; echo rc=\$?"
    _see a "rc=7"
    _shows a "unknown option --bad"
    _type a "clear; $RDF c --tmux=s"
    _see a "UP pid"
    _in split-window -d -t =s: "sleep 30"
    _in send-keys -t =s:0.0 bye Enter
    _until sh -c '[ "$(tmux -L rdf list-panes -a -F "#{pane_current_command} #{session_attached}")" = "sleep 1" ]'
}

@test "the server has what Claude Code needs in tmux; a user config sets preferences but cannot make a drop end the session" {
    printf '%s\n' 'set -g prefix C-a' 'set -g mouse off' 'set -g destroy-unattached on' 'set -s exit-unattached on' \
        'set -g detach-on-destroy off' 'set -s extended-keys off' 'set -gq allow-passthrough off' > "${HOME}/.tmux.conf"
    _term a
    _type a "$RDF c -t"
    _see a "UP pid"
    run _in show-options -s
    [[ "$output" == *"extended-keys on"* ]]
    [[ "$output" == *"focus-events on"* ]]
    [[ "$output" == *"set-clipboard on"* ]]
    [[ "$output" == *"xterm*:extkeys"* ]]
    run _in show-options -g
    [[ "$output" == *"prefix C-a"* ]]
    [[ "$output" == *"mouse off"* ]]
    [[ "$output" == *"detach-on-destroy on"* ]]
    case "$(tmux -V)" in "tmux 3.2"*) ;; *) [ "$(_in show-options -gwv allow-passthrough)" = on ] ;; esac
    _drop a
    _until _clients my-app 0
}

@test "inside tmux: --tmux launches in the current pane; attach switches between rdf sessions and refuses in another server" {
    _term a
    _type a "$RDF c --tmux=one"
    _see a "UP pid"
    _in new-window -t =one: "env 'PS1=% ' bash --norc --noprofile -i"
    _see a "% "
    _type a "$RDF c --tmux in-place"
    _see a "ARGS=in-place|"
    _shows a "already inside tmux; launching in this pane"
    [ "$(_in list-sessions | wc -l)" -eq 1 ]
    _type a bye
    _in new-session -d -s two "sleep 30"
    _type a "$RDF attach two"
    _until _clients two 1
    _term b
    _type b "TMUX=/tmp/tmux-0/default,1,0 $RDF attach two; echo rc=\$?"
    _see b "rc=1"
    _shows b "already inside another tmux; detach from it first"
}

@test "bad names, no terminal, overlong arguments, old tmux and unknown sessions fail with a reason and launch nothing" {
    for n in "" -x a.b a:b "a b"; do
        run _rdf c "--tmux=${n}"
        [ "$status" -eq 2 ]
        [[ "$output" == *"bad session name: '${n}'"* ]]
    done
    for n in list help; do
        run _rdf c "--tmux=${n}"
        [ "$status" -eq 2 ]
        [[ "$output" == *"'${n}' cannot be a session name"* ]]
    done
    run _rdf attach list
    [ "$status" -eq 0 ]
    [ "$output" = "No sessions. Start one with: rdf c --tmux" ]
    run _rdf attach --list
    [ "$status" -eq 2 ]
    [[ "$output" == *"unknown option: --list (usage: rdf attach [NAME | list])"* ]]
    run _rdf c -t
    [ "$status" -eq 2 ]
    [[ "$output" == *"--tmux needs a terminal"* ]]
    run _rdf attach a b
    [ "$status" -eq 2 ]
    _term a
    _type a "$RDF c -t \"\$(printf 'x%.0s' \$(seq 16001))\"; echo rc=\$?"
    _see a "rc=1"
    _shows a "arguments too long for --tmux"
    run _in list-sessions
    [ "$status" -ne 0 ]
    _in -f /dev/null new-session -d -s one "sleep 30" 3>&-
    _in new-session -d -s two "sleep 30"
    run _rdf attach three
    [ "$status" -eq 1 ]
    [[ "$output" == *"no session named three"* ]]
    run _rdf attach
    [ "$status" -eq 2 ]
    [[ "$output" == *"several sessions; name one"* ]]
    printf '#!/bin/sh\necho "tmux 3.1c"\n' > "${HOME}/bin/tmux"
    chmod +x "${HOME}/bin/tmux"
    run _rdf attach
    rm -f "${HOME}/bin/tmux"
    [ "$status" -eq 1 ]
    [[ "$output" == *"tmux 3.1c is too old"* ]]
}
