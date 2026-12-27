# Changelog

All notable changes to public `vx` releases are documented here.

## [1.1.1] — 2026-12-27

### Changed
- Renamed local cache directory and cache file extension to neutral names (no implementation-detail naming on disk).
- Replaced `v1.1.0` public release cleanly with `v1.1.1`.

## [1.1.0] — 2026-12-26 *(removed &amp; replaced by `v1.1.1`)*

### Added
- **Initial public binary release** for Windows (`x86_64`), Linux (`x86_64`), and macOS (`arm64`) with `SHA256SUMS.txt` checksums and user-level installers (`install.ps1`, `install.sh`).
- **One-call agent primitives:** `vx impact`, `vx ctx --symbols`, `vx refs`, `vx slice`, `vx outline`, `vx batch --dedupe`, and ranked `vx grep --summary --rank`.
- **MCP server (`vx mcp`):** persistent stdio server with rich tool instructions, `structuredContent` metadata envelope, session repeat-read dedupe (`=seen` stubs, `--fresh` to bypass), and `# next:` truncation hints.
- **Unclipped retrieval:** `--all` flag for full output when needed alongside the token-budgeted default.
- **Security hardening:** hard credential deny-list (including symlink resolution), path-traversal guard, zero outbound network, and strict read-only MCP annotations.
- **Offline licensing & beta guard:** local-only beta/license check via `vx license`.
- **Package & directory metadata:** Scoop (`scoop/vx.json`), Homebrew (`homebrew/vx.rb`), Official MCP Registry (`server.json` — `io.github.Dhanesh-code/vx`), and `smithery.yaml`.
- **Verification docs:** `BENCHMARKS.md` (Windows local, Linux CI, macOS ARM64 CI) and `SECURITY.md` (VirusTotal links, SHA-256 verification, offline & deny-list self-tests).

---

<sub>© 2026 Dhanesh Singh. All Rights Reserved.</sub>
