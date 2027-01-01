# Changelog

All notable changes to public `vx` releases are documented here.

## [1.6.2] — 2027-01-02

### Security
- **Direct single-file hardlink blocking & handle-safe reads (Issue [#1](https://github.com/Dhanesh-code/vx/issues/1) follow-up):** Ordinary-named hardlinks to sensitive files (e.g. `creds.txt`, `sub/creds.txt`, `server.key`, or symlinks pointing to one) are now blocked on `slice`, single-file `outline`, `stat`, and `grep -r <file>` — with zero extra syscalls on normal files (link count `1`).
  - **Windows (NTFS):** Checks volume-wide hardlinks unprivileged on the open file handle, along with resolved final paths (closing 8.3 short names, junctions, alternate data streams, and trailing dots/spaces).
  - **Linux & macOS:** Checks the resolved target's parent directory (plus immediate sensitive subdirectories) and a bounded explicit `-r` / `.git` repo root / working-directory scan, opening regular files without following swapped symlinks.
- **Tighter deny-list parity:** Unified deny-list checks across CLI and background service paths (adding `.npmrc`, `.pypirc`, `.netrc`, `.git-credentials`, `*.p12`, `*.pfx`, and non-template `*.env.*`, plus NUL-byte path rejection). Windows NTFS stream/trailing-character stripping stays scoped to Windows so literal Unix filenames like `foo:bar.env` stay blocked.
- **Live-create & cross-file analysis parity:** Hardlink and reparse checks now also cover live single-file create events and cross-file relationship scanning.
- **Clearer `SECURITY.md` wording:** Aligned Guarantee bullet 1 and release notes to state the exact unprivileged Windows vs Linux/macOS boundary plainly.

### Fixed
- **Linux `GLIBC_2.39` stderr warning on Debian 12 / Ubuntu 22.04:** Linux release binaries are now built with a `GLIBC <= 2.34` baseline (automated ABI gate in release builds) — zero `weak version 'GLIBC_2.39' not found` warnings on Debian 12 (glibc 2.36), Ubuntu 22.04 (2.35), or RHEL 9 (2.34), with full performance retained. macOS ARM64 release builds also verify `minos <= 12.0` (`11.0`).

## [1.6.1] — 2027-01-01 *(recommended upgrade — includes all `v1.6.0` improvements)*

### Security
- **Closed live-update deny-list gap (Issue [#1](https://github.com/Dhanesh-code/vx/issues/1) follow-up):** Sensitive files, resolved symlinks, and in-tree hardlinks (including reverse links such as linking an existing file to `.env`) created or modified *after* a repository is already indexed are now blocked and evicted consistently across Windows, Linux, and macOS during live updates, reloads, `grep -r`, `investigate`, `search`, and `slice`.
- **Consistent `*.env` blocking:** Daemon checks now match named `*.env` files (e.g. `prod.env`), keeping `*.example.env`, `*.sample.env`, and `*.template.env` allowed — matching CLI behavior across all three OSes.
- **Expanded cross-platform regression tests:** CI on Linux and macOS (and local NTFS verification on Windows) now covers cold and live post-warm creation of `.env`, `prod.env`, `.ssh/id_rsa`, in-tree/out-of-tree symlinks, hardlinks, and symlink-to-hardlink chains across `grep`, `-uuu`, `investigate`, and `slice`.

### Highlights Included from `v1.6.0`
- **`vx investigate`:** **`3.47–6.01 ms` MCP** (`6.09–8.89 ms` CLI, **`95x–123x`** vs `rg`) on `rust-lang/rust` (`65k+` files) and **`14.71–15.86 ms` MCP** on `llvm/llvm-project` (`150k+` files).
- **`vx ctx --symbols` & `vx batch --dedupe`:** `ctx --symbols` down to **`6.89–9.83 ms` MCP** (**6x–10x** faster than `v1.5.0`); 4-command `batch --dedupe` down to **`9.70–11.49 ms` MCP** (**6x–7x** faster than `v1.5.0`).
- **`vx diff --stat`:** Clean-tree checks stay **`0.08–0.20 ms` MCP** (`0.74–5.01 ms` CLI) with faster handling for small sets of modified tracked files.
- **Cold scans & file search:** Linux cold first run on `torvalds/linux` (`drop_caches=3`) runs in **`12.75–13.09 s` vs `rg 16.16–16.21 s` (`1.24x–1.27x` faster cold)**; macOS ARM64 cold first run dropped from `5.96–8.12 s` to **`1.08 s`** (`vs rg 0.92 s`); wildcard search beats `fd` on CLI (**`1.0x–1.6x`**) and MCP (**`7.5x–36.7x`**).
- **Boolean grep flag fix & parity:** Fixed `-b`/`--budget`, `-m`, `-t`/`-T`, `-g`/`--ext`, and `-A`/`-B`/`-C` parsing in `grep --and/--not`; added cross-platform low-priority background indexing parity and concurrency stability fixes.
- **VirusTotal (`v1.6.1`):** Windows `1 / 59` (unsigned binary; 58 clean), Linux `0 / 60`, macOS `0 / 63`.

## [1.6.0] — 2027-01-01 *(superseded by `v1.6.1`)*

### Security
- **Consistent deny-list enforcement across directory scans (fixes [#1](https://github.com/Dhanesh-code/vx/issues/1)):** Resolved symlink targets (in-tree, out-of-tree, chained, and Windows junctions) and in-tree hardlinks (e.g. `ln .env creds.txt`, `ln .ssh/id_rsa server.key`, or symlinks pointing to one) are now blocked consistently across `grep -r`, `investigate`, `search`, and `slice` on Windows, Linux, and macOS, regardless of walk order or filesystem directory-entry reporting.
- **Plain security boundary:** Updated `SECURITY.md`, `README.md`, and `BENCHMARKS.md` to state clearly what is guaranteed (sensitive names, resolved symlinks, and in-tree hardlinks during directory scans) and physical unprivileged limits (arbitrary inodes linked from *outside* the scanned directory tree cannot be reverse-mapped without elevated OS privileges, and standalone `vx slice` does not scan sibling paths).

### Improved
- **Faster `vx investigate`:** Drops from `~420–450 ms` in `v1.5.0` to **`3.47–6.01 ms` MCP** (`6.09–8.89 ms` CLI) on `rust-lang/rust` (`65k+` files) and **`14.71–15.86 ms` MCP** on `llvm/llvm-project` (`150k+` files) — **`95x–103x`** faster than `rg`.
- **Faster `vx diff --stat`:** Clean-tree checks stay sub-millisecond (**`0.08–0.20 ms` MCP**, **`0.74–5.01 ms` CLI**) while active working trees with a small number of modified files avoid re-checking untouched files, keeping exact `git diff` output.
- **Faster `vx ctx --symbols`, `outline`, and `batch`:** Cached directory outlines and symbol extraction cut `ctx --symbols` from `59–73 ms` down to **`6.89–9.83 ms` MCP** (`9.00–13.10 ms` CLI) and 4-command `batch --dedupe` from `66–76 ms` down to **`9.70–11.49 ms` MCP** (`11.40–15.15 ms` CLI).
- **Faster cold first scans on Linux and macOS:** Linux cold first run on `torvalds/linux` (with OS page cache dropped) completes in **`12.75–13.09 s` vs `rg 16.16–16.21 s` (`1.24x–1.27x` faster cold)**; macOS ARM64 cold first run dropped from `5.96–8.12 s` down to **`1.08 s`** (`vs rg 0.92 s`).
- **Faster file discovery vs `fd`:** Wildcard searches (`*.rs`, `*.toml`, `*.cpp`) beat `fd` across both CLI (**`1.0x–1.6x`**) and persistent MCP (**`7.5x–36.7x`**) while staying **`37x–110x`** faster than `rg --files`.
- **Even cross-platform background behavior & multi-core throughput:** Consistent low-priority background indexing across Windows, Linux, and macOS so background updates stay out of the way of editors and compilers, improved throughput on large multi-pattern searches and concurrent MCP calls, and lower memory churn during initial loads.
- **Honest full-surface benchmarks:** `BENCHMARKS.md` now reports both **CLI ms** and **MCP ms** across Windows, Linux, and macOS, uses real pipe-drained `ugrep` measurements (no implicit `/dev/null` early-exit), omits extrapolated MB/s on `-m 200` runs, and adds `llvm/llvm-project` (`150k+` files).

### Fixed
- `vx grep --and/--not` now properly parses `-b`/`--budget`, `-m`, `-t`/`-T`, `-g`/`--ext`, and `-A`/`-B`/`-C` flags across Windows, Linux, and macOS (previously `-b <N>` could be mistaken for the root path and fail with `code=69`).
- Cross-platform concurrency stability fix under simultaneous read/write updates on ARM64 and low-core Linux hosts.

## [1.5.0] — 2026-12-30

### Added
- **Smarter `vx investigate`:** Cross-file call, import, test, and git co-change discovery with rare/exact identifier boosting, data-JSON filtering (unless the task mentions `json`), low-signal partial-match pruning with transparent `# gaps:` reporting, and spare-budget parallel auto-expansion of top evidence blocks so one call often answers the question without a follow-up `expand`.
- **Lossless grouped output & overflow index:** `vx grep --group` (auto-enabled inside `batch`) emits clean `## <path>` headings for multi-hit files, adaptive per-file caps (`50`/`20`/`12`/`8`), and range-folded `# more_lines=` overflow indexes instead of blindly dropping line numbers.
- **Shared water-filling `batch` budgets:** `vx batch --dedupe [-b TOK|--all]` balances token budgets fairly across parallel sub-commands (default `3,200` tok) and deduplicates `grep`/`refs` hits against `slice` ranges bidirectionally.
- **Expanded cross-platform benchmarks:** `BENCHMARKS.md` now includes standard `torvalds/linux` and `rust-lang/rust` comparisons covering the full `vx` command surface (`search`, `grep`, `investigate`, `expand`, `impact`, `refs`, `outline`, `slice`, `batch`, `ctx`, `map`, `bloat`, `dupes`, `diff`, `trim`, `diagnose`, `gc`, and persistent MCP).

### Improved
- Per-subcommand flag parsing and fault isolation in `vx batch`: `grep --and/--not`, `ctx --symbols`, `diff -r`, and `impact` all work inside parallel batches, and a single bad flag never aborts sibling commands.
- Consistent `-r` / `--root` support and unknown-flag rejection across `ctx`, `map`, `bloat`, `dupes`, and `outline`; `ctx` now supports `--all`; `diff` accepts a positional repo directory and honors `-b TOK` on `--stat`.
- Clearer `bad_regex` hints distinguishing unbalanced `(`/`[` from lookarounds (still strictly failing with exit `65`), `stat` usage hint when called with no args, and updated `SKILL.md` / MCP schema wording (`search` filename-only, `slice [-b TOK]`, `diff [-r dir]`).
- Faster incremental cross-file analysis and code-first `ctx --symbols` / `outline` ordering (skipping lockfiles, licenses, changelogs, manpages, and completion scripts).

### Fixed
- `vx grep --and` now preserves full relative paths (e.g. `src/exec/mod.rs:26|`) instead of bare filenames (`mod.rs:26|`).
- `vx investigate` checks `code=77` strictly on `@v1 err=` headers so source files mentioning literal `code=77` never false-positive as policy denials.
- `vx expand` preserves exact hit line markers and accepts optional `-r <dir>`; `vx batch` preserves quoted arguments inside `;;` sub-commands.

## [1.4.0] — 2026-12-28

### Added
- `vx investigate` & `vx expand`: single-call task-aware retrieval returning a diversity-packed, token-budgeted evidence bundle with stable `e1..eN` IDs, provenance labels, explicit coverage gaps, and change-checked lazy expansion (`debug`, `implement`, `review`, `explain`, `refactor`, `test` modes).
- `vx gc [--status|--dry-run]`: automatic background and on-demand local cache cleanup that sweeps orphan temp files, obsolete/corrupt entries, missing-root caches, TTL-expired entries, and enforces strict disk caps (`cache_ttl_days`, `max_cache_mb`, `max_cache_repos`, `max_vol_cache_mb`, `vol_ttl_days` in `agent-policy.ini`).
- `vx slice <file>::<symbol>` (auto-block), `slice <file>:<start>-<end>`, `slice <file>:<start>..<end>`, and `slice <file>:<line>:<col>` with Windows drive-letter safety.
- Unquoted `;;` separator for `vx batch --dedupe cmd1 ;; cmd2` (quoted form remains supported).

### Improved
- Concurrent MCP tool execution and parallel `vx batch` fan-out with deterministic output order and dedupe across Windows, Linux, and macOS.
- Full cross-client MCP compatibility: fixed OpenCode/Claude Code output handling, added protocol version negotiation, quiet notification handling, graceful empty `resources/list` and `prompts/list`, and JSON-RPC array batch support.
- Single-file `vx grep` now defaults to `max_per_file=50` (repo-wide stays `8`).

## [1.3.0] — 2026-12-27

### Added
- `vx diagnose`: read-only stdin failure investigator that extracts structured stack frames across Rust, Python, Node/Vitest/Jest, and Go, blocks sensitive paths, and returns the exact enclosing code blocks inside your token budget.
- `vx slice <file>:<line> --block`: pull the enclosing function, struct, class, or block containing a line in one call (with Windows drive-letter safety and automatic context fallback).
- `vx search -e/--ext` extension filter, `--` end-of-options separator, and multi-term AND, `!`/`-` exclusion, inline `ext:`, and linear-time `*`/`?` wildcard matching across Windows, Linux, and macOS.
- Verified Linux and macOS file-search vs `fd` / `rg --files` tables in `BENCHMARKS.md`.

### Improved
- Faster native directory scanning and live incremental directory-cache updates on Linux and macOS (eliminating full-tree rebuilds after single-file edits), with balanced multi-core scheduling across skewed repositories.
- Exact per-file cap reporting on `grep`: sets `tr=1` and prints an explicit note when `max_per_file` hides additional matches (no false positives when counts match the cap exactly).
- Exact copy-pasteable `# next: slice <file> <start>-<end>` continuation hints on truncated `slice` output.
- Helpful 1-line hint when a non-literal `grep` regex contains `\|` and returns zero hits.

### Fixed
- Upfront `exit 77` blocking for protected directories (e.g. `.ssh`) across `search`, `map`, `bloat`, `dupes`, `ctx`, `outline`, and directory `grep` on Windows, Linux, and macOS.
- Symlink-resolved sensitive-file filtering in directory indexes across Linux and macOS.
- `vx search --changed` now applies accurately across all output formats (`toon`, `tsv`, `paths`, `json`, `jsonl`) and reports post-filter hit counts.
- Unknown flags on `vx search` now return `exit 64` with usage guidance instead of silently returning zero hits.

## [1.2.0] — 2026-12-27

### Added
- `vx diff`: read-only, token-budgeted git diff that skips lockfiles/generated noise and blocks sensitive files.
- `vx trim`: stdin compressor for test and build logs that drops passing noise while keeping errors and tracebacks intact.
- Boolean `vx grep --and <p2> --not <p3>` with exact candidate and drop counts.
- Zero-hit diagnostic hints on `grep` when filters or case sensitivity explain empty results.
- Exact `next_line` continuation hints on `outline` and `# next:` hints on compound `ctx --symbols` responses.

### Fixed
- Fair symbol budgeting in `ctx --symbols` so no single file starves the rest of a directory.
- Exact function-boundary scoping inside `impact` definitions.
- Safer `batch --dedupe` normalization for spaces and path separators.
- Upfront `exit 77` blocking when targeting protected directories directly (e.g. `.ssh`) without a trailing slash.
- UTF-8 BOM handling in `outline`, PowerShell block-comment handling in `--no-comments`, Python decorator handling in `--block`, and CRLF-friendly `-U` multiline matching.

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
