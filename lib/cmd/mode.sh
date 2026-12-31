#!/usr/bin/env bash
# lib/cmd/mode.sh — rdf mode subcommand
# (C) 2026 R-fx Networks <proj@rfxn.com>
# GNU GPL v2
# Sourced by bin/rdf — do not execute directly

_mode_usage() {
    cat <<'USAGE'
Usage: rdf mode [NAME | list] [PATH]

Say what you are doing in a project (default: the current directory), so agents
work that way until you switch. Writes the mode's rules to
.rdf/governance/mode.md and its name to .rdf/governance/index.md.

  rdf mode             Show the mode that is set
  rdf mode list        Show every mode
  rdf mode security    Switch
  rdf mode dev         Back to the default

Short names: dev, docs, debug, refactor.
USAGE
}

# name|modes/ directory|purpose
_MODE_TABLE='development|development|the default: features, fixes, tests first
security|security-assessment|threat modeling, vulnerability analysis, hardening
performance|performance-audit|profiling and optimization, with measurements
migration|migration|upgrades, platform moves, data changes, with a way back
refactoring|refactoring|moving and restructuring code without changing behavior
debugging|debugging|finding a root cause before fixing it
documentation|documentation|writing docs that match the code'

# _mode_row NAME — the table row for a mode name, alias or directory; 1 when unknown
_mode_row() {
    local want="$1" row dir
    case "$want" in
        dev) want=development ;; docs) want=documentation ;;
        debug) want=debugging ;; refactor) want=refactoring ;;
    esac
    while IFS= read -r row; do
        dir="${row#*|}"
        if [[ "${row%%|*}" == "$want" || "${dir%%|*}" == "$want" ]]; then
            printf '%s\n' "$row"
            return 0
        fi
    done <<< "$_MODE_TABLE"
    return 1
}

# _mode_current GOVERNANCE_DIR — the mode the index names, as its public name
_mode_current() {
    local set_to="" row
    [[ ! -f "$1/index.md" ]] || set_to="$(command sed -n 's/^- Mode: *//p' "$1/index.md" | command sed -n 1p)"
    if row="$(_mode_row "$set_to")"; then printf '%s\n' "${row%%|*}"; else echo development; fi
}

cmd_mode() {
    local name="" path="." row dir gov old tmp
    case "${1:-}" in
        help|--help|-h) _mode_usage; return 0 ;;
        -*) rdf_die "unknown option: $1 — run 'rdf mode help'" ;;
    esac
    [[ $# -le 2 ]] || rdf_die "too many arguments — run 'rdf mode help'"
    name="${1:-}"
    path="${2:-.}"
    gov="${path}/.rdf/governance"

    if [[ -z "$name" ]]; then
        _mode_current "$gov"
        return 0
    fi
    if [[ "$name" == list ]]; then
        old="$(_mode_current "$gov")"
        while IFS='|' read -r name dir row; do
            if [[ "$name" == "$old" ]]; then printf '* '; else printf '  '; fi
            printf '%-14s %s\n' "$name" "$row"
        done <<< "$_MODE_TABLE"
        return 0
    fi

    row="$(_mode_row "$name")" || rdf_die "unknown mode: ${name} — run 'rdf mode list'"
    [[ -d "$gov" ]] || rdf_die "no governance in ${path} — run /r-init there first"
    name="${row%%|*}"
    dir="${row#*|}"; dir="${dir%%|*}"
    old="$(_mode_current "$gov")"

    if [[ "$name" == development ]]; then
        command rm -f "${gov}/mode.md"
    else
        rdf_require_file "${RDF_HOME}/modes/${dir}/context.md" "mode rules"
        command cp -f "${RDF_HOME}/modes/${dir}/context.md" "${gov}/mode.md"
        command chmod u+w "${gov}/mode.md"  # a plugin's copy can be read-only
    fi
    if [[ -f "${gov}/index.md" ]] && command grep -q '^- Mode:' "${gov}/index.md"; then
        tmp="$(command mktemp "${gov}/.index.XXXXXX")"
        command sed "s/^- Mode:.*/- Mode: ${name}/" "${gov}/index.md" > "$tmp"
        command cat "$tmp" > "${gov}/index.md"
        command rm -f "$tmp"
    else
        rdf_warn "no 'Mode:' line in ${gov}/index.md — run /r-refresh to add it"
    fi
    rdf_log "mode: ${old} -> ${name}"
}
