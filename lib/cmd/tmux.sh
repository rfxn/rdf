#!/usr/bin/env bash
# lib/cmd/tmux.sh — rdf run --tmux and rdf attach: sessions that outlive the terminal
# (C) 2026 R-fx Networks <proj@rfxn.com>
# GNU GPL v2
# Sourced by bin/rdf and lib/cmd/run.sh — do not execute directly

# shellcheck source=lib/cmd/account.sh
source "${RDF_LIBDIR}/cmd/account.sh"

_attach_usage() {
    cat <<'USAGE'
Usage: rdf attach [NAME | list]

Return to a session started with rdf c --tmux or rdf x --tmux, for example after a
dropped connection. Any other terminal still attached to it is detached.

  NAME         the session to attach. Without it: the only session, or the only
               detached one; otherwise the list
  list         list sessions: name, tool (claude, codex), account (- = none picked),
               when the account's Claude login expires (time left), state
               (attached, detached, exited), start time, directory, title

A session whose tool has exited prints its last screen and is removed.
Detach with your tmux prefix, then d (Ctrl+B d unless your tmux config changes it).
The sessions run on their own tmux server: tmux -L rdf works on them too.
USAGE
}

# Runs in the pane. Reports the tool's exit itself: tmux's pane-died hook can miss it (utempter swallows SIGCHLD).
# shellcheck disable=SC2016
_TMUX_PANE_SH='trap : INT QUIT TSTP
"$@"
rc=$?
trap "" INT QUIT TSTP
[ "$(tmux display-message -p -t "$TMUX_PANE" "#{session_windows}/#{window_panes}")" = 1/1 ] || exit "$rc"
stty sane
tmux set-option -p -t "$TMUX_PANE" @rdf_exit "$rc"
while s="$(tmux display-message -p -t "$TMUX_PANE" "#{session_id}")"; do
    tmux detach-client -s "$s" 2>/dev/null  # fails when no terminal is attached
    read -r _ || sleep 1
done'

# Tool and account as "claude @work"; tmux formats read RDF_ACCOUNT from the session's environment.
_TMUX_WHO='#{@rdf_tool}#{?RDF_ACCOUNT, @#{RDF_ACCOUNT},}'

_tmux() { command tmux -L rdf "$@"; }

# _tmux_client_opts — set _TMUX_OPTS for a client that attaches: truecolor when this terminal has it
_tmux_client_opts() {
    _TMUX_OPTS=(-L rdf)
    case "${COLORTERM:-}" in
        truecolor|24bit) _TMUX_OPTS+=(-T RGB) ;;
    esac
}

_tmux_require() {
    local v
    rdf_require_bin tmux
    v="$(command tmux -V)"
    v="${v#tmux }"
    v="${v#next-}"
    case "$v" in
        [012].*|3.[01]|3.[01][!0-9]*) rdf_die "tmux ${v} is too old; --tmux and rdf attach need 3.2 or later" ;;
    esac
}

_tmux_require_tty() {
    [[ -t 0 && -t 1 ]] || { echo "rdf: error: $1 needs a terminal on stdin and stdout" >&2; exit 2; }
}

_tmux_check_name() {
    local LC_ALL=C
    case "$1" in
        ""|-*|*[!A-Za-z0-9_-]*)
            echo "rdf: error: bad session name: '$1' (letters, digits, - and _; not starting with -)" >&2
            exit 2 ;;
        list|help)
            echo "rdf: error: '$1' cannot be a session name; rdf attach $1 already means something" >&2
            exit 2 ;;
    esac
}

# _tmux_sessions — pane id|the tool's exit status, empty while it runs|attached clients|tool and account|name per session
_tmux_sessions() {
    _tmux list-sessions -F '#{pane_id}|#{@rdf_exit}|#{session_attached}|'"${_TMUX_WHO}"'|#{session_name}' 2>/dev/null || true  # no server = no sessions
}

# _tmux_find NAME — set _TMUX_ID (pane), _TMUX_EXIT and _TMUX_IS (tool and account) for session NAME; 1 when there is none
_tmux_find() {
    local pane rc clients who name
    while IFS='|' read -r pane rc clients who name; do
        if [[ "$name" == "$1" ]]; then
            _TMUX_ID="$pane"
            _TMUX_EXIT="$rc"
            _TMUX_IS="$who"
            return 0
        fi
    done < <(_tmux_sessions)
    return 1
}

# _tmux_auto_name — the current directory's name, with -2, -3, ... when taken
_tmux_auto_name() {
    local LC_ALL=C base name n=1
    base="${PWD##*/}"
    base="${base//[^A-Za-z0-9_-]/-}"
    base="${base#"${base%%[!-]*}"}"
    name="${base:=rdf}"
    while [[ "$name" == list || "$name" == help ]] || _tmux_find "$name"; do
        n=$((n + 1))
        name="${base}-${n}"
    done
    printf '%s\n' "$name"
}

# _tmux_finish KEY — after a client returns: KEY is the tool's pane id or @rdf_run token. Exited: print its last
# screen, remove it, return its status. Still running: say how to get back.
_tmux_finish() {
    local pane run rc who name out
    while IFS='|' read -r pane run rc who name; do
        [[ "$pane" == "$1" || "$run" == "$1" ]] || continue
        if [[ -z "$rc" ]]; then
            echo "rdf: ${name} (${who}) is still running; return to it with: rdf attach ${name}" >&2
            return 0
        fi
        out="$(_tmux capture-pane -p -e -t "$pane")"
        _tmux kill-pane -t "$pane"
        [[ -z "$out" ]] || printf '%s\033[0m\n' "$out"
        return "$rc"
    done < <(_tmux list-panes -a -F '#{pane_id}|#{@rdf_run}|#{@rdf_exit}|'"${_TMUX_WHO}"'|#{session_name}' 2>/dev/null)  # no server = nothing left
    return 0
}

_tmux_start() { _tmux -f "${RDF_LIBDIR}/tmux.conf" start-server \; set-option -s exit-empty off; }

# _tmux_launch NAME CMD... — run CMD under _RUN_ENV in tmux session NAME ("" = named after the directory) and attach
_tmux_launch() {
    local name="$1" tool="$2" a vars run="$$-${RANDOM}" rc=0
    local -a cmd
    shift
    if [[ -n "${TMUX:-}" ]]; then
        echo "rdf: already inside tmux; launching in this pane" >&2
        exec "${_RUN_ENV[@]}" "$@"
    fi
    _tmux_require_tty --tmux
    _tmux_require
    if [[ -z "$name" ]]; then
        name="$(_tmux_auto_name)"
    elif _tmux_find "$name"; then
        if [[ -z "$_TMUX_EXIT" ]]; then
            echo "rdf: ${name} (${_TMUX_IS}) is already running; attaching to it, and this launch's options are not used" >&2
            _tmux_attach "$name"
            return
        fi
        _tmux_finish "$_TMUX_ID" || true  # the old run's status is not this launch's
    fi
    cmd=()
    for a in "$@"; do
        case "$a" in *\;) a="${a%;}\\;" ;; esac  # tmux ends a command at an argument's trailing ;
        cmd+=("$a")
    done
    _tmux_client_opts
    if [[ "${#_TMUX_OPTS[@]}" -gt 2 ]]; then
        export CLAUDE_CODE_TMUX_TRUECOLOR="${CLAUDE_CODE_TMUX_TRUECOLOR:-1}"  # else Claude Code clamps to 256 colors in tmux
    fi
    # Panes start from the server's environment: copy this launch's variables over it and clear the ones it lacks.
    # The server must be up before it is read, or a launch racing this one could start it with another account's.
    _tmux_start 2>/dev/null || { command sleep 1; _tmux_start; }  # a server whose last session just ended is still exiting
    vars="$({ _tmux show-environment -g; "${_RUN_ENV[@]}"; compgen -e | command sed 's/$/=/'; } \
        | command sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*%*\)=.*/\1/p' | command sort -u | command tr '\n' ' ')"
    if [[ "$(printf '%s ' "$vars" "$_TMUX_PANE_SH" "${cmd[@]}" | command wc -c)" -ge 16000 ]]; then
        _tmux set-option -s exit-empty on
        rdf_die "arguments too long for --tmux (tmux takes 16 KB); put a long prompt in a file and point to it"
    fi
    trap '' INT QUIT TSTP  # a key pressed as the tool exits must not lose its status and last screen
    "${_RUN_ENV[@]}" tmux "${_TMUX_OPTS[@]}" -f "${RDF_LIBDIR}/tmux.conf" \
        set-option -g update-environment "$vars" \; \
        new-session -s "$name" -n "$tool" sh -c "$_TMUX_PANE_SH" rdf "${cmd[@]}" \; \
        set-option -gu update-environment \; \
        set-option -s exit-empty on \; \
        set-option @rdf_tool "$tool" \; \
        set-option -p @rdf_run "$run" || rc=$?
    if [[ "$rc" -ne 0 ]]; then
        _tmux set-option -s exit-empty on 2>/dev/null || true  # the server may be gone
        return "$rc"
    fi
    _tmux_finish "$run"
}

# _tmux_attach NAME — attach this terminal to a running session
_tmux_attach() {
    local key
    if [[ -n "${TMUX:-}" ]]; then
        case "${TMUX%%,*}" in
            */rdf) _tmux switch-client -t "=$1"; return ;;
        esac
        rdf_die "already inside another tmux; detach from it first"
    fi
    key="$(_tmux list-panes -s -t "=$1" -F '#{@rdf_run}' | command sed '/./!d;q')"
    _tmux_client_opts
    trap '' INT QUIT TSTP  # as in _tmux_launch
    command tmux "${_TMUX_OPTS[@]}" attach-session -d -E -t "=$1" || return
    [[ -z "$key" ]] || _tmux_finish "$key"
}

_tmux_rows() {
    local rc clients name tool acct started dir title state login
    printf 'NAME|TOOL|ACCOUNT|EXPIRES|STATE|STARTED|DIRECTORY|TITLE\n'
    while IFS='|' read -r rc clients name tool acct started dir title; do
        state=detached
        [[ "$clients" -eq 0 ]] || state=attached
        [[ -z "$rc" ]] || state=exited
        case "$dir" in "$HOME"|"$HOME"/*) dir="~${dir#"$HOME"}" ;; esac
        login=-
        [[ "$tool" != claude || -z "$acct" ]] || login="$(_account_login_left "$(_account_login_until "$acct")")"
        printf '%s|%s|%s|%s|%s|%s|%s|%s\n' "$name" "${tool:--}" "${acct:--}" "$login" "$state" "$started" "$dir" "$title"
    done < <(_tmux list-sessions -F '#{@rdf_exit}|#{session_attached}|#{session_name}|#{@rdf_tool}|#{RDF_ACCOUNT}|#{t/p:session_created}|#{session_path}|#{=60:pane_title}' 2>/dev/null)  # no server = empty list
}

# _tmux_list — the rows with each column but the title padded to its widest value
_tmux_list() {
    _tmux_rows | command awk -F'|' '
        { for (i = 1; i <= 7; i++) { c[NR, i] = $i; if (length($i) > w[i]) w[i] = length($i) }
          t[NR] = $8; for (i = 9; i <= NF; i++) t[NR] = t[NR] "|" $i }
        END { for (r = 1; r <= NR; r++) {
                line = ""; for (i = 1; i <= 7; i++) line = line sprintf("%-" w[i] "s ", c[r, i])
                print line t[r] } }'
}

cmd_attach() {
    local pane rc clients who name all="" idle="" n_all=0 n_idle=0
    case "${1:-}" in
        help|--help|-h) _attach_usage; return 0 ;;
    esac
    [[ $# -le 1 ]] || { echo "rdf: error: usage: rdf attach [NAME | list]" >&2; exit 2; }
    _tmux_require
    while IFS='|' read -r pane rc clients who name; do
        [[ -n "$name" ]] || continue
        all="$name"; n_all=$((n_all + 1))
        if [[ "$clients" -eq 0 && -z "$rc" ]]; then
            idle="$name"; n_idle=$((n_idle + 1))
        fi
    done < <(_tmux_sessions)
    case "${1:-}" in
        list)
            if [[ "$n_all" -eq 0 ]]; then echo "No sessions. Start one with: rdf c --tmux"; else _tmux_list; fi
            return 0 ;;
        -*) echo "rdf: error: unknown option: $1 (usage: rdf attach [NAME | list])" >&2; exit 2 ;;
    esac
    [[ "$n_all" -gt 0 ]] || rdf_die "no sessions; start one with: rdf c --tmux"
    case "${1:-}" in
        "")
            if [[ "$n_all" -eq 1 ]]; then
                name="$all"
            elif [[ "$n_idle" -eq 1 ]]; then
                name="$idle"
            else
                _tmux_list
                echo "rdf: error: several sessions; name one: rdf attach NAME" >&2
                exit 2
            fi ;;
        *) name="$1" ;;
    esac
    _tmux_find "$name" || rdf_die "no session named ${name} — run 'rdf attach list'"
    if [[ -n "$_TMUX_EXIT" ]]; then
        _tmux_finish "$_TMUX_ID"
        return
    fi
    _tmux_require_tty "rdf attach"
    _tmux_attach "$name"
}
