#!/bin/bash
#
# Setup script for git hooks
# Run this script after cloning the repository to enable hooks

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

echo "🔧 Setting up git hooks for Vigil..."
echo ""

if [ ! -d "$REPO_ROOT/.git" ]; then
    echo "❌ Error: Not a git repository"
    exit 1
fi

cd "$REPO_ROOT"
git config core.hooksPath .githooks
chmod +x .githooks/pre-commit

# The hook shells out to cargo-audit / cargo-outdated and needs the
# wasm32 target for the worker build check; install if missing.
if ! command -v cargo-audit > /dev/null 2>&1; then
    echo "▶ Installing cargo-audit..."
    cargo install cargo-audit --locked
fi
if ! command -v cargo-outdated > /dev/null 2>&1; then
    echo "▶ Installing cargo-outdated..."
    cargo install cargo-outdated --locked
fi
if ! rustup target list --installed 2>/dev/null | grep -q wasm32-unknown-unknown; then
    echo "▶ Installing wasm32-unknown-unknown rustup target..."
    rustup target add wasm32-unknown-unknown
fi

echo "✅ Git hooks configured successfully!"
echo ""
echo "The following hook is now active:"
echo ""
echo "  📋 pre-commit"
echo "     Runs before each commit (all checks run on the host with cargo)"
echo "     • Lint: cargo fmt --check + clippy -D warnings"
echo "     • cargo audit (known-CVE gate, blocking)"
echo "     • Outdated report (report-only, non-blocking)"
echo "     • Unit tests (cargo test --workspace) + wasm32 worker build check"
echo ""
echo "Requires: Rust toolchain (rustup), cargo-audit, cargo-outdated."
echo "Bypass in an emergency with: git commit --no-verify"
