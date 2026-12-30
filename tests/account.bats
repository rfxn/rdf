#!/usr/bin/env bats
# tests/account.bats — rdf account: registry, shared-state links, list, remove, default, primary, dir
# (C) 2026 R-fx Networks <proj@rfxn.com>
# GNU GPL v2
#
# Hermetic: HOME is a mktemp dir per test.
#
# shellcheck disable=SC2154,SC2164,SC1090,SC1091,SC2016

RDF_SRC="$(cd "$(dirname "$BATS_TEST_FILENAME")/.." && pwd)"

_rdf() { bash "${RDF_SRC}/bin/rdf" "$@"; }

setup() {
    HOME="$(mktemp -d)"
    export HOME
    unset RDF_CLAUDE_ACCOUNT RDF_ACCOUNT CLAUDE_CONFIG_DIR
    mkdir -p "${HOME}/.claude/projects" "${HOME}/.claude/skills"
    printf '{}\n' > "${HOME}/.claude/settings.json"
    : > "${HOME}/.claude/history.jsonl"
}

teardown() { rm -rf "$HOME" 2>/dev/null || true; }  # cleanup, ignore errors

@test "add --primary registers ~/.claude; add <name> links only shared entries present" {
    printf '{}\n' > "${HOME}/.claude/.credentials.json"
    printf '{}\n' > "${HOME}/.claude/remote-settings.json"
    run _rdf account add work --primary
    [ "$status" -eq 0 ]
    run _rdf account add personal
    [ "$status" -eq 0 ]
    d="${HOME}/.claude-personal"
    [ "$(stat -c %a "$d" 2>/dev/null || stat -f %Lp "$d")" = "700" ]  # GNU stat, then BSD
    for e in projects skills settings.json history.jsonl; do
        [ -L "${d}/${e}" ]
        [ "$(readlink "${d}/${e}")" = "${HOME}/.claude/${e}" ]
    done
    [ ! -e "${d}/.credentials.json" ]
    [ ! -e "${d}/remote-settings.json" ]
    [ ! -e "${d}/plans" ]
    [ "$(grep -c "$(printf '\t')" "${HOME}/.rdf/accounts")" = "2" ]
}

@test "link keeps an own copy and a foreign symlink, then picks up new ~/.claude entries" {
    mkdir -p "${HOME}/.claude-personal/projects" "${HOME}/elsewhere"
    printf 'mine\n' > "${HOME}/.claude-personal/projects/keep"
    ln -s "${HOME}/elsewhere" "${HOME}/.claude-personal/skills"
    ln -s "${HOME}/gone" "${HOME}/.claude-personal/settings.json"
    run _rdf account add personal
    [ "$status" -eq 0 ]
    [[ "$output" == *"kept ${HOME}/.claude-personal/projects (own copy"* ]]
    [[ "$output" == *"kept ${HOME}/.claude-personal/skills (links to ${HOME}/elsewhere"* ]]
    [[ "$output" == *"kept ${HOME}/.claude-personal/settings.json (links to ${HOME}/gone"* ]]
    [ ! -L "${HOME}/.claude-personal/projects" ]
    [ "$(cat "${HOME}/.claude-personal/projects/keep")" = "mine" ]
    [ "$(readlink "${HOME}/.claude-personal/skills")" = "${HOME}/elsewhere" ]
    [ ! -e "${HOME}/elsewhere/skills" ]
    [ -L "${HOME}/.claude-personal/history.jsonl" ]

    mkdir -p "${HOME}/.claude/plans"
    run _rdf account link personal
    [ "$status" -eq 0 ]
    [[ "$output" == *"personal: 3/6 shared entries linked (1 new, 3 kept)"* ]]
    [ "$(readlink "${HOME}/.claude-personal/plans")" = "${HOME}/.claude/plans" ]
    run _rdf account link
    [ "$status" -eq 0 ]
    [[ "$output" == *"(0 new, 3 kept)"* ]]
    [ ! -e "${HOME}/.claude/projects/projects" ]
}

@test "list marks the active account, reads each login and counts links" {
    printf '{"oauthAccount":{"emailAddress":"w@example.com","organizationName":"Work Org"}}\n' > "${HOME}/.claude.json"
    _rdf account add work --primary
    _rdf account add personal
    printf '{"oauthAccount":{"emailAddress":"p@example.com"}}\n' > "${HOME}/.claude-personal/.claude.json"
    _rdf account add spare
    rm "${HOME}/.claude-spare/skills"
    run _rdf account list
    [ "$status" -eq 0 ]
    [[ "$output" == *"* work           ~/.claude                primary  -            w@example.com (Work Org)"* ]]
    [[ "$output" == *"  personal       ~/.claude-personal       5/5      -            p@example.com"* ]]
    [[ "$output" == *"  spare          ~/.claude-spare          4/5      -            not logged in"* ]]
    RDF_CLAUDE_ACCOUNT=personal run _rdf account list
    [[ "$output" == *"  work "* ]]
    [[ "$output" == *"* personal "* ]]
    CLAUDE_CONFIG_DIR="${HOME}/.claude-spare/" run _rdf account list
    [[ "$output" == *"* spare "* ]]
    [[ "$output" == *"  work "* ]]
    CLAUDE_CONFIG_DIR=/elsewhere run _rdf account list
    [[ "$output" != *"* "* ]]
}

# _creds DIR SECONDS|out — a Claude login that expires SECONDS from now, or a logged-out one
_creds() {
    if [ "$2" = out ]; then
        printf '{"claudeAiOauth":{"accessToken":"","refreshToken":"","expiresAt":0}}\n'
    else
        printf '{"claudeAiOauth":{"accessToken":"SECRET-A","refreshToken":"SECRET-R","expiresAt":1,"refreshTokenExpiresAt":%s}}\n' \
            "$(( ($(date +%s) + $2) * 1000 + 500 ))"
    fi > "$1/.credentials.json"
}

@test "login expiry: list shows time left, launch, use and doctor warn under 3 days or when out, and no token is printed" {
    _rdf account add work --primary
    for n in soon gone quiet; do _rdf account add "$n"; done
    _creds "${HOME}/.claude" $((20 * 86400 + 60))
    _creds "${HOME}/.claude-soon" $((30 * 3600 + 60))
    _creds "${HOME}/.claude-gone" out
    printf '{"claudeAiOauth":{"accessToken":"SECRET-A","refreshToken":"SECRET-R"}}\n' > "${HOME}/.claude-quiet/.credentials.json"
    run _rdf account list
    [ "$status" -eq 0 ]
    [[ "$output" =~ work\ +~/.claude\ +primary\ +20d\ \([A-Z][a-z][a-z]\ [0-9]+\)\  ]]
    [[ "$output" =~ soon\ +~/.claude-soon\ +[0-9/]+\ +30h\ \( ]]
    [[ "$output" =~ gone\ +~/.claude-gone\ +[0-9/]+\ +expired\  ]]
    [[ "$output" =~ quiet\ +~/.claude-quiet\ +[0-9/]+\ +-\  ]]
    [[ "$output" == *"warning: soon: Claude login expires in 30h ("*"); run /login"* ]]
    [[ "$output" == *"warning: gone: Claude login has expired; run /login"* ]]
    [[ "$output" != *"warning: work"* && "$output" != *"warning: quiet"* && "$output" != *SECRET* ]]
    mkdir -p "${HOME}/bin"
    printf '#!/bin/sh\necho UP\n' > "${HOME}/bin/claude"
    cp "${HOME}/bin/claude" "${HOME}/bin/codex"
    chmod +x "${HOME}/bin/claude" "${HOME}/bin/codex"
    PATH="${HOME}/bin:${PATH}"
    run _rdf c @soon
    [[ "$output" == *"warning: soon: Claude login expires in 30h"*UP ]]
    run _rdf c @work
    [ "$output" = UP ] || { echo "got: $output"; false; }
    run _rdf x @gone
    [ "$output" = UP ] || { echo "got: $output"; false; }
    run bash -c 'eval "$(bash "$0/bin/rdf" shell init)"; rdf use gone; echo "$RDF_ACCOUNT"' "$RDF_SRC"
    [[ "$output" == *"warning: gone: Claude login has expired"*$'\n'gone ]]
    run _rdf doctor --scope env "$HOME"
    [[ "$output" == *"[WARN]"*"soon: Claude login expires in 30h"* ]]
    [[ "$output" == *"[WARN]"*"gone: Claude login has expired"* ]]
    _creds "${HOME}/.claude-soon" -5
    run _rdf c @soon
    [[ "$output" == *"warning: soon: Claude login has expired"* ]]
}

@test "account lookups print nothing extra where SIGPIPE is ignored, as under CI runners and some services" {
    local i
    mkdir -p "${HOME}/.rdf"
    { printf 'work\t@primary\n'; for ((i = 0; i < 400; i++)); do printf 'acct%s\t/x/.claude-%s\n' "$i" "$i"; done; } > "${HOME}/.rdf/accounts"
    run bash -c 'trap "" PIPE; bash "$0/bin/rdf" account dir acct0 2>&1 | sort | uniq -c' "$RDF_SRC"
    [[ "$output" != *"Broken pipe"* ]] || { echo "${output:0:300}"; false; }
    run bash -c 'trap "" PIPE; source "$0/lib/rdf_common.sh"; source "$0/lib/cmd/account.sh"; _account_lookup work; _account_name_for_dir /x/.claude-0' "$RDF_SRC"
    [ "$output" = $'@primary\nacct0' ] || { echo "got: ${output:0:300}"; false; }
}

@test "status line: the account segment warns only when its login is out or has under 3 days left" {
    _rdf account add work --primary
    _bar() { printf '{"model":{"display_name":"M"},"cwd":"%s"}' "$HOME" | bash "${RDF_SRC}/canonical/scripts/context-bar.sh" | sed $'s/\033\\[[0-9;]*m//g'; }
    run _bar
    [[ "$output" == *"| 👤 work | "* ]]
    _creds "${HOME}/.claude" $((4 * 86400))
    run _bar
    [[ "$output" == *"| 👤 work | "* ]]
    _creds "${HOME}/.claude" $((60 * 3600))
    run _bar
    [[ "$output" == *"| 👤 work login 2d | "* ]]
    _creds "${HOME}/.claude" $((5 * 3600 + 60))
    run _bar
    [[ "$output" == *"| 👤 work login 5h | "* ]]
    _creds "${HOME}/.claude" out
    run _bar
    [[ "$output" == *"| 👤 work login expired | "* && "$output" != *SECRET* ]]
}

@test "list with no registry prints the setup hint" {
    run _rdf account list
    [ "$status" -eq 0 ]
    [[ "$output" == *"rdf account add <name> --primary"* ]]
}

@test "dir prints empty for primary, the dir otherwise, and fails on unknown names" {
    _rdf account add work --primary
    _rdf account add personal
    run _rdf account dir work
    [ "$status" -eq 0 ]
    [ "$output" = "" ]
    run _rdf account dir personal
    [ "$output" = "${HOME}/.claude-personal" ]
    run _rdf account dir nope
    [ "$status" -ne 0 ]
    [[ "$output" == *"unknown account: nope (registered: work personal)"* ]]
}

@test "primary is a registry marker, independent of how HOME is spelled" {
    _rdf account add work --primary
    [ "$(grep -c "^work$(printf '\t')@primary$" "${HOME}/.rdf/accounts")" = "1" ]
    HOME="${HOME}//" run _rdf account dir work
    [ "$status" -eq 0 ]
    [ "$output" = "" ]
    HOME="$(dirname "$HOME")/./$(basename "$HOME")" run _rdf account dir work
    [ "$output" = "" ]
}

@test "registry: hand edits without a final newline and malformed rows are handled" {
    mkdir -p "${HOME}/.rdf"
    printf '# hand edited\nbroken\t\nrel\tnot/absolute\nwork\t@primary' > "${HOME}/.rdf/accounts"
    [ -z "$(_rdf account dir work 2>/dev/null)" ]  # stdout only; malformed-row warnings go to stderr
    run _rdf account dir broken
    [ "$status" -ne 0 ]
    [[ "$output" == *"skipping malformed row"* ]]
    [[ "$output" == *"unknown account: broken"* ]]
    run _rdf account add personal
    [ "$status" -eq 0 ]
    [ "$(_rdf account dir personal 2>/dev/null)" = "${HOME}/.claude-personal" ]  # stdout only
    [ -z "$(_rdf account dir work 2>/dev/null)" ]  # stdout only
}

@test "dir fails when an account's config dir was deleted" {
    _rdf account add personal
    rm -rf "${HOME}/.claude-personal"
    run _rdf account dir personal
    [ "$status" -ne 0 ]
    [[ "$output" == *"config dir missing"* ]]
}

@test "add, remove, re-add keeps the config dir and its login" {
    _rdf account add personal
    printf '{}\n' > "${HOME}/.claude-personal/.credentials.json"
    run _rdf account remove personal
    [ "$status" -eq 0 ]
    [[ "$output" == *"config dir kept: ~/.claude-personal"* ]]
    [ -d "${HOME}/.claude-personal" ]
    [ -L "${HOME}/.claude-personal/projects" ]
    [ "$(grep -vc '^#' "${HOME}/.rdf/accounts" || true)" = "0" ]  # grep -c exits 1 on zero
    run _rdf account dir personal
    [ "$status" -ne 0 ]
    run _rdf account add personal
    [ "$status" -eq 0 ]
    [[ "$output" == *"5/5 shared entries linked (0 new, 0 kept)"* ]]
    [ -f "${HOME}/.claude-personal/.credentials.json" ]
}

@test "default stores a registered account; list shows it; - and removing that account clear it" {
    _rdf account add work --primary
    _rdf account add personal
    D="${HOME}/.rdf/accounts.default"
    run _rdf account default nope
    [ "$status" -eq 2 ]
    [[ "$output" == *"unknown account: nope"* ]]
    [ ! -e "$D" ]
    run _rdf account default
    [ "$status" -ne 0 ]
    run _rdf account default personal
    [ "$status" -eq 0 ]
    [ "$(cat "$D")" = "personal" ]
    run _rdf account list
    [ "${lines[3]}" = "default: personal (launches without @name or rdf use)" ]
    run _rdf account default -
    [ "$status" -eq 0 ]
    [ ! -e "$D" ]
    run _rdf account list
    [[ "$output" != *"default:"* ]]

    _rdf account default work
    _rdf account remove personal
    [ "$(cat "$D")" = "work" ]
    run _rdf account remove work
    [[ "$output" == *"default cleared"* ]]
    [ ! -e "$D" ]
}

@test "add links sessions to ~/.claude/sessions, creating it 700 when absent, never creating ~/.claude" {
    [ ! -e "${HOME}/.claude/sessions" ]
    run _rdf account add personal
    [ "$status" -eq 0 ]
    [ -d "${HOME}/.claude/sessions" ]
    [ "$(_mode "${HOME}/.claude/sessions")" = "700" ]
    [ "$(readlink "${HOME}/.claude-personal/sessions")" = "${HOME}/.claude/sessions" ]
    [[ "$output" == *"personal: 5/5 shared entries linked (5 new, 0 kept)"* ]]
    rm -rf "${HOME}/.claude"
    run _rdf account add spare
    [ "$status" -eq 0 ]
    [ ! -e "${HOME}/.claude" ]
}

@test "link merges a real sessions dir into ~/.claude/sessions; a same-name file or symlink leaves it unmerged" {
    _rdf account add personal
    S="${HOME}/.claude/sessions"
    P="${HOME}/.claude-personal"
    rm "${P}/sessions"
    mkdir "${P}/sessions" "${HOME}/elsewhere"
    printf 'live\n' > "${P}/sessions/111.json"
    printf 'k\n' > "${P}/sessions/111.abc.key"
    printf 'dot\n' > "${P}/sessions/.hidden"
    run _rdf account link personal
    [ "$status" -eq 0 ]
    [[ "$output" == *"personal: moved 3 entries from ${P}/sessions into ${S}"* ]]
    [[ "$output" == *"personal: 5/5 shared entries linked (1 new, 0 kept)"* ]]
    [ "$(readlink "${P}/sessions")" = "$S" ]
    [ "$(cat "${S}/111.json")" = "live" ]
    [ "$(cat "${S}/111.abc.key")" = "k" ]
    [ "$(cat "${S}/.hidden")" = "dot" ]

    rm "${P}/sessions"
    mkdir "${P}/sessions"
    printf 'stale\n' > "${P}/sessions/111.json"
    printf 'new\n' > "${P}/sessions/222.json"
    ln -s "${HOME}/elsewhere" "${P}/sessions/lnk"
    run _rdf account link personal
    [ "$status" -eq 0 ]
    [[ "$output" == *"kept ${P}/sessions/111.json (${S}/111.json already exists"* ]]
    [[ "$output" == *"kept ${P}/sessions/lnk (a symlink"* ]]
    [[ "$output" == *"kept ${P}/sessions unmerged; resolve the entries above, then re-run 'rdf account link personal'"* ]]
    [[ "$output" != *"personal: moved"* ]]
    [[ "$output" == *"personal: 4/5 shared entries linked (0 new, 1 kept)"* ]]
    [ -d "${P}/sessions" ]
    [ ! -L "${P}/sessions" ]
    [ "$(cat "${S}/111.json")" = "live" ]
    [ "$(cat "${P}/sessions/111.json")" = "stale" ]
    [ "$(cat "${P}/sessions/222.json")" = "new" ]
    [ ! -e "${S}/222.json" ]
    [ "$(readlink "${P}/sessions/lnk")" = "${HOME}/elsewhere" ]
    [ ! -L "${S}/lnk" ]

    rm "${P}/sessions/lnk"
    run _rdf account link personal
    [ "$status" -eq 0 ]
    [[ "$output" == *"kept ${P}/sessions unmerged"* ]]
    [ "$(cat "${P}/sessions/222.json")" = "new" ]
    [ ! -e "${S}/222.json" ]

    rm "${P}/sessions/111.json"
    run _rdf account link personal
    [ "$status" -eq 0 ]
    [[ "$output" == *"personal: moved 1 entries from ${P}/sessions into ${S}"* ]]
    [ "$(readlink "${P}/sessions")" = "$S" ]
    [ "$(cat "${S}/222.json")" = "new" ]

    rm "${P}/sessions"
    ln -s "${HOME}/elsewhere" "${P}/sessions"
    printf 'other\n' > "${HOME}/elsewhere/333.json"
    run _rdf account link personal
    [ "$status" -eq 0 ]
    [[ "$output" == *"kept ${P}/sessions (links to ${HOME}/elsewhere, not ${S})"* ]]
    [ "$(readlink "${P}/sessions")" = "${HOME}/elsewhere" ]
    [ "$(cat "${HOME}/elsewhere/333.json")" = "other" ]
    [ ! -e "${S}/333.json" ]
}

# _rdfs — rdf with the uname/ps/mv/awk stubs from _swap_fixture first on PATH
_rdfs() { PATH="${HOME}/bin:${PATH}" bash "${RDF_SRC}/bin/rdf" "$@"; }

# _swap_fixture — work (primary) and personal logged in, with plugins; spare not logged in
_swap_fixture() {
    REAL_MV="$(command -v mv)"
    REAL_AWK="$(command -v awk)"
    export REAL_MV REAL_AWK
    mkdir -p "${HOME}/bin" "${HOME}/.claude/plugins"
    printf '#!/bin/sh\necho "${UNAME_S:-Linux}"\n' > "${HOME}/bin/uname"
    printf '#!/bin/sh\n[ ! -f "$HOME/ps.out" ] || cat "$HOME/ps.out"\n' > "${HOME}/bin/ps"
    cat > "${HOME}/bin/mv" <<'STUB'
#!/bin/sh
if [ -n "${MV_FAIL:-}" ]; then
    case "$1" in *"$MV_FAIL") [ -z "${MV_RECREATE:-}" ] || : > "$MV_RECREATE"; exit 1 ;; esac
fi
exec "$REAL_MV" "$@"
STUB
    cat > "${HOME}/bin/awk" <<'STUB'
#!/bin/sh
if [ -n "${AWK_FAIL:-}" ]; then
    case "$*" in *"$AWK_FAIL"*) exit 1 ;; esac
fi
exec "$REAL_AWK" "$@"
STUB
    chmod +x "${HOME}/bin/uname" "${HOME}/bin/ps" "${HOME}/bin/mv" "${HOME}/bin/awk"
    printf '{"oauthAccount":{"emailAddress":"w@example.com","organizationName":"Work Org"}}\n' > "${HOME}/.claude.json"
    printf 'work\n' > "${HOME}/.claude/.credentials.json"
    printf 'work\n' > "${HOME}/.claude/policy-limits.json"
    printf '{"a":[{"installPath":"%s/.claude/plugins/cache/a"}]}\n' "$HOME" > "${HOME}/.claude/plugins/installed_plugins.json"
    printf '{ }\n' > "${HOME}/.claude/plugins/blocklist.json"
    _rdf account add work --primary
    _rdf account add personal
    _rdf account add spare
    P="${HOME}/.claude-personal"
    W="${HOME}/.claude-work"
    mkdir -p "${P}/plugins" "${P}/plans"
    printf '{"oauthAccount":{"emailAddress":"p@example.com"}}\n' > "${P}/.claude.json"
    printf 'personal\n' > "${P}/.credentials.json"
    printf 'mine\n' > "${P}/plans/p.md"
    printf '{"m":{"installLocation":"%s/plugins/marketplaces/m","other":"/x%s/plugins"}}\n' "$P" "$P" \
        > "${P}/plugins/known_marketplaces.json"
    chmod 644 "${P}/plugins/known_marketplaces.json"
}

# _tree — every path under HOME (stubs excluded) with link targets and file checksums
_tree() {
    local p
    find "$HOME" -path "${HOME}/bin" -prune -o -print | LC_ALL=C sort | while IFS= read -r p; do
        if [ -L "$p" ]; then
            echo "$p -> $(readlink "$p")"
        elif [ -f "$p" ]; then
            echo "$p $(cksum < "$p")"
        else
            echo "$p"
        fi
    done
}

_mode() { stat -c %a "$1" 2>/dev/null || stat -f %Lp "$1"; }  # GNU stat, then BSD

@test "primary swaps logins, .claude.json, plugins and org policy; shared state stays in ~/.claude" {
    _swap_fixture
    printf '{}\n' > "${HOME}/.claude/.claude.json"
    run _rdfs account primary personal
    [ "$status" -eq 0 ]
    [[ "$output" == *"primary is now personal; launch work with 'rdf run claude @work'"* ]]
    [[ "$output" == *"left in place: ${HOME}/.claude/.claude.json"* ]]
    [ -f "${HOME}/.claude/.claude.json" ]
    [ "$(cat "${HOME}/.claude/.credentials.json")" = "personal" ]
    [ "$(cat "${W}/.credentials.json")" = "work" ]
    [ "$(cat "${W}/policy-limits.json")" = "work" ]
    [ ! -e "${HOME}/.claude/policy-limits.json" ]
    [ "$(jq -r .oauthAccount.emailAddress "${HOME}/.claude.json")" = "p@example.com" ]
    [ "$(jq -r .oauthAccount.emailAddress "${W}/.claude.json")" = "w@example.com" ]
    [ "$(jq -r .m.installLocation "${HOME}/.claude/plugins/known_marketplaces.json")" = "${HOME}/.claude/plugins/marketplaces/m" ]
    [ "$(jq -r .m.other "${HOME}/.claude/plugins/known_marketplaces.json")" = "/x${P}/plugins" ]
    [ "$(_mode "${HOME}/.claude/plugins/known_marketplaces.json")" = "644" ]
    [ "$(jq -r '.a[0].installPath' "${W}/plugins/installed_plugins.json")" = "${W}/plugins/cache/a" ]
    [ "$(cat "${W}/plugins/blocklist.json")" = "{ }" ]
    [ -d "${HOME}/.claude/sessions" ]
    [ ! -L "${HOME}/.claude/sessions" ]
    [ "$(cat "${HOME}/.claude/plans/p.md")" = "mine" ]
    [ -d "${HOME}/.claude/projects" ]
    [ ! -L "${HOME}/.claude/projects" ]
    [ "$(_mode "$W")" = "700" ]
    for e in projects skills settings.json history.jsonl plans sessions; do
        [ "$(readlink "${W}/${e}")" = "${HOME}/.claude/${e}" ]
    done
    [ "$(readlink "${HOME}/.claude-spare/projects")" = "${HOME}/.claude/projects" ]
    [ "$(readlink "${HOME}/.claude-spare/plans")" = "${HOME}/.claude/plans" ]
    [ ! -e "$P" ]
    [ -z "$(_rdf account dir personal)" ]
    [ "$(_rdf account dir work)" = "$W" ]
    run _rdf account list
    [[ "$output" == *"personal       ~/.claude                primary  -            p@example.com"* ]]
    [[ "$output" == *"work           ~/.claude-work           6/6      -            w@example.com (Work Org)"* ]]
}

@test "primary --dry-run lists the moves and changes nothing; every refusal changes nothing" {
    _swap_fixture
    before="$(_tree)"
    run _rdfs account primary personal --dry-run
    [ "$status" -eq 0 ]
    [[ "$output" == *"move ~/.claude/.credentials.json -> ~/.claude-work/.credentials.json"* ]]
    [[ "$output" == *"move ~/.claude.json -> ~/.claude-work/.claude.json"* ]]
    [[ "$output" == *"move ~/.claude-personal/.claude.json -> ~/.claude.json"* ]]
    [[ "$output" == *"move ~/.claude-personal/plans -> ~/.claude/plans"* ]]
    [[ "$output" == *"then: registry personal -> primary, work -> ~/.claude-work"* ]]
    [[ "$output" != *"~/.claude/projects"* ]]
    [[ "$output" == *"dry run: nothing changed"* ]]
    [ "$(_tree)" = "$before" ]

    run _rdfs account primary nope
    [ "$status" -eq 2 ]
    run _rdfs account primary
    [ "$status" -eq 1 ]
    [[ "$output" == *"primary requires <name>"* ]]
    run _rdfs account primary personal -x
    [ "$status" -eq 1 ]
    [[ "$output" == *"unknown option: -x"* ]]
    run _rdfs account primary work
    [ "$status" -eq 1 ]
    [[ "$output" == *"work is already the primary account"* ]]
    run _rdfs account primary spare
    [ "$status" -eq 1 ]
    [[ "$output" == *"spare is not logged in"* ]]
    UNAME_S=Darwin run _rdfs account primary personal
    [ "$status" -eq 1 ]
    [[ "$output" == *"not supported on macOS"* ]]

    mkdir "$W"
    run _rdfs account primary personal
    [ "$status" -eq 1 ]
    [[ "$output" == *"${W} already exists"* ]]
    rmdir "$W"

    rm "${P}/skills"
    mkdir "${P}/skills"
    run _rdfs account primary personal
    [ "$status" -eq 1 ]
    [[ "$output" == *"${P}/skills is not a link to ${HOME}/.claude/skills"* ]]
    rmdir "${P}/skills"
    ln -s "${HOME}/.claude/skills" "${P}/skills"

    mkdir "${HOME}/.claude/ide"
    ln -s "${HOME}/.claude/ide" "${P}/ide"
    run _rdfs account primary personal
    [ "$status" -eq 1 ]
    [[ "$output" == *"${P}/ide is a symlink"* ]]
    rm "${P}/ide"
    rmdir "${HOME}/.claude/ide"

    printf '{}\n' > "${HOME}/.claude/sessions/$$.json"
    run _rdfs account primary personal
    [ "$status" -eq 1 ]
    [[ "$output" == *"running: pid $$ (${HOME}/.claude/sessions/$$.json)"* ]]
    [[ "$output" == *"quit every Claude Code session"* ]]
    run _rdfs account primary personal --dry-run
    [ "$status" -eq 0 ]
    [[ "$output" == *"running: pid $$"* ]]
    rm "${HOME}/.claude/sessions/$$.json"

    mkdir -p "${P}/daemon"
    printf '{"proto":1,"supervisorPid":%s,"workers":{}}\n' "$$" > "${P}/daemon/roster.json"
    run _rdfs account primary personal
    [ "$status" -eq 1 ]
    [[ "$output" == *"running: pid $$ (${P}/daemon/roster.json)"* ]]
    rm -r "${P}/daemon"

    printf '4242 claude claude --resume\n4243 2.1.309 /opt/x/claude/versions/2.1.309 --bg-spare\n' > "${HOME}/ps.out"
    run _rdfs account primary personal
    [ "$status" -eq 1 ]
    [[ "$output" == *"running: pid 4242 (claude process)"* ]]
    [[ "$output" == *"running: pid 4243 (claude process)"* ]]
    rm "${HOME}/ps.out"
    [ "$(_tree)" = "$before" ]
}

@test "primary on an account with a pre-link sessions dir points to rdf account link, then swaps after it" {
    _swap_fixture
    rm "${P}/sessions"
    mkdir "${P}/sessions"
    printf 'old\n' > "${P}/sessions/9999999.json"
    before="$(_tree)"
    for args in "personal --dry-run" "personal"; do
        IFS=' ' read -r -a argv <<< "$args"
        run _rdfs account primary "${argv[@]}"
        [ "$status" -eq 1 ]
        [[ "$output" == *"${P}/sessions is not merged into ${HOME}/.claude/sessions yet; run 'rdf account link personal' first"* ]]
        [[ "$output" != *"merge it in and remove it first"* ]]
    done
    [ "$(_tree)" = "$before" ]
    run _rdf account link personal
    [ "$status" -eq 0 ]
    run _rdfs account primary personal
    [ "$status" -eq 0 ]
    [[ "$output" == *"primary is now personal"* ]]
    [ "$(cat "${HOME}/.claude/sessions/9999999.json")" = "old" ]
    [ "$(readlink "${W}/sessions")" = "${HOME}/.claude/sessions" ]
}

@test "primary undoes every move when a move or the registry write fails" {
    _swap_fixture
    before="$(_tree)"
    MV_FAIL=".claude-personal/.claude.json" run _rdfs account primary personal
    [ "$status" -eq 1 ]
    [[ "$output" == *"could not move ${P}/.claude.json; every move was undone"* ]]
    [ "$(_tree)" = "$before" ]
    AWK_FAIL=".rdf/accounts" run _rdfs account primary personal
    [ "$status" -eq 1 ]
    [[ "$output" == *"could not write ${HOME}/.rdf/accounts; every move was undone"* ]]
    [ "$(_tree)" = "$before" ]
}

@test "primary undo never moves onto a path recreated mid-swap" {
    _swap_fixture
    MV_FAIL=".claude-personal/.claude.json" MV_RECREATE="${HOME}/.claude/policy-limits.json" \
        run _rdfs account primary personal
    [ "$status" -eq 1 ]
    [[ "$output" == *"could not restore ${HOME}/.claude/policy-limits.json: it was recreated; the original is at ${W}/policy-limits.json"* ]]
    [[ "$output" == *"some moves could not be undone"* ]]
    [ "$(cat "${W}/policy-limits.json")" = "work" ]
    [ ! -s "${HOME}/.claude/policy-limits.json" ]
    [ "$(cat "${HOME}/.claude/.credentials.json")" = "work" ]
    [ "$(cat "${P}/.credentials.json")" = "personal" ]
    [ "$(_rdf account dir personal)" = "$P" ]
}

@test "primary with no primary registered refuses" {
    _rdf account add personal
    printf '{}\n' > "${HOME}/.claude-personal/.credentials.json"
    run _rdf account primary personal
    [ "$status" -eq 1 ]
    [[ "$output" == *"no primary account registered"* ]]
}

@test "add rejects bad names, duplicates, a second primary and a missing ~/.claude" {
    for bad in "../x" "A" "a/b" "agent-ci" "$(printf 'a%.0s' {1..33})"; do
        run _rdf account add "$bad"
        [ "$status" -ne 0 ]
        [[ "$output" == *"invalid account name"* ]]
    done
    run _rdf account add
    [ "$status" -ne 0 ]
    run _rdf account add -x
    [[ "$output" == *"unknown option: -x"* ]]
    run _rdf account add a b
    [[ "$output" == *"unexpected argument: b"* ]]
    _rdf account add --primary work
    run _rdf account add other --primary
    [ "$status" -ne 0 ]
    [[ "$output" == *"already registered as: work"* ]]
    run _rdf account add work
    [ "$status" -ne 0 ]
    [[ "$output" == *"account already registered: work"* ]]
    run _rdf account link work
    [ "$status" -ne 0 ]
    [[ "$output" == *"primary account"* ]]
    [ ! -e "${HOME}/.claude-A" ]

    rm -rf "${HOME}/.claude" "${HOME}/.rdf"
    run _rdf account add work --primary
    [ "$status" -ne 0 ]
    [[ "$output" == *"run claude once and log in first"* ]]
}

@test "codex: with ~/.codex present, add creates ~/.codex-<name> (700) linking shared entries and the session dirs it creates in ~/.codex, never auth.json or state; without it, none" {
    run _rdf account add work --primary
    run _rdf account add solo
    [ ! -e "${HOME}/.codex-solo" ]
    mkdir -p "${HOME}/.codex/skills"
    printf 'model = "x"\n' > "${HOME}/.codex/config.toml"
    printf '{}\n' > "${HOME}/.codex/auth.json"
    : > "${HOME}/.codex/state_5.sqlite"
    run _rdf account add personal
    [ "$status" -eq 0 ]
    [[ "$output" == *"personal (codex): 4/4 shared entries linked (4 new, 0 kept)"* ]]
    x="${HOME}/.codex-personal"
    [ "$(stat -c %a "$x" 2>/dev/null || stat -f %Lp "$x")" = "700" ]  # GNU stat, then BSD
    for e in config.toml sessions archived_sessions skills; do
        [ "$(readlink "${x}/${e}")" = "${HOME}/.codex/${e}" ]
    done
    [ ! -e "${x}/auth.json" ]
    [ ! -e "${x}/state_5.sqlite" ]
    [ ! -e "${HOME}/.codex-work" ]
}

@test "codex: link never creates a Codex home, re-links one the user made; list shows each account's Codex state; dir --codex prints the home; remove keeps it" {
    run _rdf account add work --primary
    run _rdf account add personal
    mkdir -p "${HOME}/.codex/sessions"
    run _rdf account list
    [[ "$output" == *"CODEX"* ]]
    run _rdf account dir personal --codex
    [ "$output" = "" ]
    run _rdf account link
    [ "$status" -eq 0 ]
    [ ! -e "${HOME}/.codex-personal" ]
    [[ "$output" == *"personal (codex): uses ~/.codex"* ]]
    run _rdf account dir personal --codex
    [ "$output" = "" ]
    mkdir -m 700 "${HOME}/.codex-personal"
    run _rdf account link
    [ "$status" -eq 0 ]
    [ -L "${HOME}/.codex-personal/sessions" ]
    [ ! -e "${HOME}/.codex-work" ]
    run _rdf account dir personal --codex
    [ "$output" = "${HOME}/.codex-personal" ]
    run _rdf account dir work --codex
    [ "$output" = "" ]
    run _rdf account dir personal --bogus
    [ "$status" -ne 0 ]
    printf '{}\n' > "${HOME}/.codex-personal/auth.json"
    run _rdf account list
    echo "$output" | grep -qE '^[ *] work .* ~/\.codex$'
    echo "$output" | grep -qE '^  personal .* own, logged in$'
    run _rdf account remove personal
    [[ "$output" == *"Codex home kept: ~/.codex-personal"* ]]
    [ -d "${HOME}/.codex-personal" ]
}
