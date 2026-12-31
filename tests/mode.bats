#!/usr/bin/env bats
# tests/mode.bats — rdf mode, rdf profile apply, and the prompts that rely on them
# (C) 2026 R-fx Networks <proj@rfxn.com>
# GNU GPL v2

RDF_SRC="$(cd "$(dirname "$BATS_TEST_FILENAME")/.." && pwd)"
RDF="$RDF_SRC/bin/rdf"

setup() {
    TEST_TMP="$(cd "$(mktemp -d)" && pwd -P)"
    export HOME="$TEST_TMP/home"
    P="$TEST_TMP/app"
    command mkdir -p "$HOME" "$P"
    git -C "$P" init -q
    printf 'flask\n' > "$P/requirements.txt"
}

teardown() { cd "$RDF_SRC" && command rm -rf "$TEST_TMP"; }

_governed() {
    command mkdir -p "$P/.rdf/governance"
    printf '# Governance Index\n\n## Project\n- Name: app\n- Mode: development\n- Plan: none\n' > "$P/.rdf/governance/index.md"
}

@test "rdf mode writes the mode's rules where agents read them, and names it in the index" {
    _governed
    run bash "$RDF" mode security "$P"
    [ "$status" -eq 0 ]
    cmp "$RDF_SRC/modes/security-assessment/context.md" "$P/.rdf/governance/mode.md"
    grep -qx -- '- Mode: security' "$P/.rdf/governance/index.md"
    grep -qx -- '- Plan: none' "$P/.rdf/governance/index.md"
    [[ "$output" == *"development -> security"* ]]
}

@test "rdf mode development clears the rules of the mode before it" {
    _governed
    bash "$RDF" mode debug "$P"
    [ -f "$P/.rdf/governance/mode.md" ]
    run bash "$RDF" mode dev "$P"
    [ "$status" -eq 0 ]
    [ ! -e "$P/.rdf/governance/mode.md" ]
    grep -qx -- '- Mode: development' "$P/.rdf/governance/index.md"
}

@test "rdf mode takes every name and alias r-mode documents" {
    _governed
    local pair
    for pair in security:security security-assessment:security performance:performance performance-audit:performance \
                migration:migration refactoring:refactoring refactor:refactoring debugging:debugging debug:debugging \
                documentation:documentation docs:documentation development:development dev:development; do
        run bash "$RDF" mode "${pair%%:*}" "$P"
        [ "$status" -eq 0 ]
        grep -qx -- "- Mode: ${pair#*:}" "$P/.rdf/governance/index.md"
    done
}

@test "rdf mode with no name says which is set; list shows all seven" {
    _governed
    cd "$P"
    run bash "$RDF" mode
    [ "$output" = "development" ]
    bash "$RDF" mode migration
    run bash "$RDF" mode
    [ "$output" = "migration" ]
    run bash "$RDF" mode list
    [ "$status" -eq 0 ]
    [ "${#lines[@]}" -eq "$(find "$RDF_SRC/modes" -mindepth 1 -maxdepth 1 -type d | wc -l)" ]
    [[ "$output" == *"* migration"* ]]
}

@test "rdf mode refuses an unknown name and a project without governance, and changes nothing" {
    _governed
    bash "$RDF" mode security "$P"
    run bash "$RDF" mode nonsense "$P"
    [ "$status" -eq 1 ]
    grep -qx -- '- Mode: security' "$P/.rdf/governance/index.md"
    command mkdir -p "$TEST_TMP/bare"
    run bash "$RDF" mode security "$TEST_TMP/bare"
    [ "$status" -eq 1 ]
    [[ "$output" == *"/r-init"* ]]
    [ ! -e "$TEST_TMP/bare/.rdf" ]
}

@test "rdf profile apply writes the detected profiles' rules under .rdf/ and nothing else" {
    printf '# Mine\n' > "$P/CLAUDE.md"
    run bash "$RDF" profile apply "$P"
    [ "$status" -eq 0 ]
    [[ "$output" == *"core, python"* ]]
    cmp "$RDF_SRC/profiles/python/governance-template.md" "$P/.rdf/governance/reference/profile-python.md"
    cmp "$RDF_SRC/profiles/core/governance-template.md" "$P/.rdf/governance/reference/profile-core.md"
    [ ! -e "$P/.rdf/governance/reference/profile-shell.md" ]
    local f
    for f in "$RDF_SRC"/profiles/python/reference/*; do [ -f "$P/.rdf/governance/reference/${f##*/}" ]; done
    [ "$(cat "$P/CLAUDE.md")" = "# Mine" ]
    [ "$(ls "$P")" = "$(printf 'CLAUDE.md\nrequirements.txt')" ]
}

@test "rdf profile apply --type forces a set and refuses an unknown profile" {
    run bash "$RDF" profile apply --type rust,infrastructure "$P"
    [ "$status" -eq 0 ]
    [ -f "$P/.rdf/governance/reference/profile-rust.md" ]
    [ -f "$P/.rdf/governance/reference/profile-infrastructure.md" ]
    [ ! -e "$P/.rdf/governance/reference/profile-python.md" ]
    run bash "$RDF" profile apply --type nonsense "$P"
    [ "$status" -eq 1 ]
    run bash "$RDF" profile apply "$TEST_TMP/missing"
    [ "$status" -eq 1 ]
}

@test "both commands work from a read-only plugin copy of the repo" {
    local root="$TEST_TMP/cache/rdf/rdf/1.0.0"
    command mkdir -p "$root"
    (cd "$RDF_SRC" && tar cf - bin lib profiles modes reference VERSION) | tar xf - -C "$root"
    chmod -R a-w "$root"
    _governed
    PATH="$root/bin:$PATH" run rdf profile apply "$P"
    chmod -R u+w "$root"
    [ "$status" -eq 0 ]
    [ -f "$P/.rdf/governance/reference/profile-python.md" ]
    chmod -R a-w "$root"
    PATH="$root/bin:$PATH" run rdf mode security "$P"
    chmod -R u+w "$root"
    [ "$status" -eq 0 ]
    [ -s "$P/.rdf/governance/mode.md" ]
    # the project's copies stay writable, whoever runs this
    [ -z "$(find "$P/.rdf" ! -perm -200)" ]
}

@test "rdf mode changes nothing without an index that can name the mode" {
    command mkdir -p "$P/.rdf/governance/reference"
    run bash "$RDF" mode security "$P"
    [ "$status" -eq 1 ]
    [[ "$output" == *"/r-init"* ]]
    [ "$(ls "$P/.rdf/governance")" = reference ]
    printf '# Governance Index\n' > "$P/.rdf/governance/index.md"
    run bash "$RDF" mode security "$P"
    [ "$status" -eq 1 ]
    [ ! -e "$P/.rdf/governance/mode.md" ]
}

@test "rdf mode and rdf profile apply replace a symlink instead of writing through it" {
    _governed
    command mkdir -p "$P/.rdf/governance/reference"
    printf 'keep\n' > "$TEST_TMP/victim"
    ln -s "$TEST_TMP/victim" "$P/.rdf/governance/mode.md"
    ln -s "$TEST_TMP/victim" "$P/.rdf/governance/reference/profile-python.md"
    bash "$RDF" mode security "$P"
    bash "$RDF" profile apply "$P"
    [ "$(cat "$TEST_TMP/victim")" = keep ]
    [ ! -L "$P/.rdf/governance/mode.md" ]
}

@test "rdf profile apply again drops profiles that no longer match" {
    bash "$RDF" profile apply --type rust "$P"
    bash "$RDF" profile apply "$P"
    [ ! -e "$P/.rdf/governance/reference/profile-rust.md" ]
    [ -f "$P/.rdf/governance/reference/profile-python.md" ]
}

@test "detection skips ignored files in a subdirectory and in a git worktree" {
    command rm -f "$P/requirements.txt"
    command mkdir -p "$P/api/.venv"
    printf 'module x\n' > "$P/api/go.mod"
    printf 'x\n' > "$P/api/.venv/a.py"
    printf '.venv/\n*.php\n' > "$P/.gitignore"
    git -C "$P" add .gitignore api/go.mod
    git -C "$P" -c user.email=t@t -c user.name=t commit -qm x
    run bash "$RDF" profile apply "$P/api"
    [[ "$output" == *"applied: core, go" ]]
    git -C "$P" worktree add -q "$TEST_TMP/wt"
    printf 'x\n' > "$TEST_TMP/wt/a.php"
    run bash "$RDF" profile apply "$TEST_TMP/wt/api"
    [[ "$output" == *"applied: core, go" ]]
    run bash "$RDF" profile apply "$TEST_TMP/wt"
    [[ "$output" != *php* ]]
}

@test "every governed agent reads mode.md, in the canonical text and in the plugin" {
    local a
    for a in planner dispatcher engineer qa reviewer uat; do
        grep -q 'governance/mode\.md' "$RDF_SRC/canonical/agents/$a.md" || { echo "canonical $a"; false; }
        grep -q 'governance/mode\.md' "$RDF_SRC/adapters/claude-plugin/output/agents/$a.md" || { echo "plugin $a"; false; }
    done
    for a in r-spec r-plan r-build; do
        grep -q 'governance/mode\.md' "$RDF_SRC/canonical/commands/$a.md" || { echo "canonical $a"; false; }
    done
}

@test "r-init applies profiles and r-mode sets the mode through rdf, in the plugin too" {
    local d
    for d in "$RDF_SRC/canonical/commands/r-init.md" "$RDF_SRC/adapters/claude-plugin/output/skills/r-init/SKILL.md"; do
        grep -q '^rdf profile apply ' "$d"
    done
    for d in "$RDF_SRC/canonical/commands/r-mode.md" "$RDF_SRC/adapters/claude-plugin/output/skills/r-mode/SKILL.md"; do
        grep -q '^rdf mode ' "$d"
    done
}

@test "a mode's checks hold at any scope, tier or execution mode, at full depth" {
    local d="$RDF_SRC/canonical/agents/dispatcher.md" t="$RDF_SRC/canonical/reference/tiers.md" formula
    formula='max(mode_floor, security_floor, min(scope_gate, tier_cap))'
    grep -qF "$formula" "$d"
    [ "$(grep -cF "$formula" "$t")" -eq 2 ]
    ! grep -F 'max(security_floor, min(scope_gate' "$d" "$t" || false
    tr -s '\n ' ' ' < "$d" | grep -q 'whatever the scope, the tier or the execution mode'
    grep -q 'Gate 3 in that floor means sentinel-full' "$d"
    grep -q 'dispatches the floor' "$d"
    grep -q 'No mode is set' "$RDF_SRC/canonical/agents/reviewer.md"
}

@test "the mode survives a refresh, reaches the dispatcher, and is named to the user up front" {
    local c
    tr '\n' ' ' < "$RDF_SRC/canonical/commands/r-refresh.md" | grep -q 'Keep the `- Mode:`   line as it is, and leave `mode.md` alone'
    grep -q '^MODE_RULES: ' "$RDF_SRC/canonical/commands/r-build.md"
    for c in r-spec r-plan r-build; do
        grep -q 'set until you run `/r-mode dev`' "$RDF_SRC/canonical/commands/$c.md" || { echo "$c"; false; }
    done
}
