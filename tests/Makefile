# tests/Makefile — RDF adapter test suite
# (C) 2026 R-fx Networks <proj@rfxn.com>
# GNU GPL v2
#
# BATS runner: uses system bats (not batsman submodule).
# Rationale: RDF is governance/scripts, not a shipped Linux daemon.
# No multi-distro container matrix is needed. The CI workflow
# (Phase 9, .github/workflows/ci.yml) installs bats via apt on ubuntu-latest.
#
# Install bats locally:
#   apt install bats          (Debian/Ubuntu)
#   brew install bats-core    (macOS)

BATS ?= $(shell command -v bats 2>/dev/null)
TESTS_DIR := $(dir $(abspath $(lastword $(MAKEFILE_LIST))))

.PHONY: test lint help

test: _bats_check
	$(BATS) $(TESTS_DIR)adapter.bats $(TESTS_DIR)plugin-adapter.bats \
	        $(TESTS_DIR)plan-canonicalization.bats \
	        $(TESTS_DIR)rdf-bus.bats $(TESTS_DIR)pre-commit-anti-patterns.bats \
	        $(TESTS_DIR)portability.bats $(TESTS_DIR)governance-contracts.bats \
	        $(TESTS_DIR)state-injection.bats $(TESTS_DIR)cmd-migrate-init.bats \
	        $(TESTS_DIR)hooks-handoff.bats $(TESTS_DIR)doctor.bats \
	        $(TESTS_DIR)rules-deploy.bats $(TESTS_DIR)memory-context.bats \
	        $(TESTS_DIR)overhead.bats $(TESTS_DIR)rdf-lite.bats \
	        $(TESTS_DIR)scale-ceremony.bats $(TESTS_DIR)agent-skills.bats \
	        $(TESTS_DIR)deploy.bats $(TESTS_DIR)derfxn.bats \
	        $(TESTS_DIR)strip.bats $(TESTS_DIR)sync.bats \
	        $(TESTS_DIR)bootstrap.bats $(TESTS_DIR)adapter-common.bats \
	        $(TESTS_DIR)doc-truth.bats $(TESTS_DIR)tokens.bats \
	        $(TESTS_DIR)worktree-hook.bats $(TESTS_DIR)account.bats \
	        $(TESTS_DIR)shell.bats $(TESTS_DIR)run.bats $(TESTS_DIR)env.bats \
	        $(TESTS_DIR)peers.bats $(TESTS_DIR)tmux.bats $(TESTS_DIR)mode.bats

lint: _bats_check
	shellcheck $(TESTS_DIR)adapter.bats $(TESTS_DIR)plugin-adapter.bats \
	           $(TESTS_DIR)plan-canonicalization.bats \
	           $(TESTS_DIR)rdf-bus.bats $(TESTS_DIR)pre-commit-anti-patterns.bats \
	           $(TESTS_DIR)portability.bats $(TESTS_DIR)governance-contracts.bats \
	           $(TESTS_DIR)state-injection.bats $(TESTS_DIR)cmd-migrate-init.bats \
	           $(TESTS_DIR)hooks-handoff.bats $(TESTS_DIR)doctor.bats \
	           $(TESTS_DIR)rules-deploy.bats $(TESTS_DIR)memory-context.bats \
	           $(TESTS_DIR)overhead.bats $(TESTS_DIR)rdf-lite.bats \
	           $(TESTS_DIR)scale-ceremony.bats $(TESTS_DIR)agent-skills.bats \
	           $(TESTS_DIR)deploy.bats $(TESTS_DIR)derfxn.bats \
	           $(TESTS_DIR)strip.bats $(TESTS_DIR)sync.bats \
	           $(TESTS_DIR)bootstrap.bats $(TESTS_DIR)adapter-common.bats \
	           $(TESTS_DIR)doc-truth.bats $(TESTS_DIR)tokens.bats \
	           $(TESTS_DIR)worktree-hook.bats $(TESTS_DIR)account.bats \
	           $(TESTS_DIR)shell.bats $(TESTS_DIR)run.bats $(TESTS_DIR)env.bats \
	           $(TESTS_DIR)peers.bats $(TESTS_DIR)tmux.bats $(TESTS_DIR)mode.bats

help:
	@echo "Usage: make -C tests [target]"
	@echo ""
	@echo "Targets:"
	@echo "  test   Run BATS adapter tests (default)"
	@echo "  lint   Run shellcheck on test files"
	@echo "  help   Show this help"
	@echo ""
	@echo "Requirements:"
	@echo "  bats   apt install bats / brew install bats-core"
	@echo "  jq     apt install jq"
	@echo "  tmux   3.2+, for tmux.bats (skipped without it)"

_bats_check:
	@if [ -z "$(BATS)" ]; then \
		echo "error: bats not found in PATH"; \
		echo "  Install: apt install bats  (Debian/Ubuntu)"; \
		echo "           brew install bats-core  (macOS)"; \
		exit 1; \
	fi
