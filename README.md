<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/Dhanesh-code/vx/main/assets/hero-dark.svg">
    <source media="(prefers-color-scheme: light)" srcset="https://raw.githubusercontent.com/Dhanesh-code/vx/main/assets/hero-light.svg">
    <img alt="vx — local code search CLI and MCP server for AI coding agents" src="https://raw.githubusercontent.com/Dhanesh-code/vx/main/assets/hero-dark.svg" width="100%">
  </picture>
</p>

<p align="center">
  <a href="https://github.com/Dhanesh-code/vx/releases/latest"><picture><source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/Dhanesh-code/vx/main/assets/btn-dl-dark.svg"><source media="(prefers-color-scheme: light)" srcset="https://raw.githubusercontent.com/Dhanesh-code/vx/main/assets/btn-dl-light.svg"><img alt="Download v1.6.2" src="https://raw.githubusercontent.com/Dhanesh-code/vx/main/assets/btn-dl-dark.svg" height="30"></picture></a>&nbsp;&nbsp;<a href="#one-click-ai-agent-setup"><picture><source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/Dhanesh-code/vx/main/assets/btn-setup-dark.svg"><source media="(prefers-color-scheme: light)" srcset="https://raw.githubusercontent.com/Dhanesh-code/vx/main/assets/btn-setup-light.svg"><img alt="Agent Setup" src="https://raw.githubusercontent.com/Dhanesh-code/vx/main/assets/btn-setup-dark.svg" height="30"></picture></a>&nbsp;&nbsp;<a href="#everything-vx-brings"><picture><source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/Dhanesh-code/vx/main/assets/btn-feat-dark.svg"><source media="(prefers-color-scheme: light)" srcset="https://raw.githubusercontent.com/Dhanesh-code/vx/main/assets/btn-feat-light.svg"><img alt="Features" src="https://raw.githubusercontent.com/Dhanesh-code/vx/main/assets/btn-feat-dark.svg" height="30"></picture></a>&nbsp;&nbsp;<a href="https://github.com/Dhanesh-code/vx/blob/main/BENCHMARKS.md"><picture><source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/Dhanesh-code/vx/main/assets/btn-bench-dark.svg"><source media="(prefers-color-scheme: light)" srcset="https://raw.githubusercontent.com/Dhanesh-code/vx/main/assets/btn-bench-light.svg"><img alt="Benchmarks" src="https://raw.githubusercontent.com/Dhanesh-code/vx/main/assets/btn-bench-dark.svg" height="30"></picture></a>&nbsp;&nbsp;<a href="#security--privacy"><picture><source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/Dhanesh-code/vx/main/assets/btn-sec-dark.svg"><source media="(prefers-color-scheme: light)" srcset="https://raw.githubusercontent.com/Dhanesh-code/vx/main/assets/btn-sec-light.svg"><img alt="Security" src="https://raw.githubusercontent.com/Dhanesh-code/vx/main/assets/btn-sec-dark.svg" height="30"></picture></a>&nbsp;&nbsp;<a href="https://mcpservers.org/servers/dhanesh-code/vx"><picture><source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/Dhanesh-code/vx/main/assets/btn-mcps-dark.svg"><source media="(prefers-color-scheme: light)" srcset="https://raw.githubusercontent.com/Dhanesh-code/vx/main/assets/btn-mcps-light.svg"><img alt="Listed on mcpservers.org" src="https://raw.githubusercontent.com/Dhanesh-code/vx/main/assets/btn-mcps-dark.svg" height="30"></picture></a>&nbsp;&nbsp;<a href="https://mcprush.com/to/vx-mcp?ref=badge"><picture><source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/Dhanesh-code/vx/main/assets/btn-mcprush-dark.svg"><source media="(prefers-color-scheme: light)" srcset="https://raw.githubusercontent.com/Dhanesh-code/vx/main/assets/btn-mcprush-light.svg"><img alt="mcprush Grade A" src="https://raw.githubusercontent.com/Dhanesh-code/vx/main/assets/btn-mcprush-dark.svg" height="30"></picture></a>
</p>

<br>

## Why Use `vx`?

Coding agents rarely struggle to *find* text — they waste turns and context windows running raw `rg`, `find`, and `cat` loops over the same repository just to locate one function, check its callers, and read a noisy test log.

`vx` replaces that loop with **one read-only local MCP tool** (and fast CLI) built around a persistent per-repo index and explicit token budgets:

| | Without `vx` (raw shell / `rg` / `cat`) | With `vx` |
| :--- | :--- | :--- |
| **Explore a bug or feature** | 5–8 tool calls (`find`, `rg`, full `cat`) | **1 call:** `vx investigate` returns ranked hits, callers & auto-expanded top blocks |
| **Read one function** | Whole file dumped into context | `vx slice file::symbol` pulls only the enclosing block (**`91–94%`** fewer tokens) |
| **Noisy build / test log** | `35,990` tokens of passing tests | `vx trim` cuts a 5k-line log to **`92` tokens** keeping **`3/3`** errors |
| **Repeat lookups** | Re-walks disk every turn (`380–940 ms`) | Warm MCP stdio: **`0.16–0.59 ms`** · `=seen` stubs skip unchanged re-reads |
| **Tool surface** | 20–30 overlapping MCP tools | **1 tool** (`vx`) — less model confusion, fewer wasted tokens |
| **Safety** | Unrestricted shell / file reads | Read-only, offline, zero telemetry, `.env`/`.ssh/` hard-blocked (`exit 77`) |

<br>

## One-Click AI Agent Setup

Copy and paste into **Claude Code, Cursor, Codex, Antigravity, Windsurf, Cline, or OpenCode**:

```text
Install & configure `vx` (read-only local code search CLI + MCP server):

1. Install for my OS & arch (auto-verifies SHA-256):
   Windows (no admin):
     irm https://raw.githubusercontent.com/Dhanesh-code/vx/main/install.ps1 | iex
   macOS (arm64) / Linux (x86_64):
     curl -fsSL https://raw.githubusercontent.com/Dhanesh-code/vx/main/install.sh | sh

2. Verify `vx --version` and `vx ping` succeed.
   Fallback full paths if PATH isn't refreshed yet:
     Windows: %LOCALAPPDATA%\Programs\VortexVX\vx.exe
     macOS / Linux: ~/.local/bin/vx

3. Add `vx` to my MCP config (keep existing servers intact):
     { "mcpServers": { "vortex": { "command": "vx", "args": ["mcp"] } } }

4. Smoke-test with `ctx . --symbols` or `ping`, then remind me to reload.

5. Prefer this workflow when searching code:
     investigate "<task>" -r .   (1-call fused evidence + auto-expanded top blocks)
     -> expand <eN> [-r .]       (if another block is needed)
     Or targeted:
     ctx . --symbols
       -> impact <sym> -r .      (or grep <pat> -r . --summary --rank --group)
       -> slice <file>::<symbol> (or slice <file>:<start>-<end> [-b TOK])
       -> diff --stat -r .
       -> batch --dedupe cmd1 ;; cmd2

6. Ask if I want the short `vx` preference rule added to my CLAUDE.md,
   AGENTS.md, or .cursor/rules/vx.mdc (don't edit global rules unasked).
```

<details>
<summary><strong>Keep Agents Using <code>vx</code> (<code>CLAUDE.md</code> / <code>.cursor/rules/vx.mdc</code> / <code>AGENTS.md</code>)</strong></summary>

Even after MCP is registered, agents sometimes fall back to built-in `grep`/`rg`/`cat` out of habit. Drop this snippet into `~/.claude/CLAUDE.md` (or `./CLAUDE.md`), `.cursor/rules/vx.mdc`, or `AGENTS.md`:

```markdown
## Code Search (vx)
Prefer the `vx` MCP tool (or `vx` CLI) over built-in `grep`/`rg`/`find`/`Select-String`/full-file reads:
- Explore: `investigate "<task>" -r . [--mode debug|implement|review|explain|refactor|test] [-b TOK]` | `expand <eN> [-r .]`
- Orient: `ctx . --symbols`
- Trace: `impact <sym> -r .` | `grep <pat> -r . --summary --rank` (add `--and`/`--not`, `--group`)
- Read & diff: `slice <file>::<symbol>` | `slice <file>:<start>-<end> [-b TOK]` | `outline <file>` | `diff --stat -r .`
- Batch: `batch --dedupe cmd1 ;; cmd2` (parallel, shared water-fill budget, isolates slot errors)
- Logs (shell pipe only): `<test cmd> 2>&1 | vx trim` | `vx diagnose -r .`
```
</details>

<br>

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/Dhanesh-code/vx/main/assets/workflow-dark.svg">
    <source media="(prefers-color-scheme: light)" srcset="https://raw.githubusercontent.com/Dhanesh-code/vx/main/assets/workflow-light.svg">
    <img alt="Recommended agent workflow" src="https://raw.githubusercontent.com/Dhanesh-code/vx/main/assets/workflow-dark.svg" width="100%">
  </picture>
</p>

<br>

## Everything `vx` Brings

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/Dhanesh-code/vx/main/assets/features-dark.svg">
    <source media="(prefers-color-scheme: light)" srcset="https://raw.githubusercontent.com/Dhanesh-code/vx/main/assets/features-light.svg">
    <img alt="vx feature overview" src="https://raw.githubusercontent.com/Dhanesh-code/vx/main/assets/features-dark.svg" width="100%">
  </picture>
</p>

<br>

### Token &amp; Call Efficiency (Measured)
- **Faster repeat lookups:** Sub-millisecond to low-millisecond warm searches across `torvalds/linux` and `rust-lang/rust`.
- **Smaller output (context-matched):** In `LocBench`-style A/B runs vs raw `rg` (`v1.6.1` Linux CI), `vx` saved **`51.0%`** output tokens on symbol localization (`batch --dedupe`), **`92.2%`** on ranked summaries (`--summary --rank`), **`100.0%`** (`615` vs `2,141,447` raw tokens) on cold orientation + search, and **`99.7%`** on a 5,000-line test log (`vx trim`: `92` vs `35,990` tokens, keeping `3/3` errors).
- **Session repeat-read dedupe:** Re-reading an unchanged `slice`/`outline` inside one MCP session returns a tiny `=seen` stub (`0.01 ms`) instead of re-sending the file; pass `--fresh` to bypass.
- **Silent-skip transparency:** Every search header reports exact `bin_skip`, `sz_skip`, and `ign_skip` counts so nothing disappears silently.
- **Zero-guess recovery:** Truncated results include `# next:` hints pointing directly to narrower flags (`--summary --rank`, `-t`, `-g`, `--changed`) or `--all` / `-b N`.

### See It in Action (Sample Output)

```text
$ vx grep handle_request -r . --summary --rank
@v1 ok=1 mode=summary files=3 hits=9 tok_est=64 bin_skip=0 sz_skip=0 ign_skip=4
src/router.rs       hits=5  def=1  # top match
src/server.rs       hits=3  call=3
tests/router_test.rs hits=1 test=1

$ vx slice src/router.rs 12-16
@v1 ok=1 file=src/router.rs lines=12-16/180 tr=0 tok_est=48 ms=5.8
12| pub fn handle_request(req: &Request) -> Response {
13|     let route = match_route(req.path());
14|     dispatch(route, req)
15| }
```

*(Illustrative output on a sample project — every line carries exact counts, token estimates, and skip totals so agents never burn context guessing.)*

<br>

## Verified Benchmarks

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/Dhanesh-code/vx/main/assets/bench-dark.svg">
    <source media="(prefers-color-scheme: light)" srcset="https://raw.githubusercontent.com/Dhanesh-code/vx/main/assets/bench-light.svg">
    <img alt="vx MCP vs baseline benchmark comparison" src="https://raw.githubusercontent.com/Dhanesh-code/vx/main/assets/bench-dark.svg" width="100%">
  </picture>
</p>

> Full **Windows**, **Linux**, and **macOS ARM64** scorecard, token-reduction &amp; cold-start charts, `150k+`-file `llvm-project`, `1 GB` unindexed scans, `ugrep`/`fd`/`git`, collapsible raw parity tables, and **honest caveats**: see **[BENCHMARKS.md](./BENCHMARKS.md)**.

<br>

## Install

| Platform | Command | Archive Size |
| :--- | :--- | ---: |
| **Windows** (x86_64, no admin) | `irm https://raw.githubusercontent.com/Dhanesh-code/vx/main/install.ps1 \| iex` | `1.36 MB` |
| **Linux** (x86_64) | `curl -fsSL https://raw.githubusercontent.com/Dhanesh-code/vx/main/install.sh \| sh` | `1.18 MB` |
| **macOS** (arm64) | `curl -fsSL https://raw.githubusercontent.com/Dhanesh-code/vx/main/install.sh \| sh` | `1.02 MB` |

Package manifests: [`scoop/vx.json`](./scoop/vx.json) · [`homebrew/vx.rb`](./homebrew/vx.rb) · [All Releases &amp; `SHA256SUMS.txt`](https://github.com/Dhanesh-code/vx/releases/latest)

**Compatibility:** Ships prebuilt binaries for **Windows x86_64**, **Linux x86_64**, and **macOS arm64** (no admin/root required). *Not yet built for Linux arm64 or macOS Intel.*

### Beta Duration &amp; Pricing

- **Now – 2027-04-01 (Public Beta):** **Free** for personal and evaluation use. No account, no credit card, no telemetry, and no online license server — checks run offline via `vx license status`.
- **After Beta Ends (starting 2027-04-01 — one-time license, no subscription):**

| License | Price (After Beta) | Notes |
| :--- | :--- | :--- |
| **Personal** | **`$19` one-time** *(launch)* / `$29` standard | Solo dev, your own machines |
| **Commercial** | **`$49` one-time** / seat | Work &amp; company use |

- **Perpetual &amp; offline:** Every license includes 12 months of updates, and you keep the version you bought forever. Activate offline with `vx license set <KEY>`.
- **After 2027-04-01 without a key:** Utility/info commands stay available (`--help`, `--version`, `about`, `license`, `ping`, `stop`, `install-path`, `policy`, `stat`); search and agent commands require a license key.

<details>
<summary><strong>Manual MCP Config, SHA-256 Verification &amp; Clean Uninstall</strong></summary>

```json
{
  "mcpServers": {
    "vortex": {
      "command": "vx",
      "args": ["mcp"]
    }
  }
}
```

Windows (SHA-256):
```powershell
Get-FileHash .\vx-windows-x86_64.zip -Algorithm SHA256
```

macOS / Linux (SHA-256):
```sh
shasum -a 256 -c SHA256SUMS.txt
```

**Uninstall (Windows):**
```powershell
vx stop; vx install-path --remove
Remove-Item -Recurse -Force "$env:LOCALAPPDATA\Programs\VortexVX"
```

**Uninstall (macOS / Linux):**
```sh
vx stop; vx install-path --remove
rm -f ~/.local/bin/vx ~/.local/bin/vortex-agentd
```
</details>

<details>
<summary><strong>Troubleshooting &amp; FAQ</strong></summary>

- **Windows SmartScreen or macOS Gatekeeper warning?** Current `v1.6.2` binaries are unsigned. Verify SHA-256 and check the VirusTotal links in [`SECURITY.md`](./SECURITY.md); on macOS you can clear the quarantine flag with `xattr -d com.apple.quarantine ~/.local/bin/vx ~/.local/bin/vortex-agentd`.
- **`vx: command not found` right after installing?** Restart your terminal/MCP client, or run `install-path` using the full path (`%LOCALAPPDATA%\Programs\VortexVX\vx.exe` on Windows, `~/.local/bin/vx` on macOS/Linux).
- **Results look stale or want a clean restart?** Run `vx refresh .` to update the active directory, `vx ping` to check health, or `vx stop` to stop the background process cleanly.
- **MCP config already has other servers?** Merge just the `"vortex"` entry under `"mcpServers"` — don't overwrite existing entries.
</details>

<br>

## Capabilities, Default Caps &amp; Limitations

`vx` applies sensible defaults so an agent never accidentally floods its context window with 50,000 lines. Nothing is dropped silently — truncated results carry `tr=1`, `# more_lines=`, `# gaps:`, or `# next:` hints telling you how to widen or narrow the query.

| Area | Default Cap / Behavior | Override / Workaround |
| :--- | :--- | :--- |
| **Verified scale (monorepo)** | **`150k+` files** (`llvm/llvm-project`, Linux + macOS: `grep` `1.9–3.4 ms`, `investigate` `14.7–15.9 ms` MCP) | `250,000` files/root overlay cap · not yet benchmarked above `250k` |
| **Single-file size (`grep`)** | **`4 MB`** (`--profile code`) · **`32 MB`** (`--profile all`) | `--max-filesize 2G` · verified **`~1 GB`** full scan (`9.5–13.7 GB/s` across 3 OSes) |
| **Matches per file (`grep`)** | Adaptive: **`50`** (1 file), **`20`** (2–3), **`12`** (4–10), **`8`** (>10 files) | Overflow lines fold into `# more_lines=`; pass `-m <N>` or `--all` |
| **Context lines (`-A`/`-B`/`-C`)** | Up to **`50`** lines around a match | Use `vx slice <file>:<start>-<end>` for larger ranges |
| **`slice` output budget** | **`~1,200` tokens** per call | Pass `-b <TOK>` or follow the `# next: slice ...` hint |
| **`batch` fan-out &amp; budget** | Up to **`24`** parallel commands · **`3,200`-token** shared budget | Pass `-b <TOK>` or `--all` (one bad flag never aborts siblings) |
| **`investigate` cross-file graph** | Covers up to **`4,000`** code files; co-change skips commits touching **`> 30`** files | Exact text/symbol matches remain unbounded; narrow with `-r <subdir>` on giant monorepos |
| **Regex engine** | Linear-time (no catastrophic backtracking / ReDoS) | No lookarounds (`(?=...)`, `(?!...)`) or backrefs; use `--and`/`--not` or `-F` |
| **`search` scope** | **Filename-only** (not file contents) | Use `vx grep` for content search |
| **Sensitive files** | `.env`, `.env.*`, `*.env`, `.ssh/`, key files, credential stores blocked (`exit 77`) | Cold scans, live post-warm updates, symlinks, junctions &amp; in-tree hardlinks (see [`SECURITY.md`](./SECURITY.md)) |
| **Platforms &amp; signing** | Windows `x86_64`, Linux `x86_64`, macOS `arm64` · unsigned binaries | No Linux `arm64` or macOS Intel yet; verify `SHA256SUMS.txt` &amp; VirusTotal below |
| **Distribution** | Compiled binaries only (no source code published) | Self-verify offline, deny-list, and checksums in [`SECURITY.md`](./SECURITY.md) |
| **Cold start vs warm** | First query builds the local index (`Linux` `12.8–13.1s` vs `rg 16.2s`; `macOS` `1.08s` vs `rg 0.92s`) | Queries #2+ run in **`0.06–33 ms`** (Win Defender uncached initial build `80.65s`; restart reload `575ms`) |

<br>

## Complete Command &amp; Flag Reference

<details open>
<summary><strong>Core Search &amp; Code Navigation</strong></summary>

| Command | What It Does |
| :--- | :--- |
| `vx investigate '<task>' [-r DIR] [--mode ...] [-b TOK]` | 1-call fused evidence bundle (`e1..eN`), rare-ident boost, noise pruning &amp; auto-expanded top blocks |
| `vx expand <eN> [-r DIR] [-b TOK]` | Expand an evidence ID into its full enclosing block (stale-checked) |
| `vx ctx [DIR] [-r DIR] [--symbols] [--all] [-b TOK]` | One-shot code-first repo map, extension histogram &amp; optional top symbols |
| `vx impact <sym> [-r DIR] [-t TYPE] [-b TOK]` | Single-call blast radius: definitions, compact body slice, imports, callers &amp; tests |
| `vx refs <sym> [DIR] [-t TYPE] [--changed]` | Grouped definitions, imports, callers (with enclosing fn) &amp; tests |
| `vx slice <file[:line\|:start-end\|::symbol]> [-r DIR] [--block] [-b TOK] [--fresh]` | Read-only line-numbered range/block reader (default `~1,200 tok`; `=seen` dedupe in MCP) |
| `vx outline <file\|DIR> [-r DIR] [--fresh]` | Code-first multi-language symbol/declaration skeleton |
| `vx grep <pat> [FILE\|DIR\|-] [flags]` | Regex/literal search across dirs, single files, multi-roots, or stdin (`--and`/`--not`, `--group`, adaptive `50/20/12/8` caps + `# more_lines=`) |
| `vx diff [BASE] [-r DIR] [--staged] [--stat] [--all] [-b TOK]` | Read-only, noise-stripped, token-budgeted git diff (also accepts positional repo dir) |
| `vx trim [-b TOK] [--ctx N] [--all]` | Stdin test/build log compressor that keeps errors and tracebacks intact |
| `vx diagnose [-r DIR] [-b TOK] [--all]` | Stdin failure trace → enclosing code blocks (sensitive paths blocked) |
| `vx batch [--dedupe] [-b TOK\|--all] cmd1 ;; cmd2 ...` | Parallel fan-out (up to 24 cmds), fault isolation, bidirectional `slice` dedupe &amp; shared `3,200`-tok water-fill budget |
| `vx search <q> [-e ext] [--root DIR] [--changed]` | Filename-only ranked/paginated file discovery (AND/`!neg`/`ext:`/`*`/`?`, `--sort`, `--cursor @c:N`, `--fmt toon\|tsv\|paths\|json\|jsonl`) |

</details>

<details>
<summary><strong>All `vx grep` Flags</strong></summary>

- **Matching:** `-F` (literal), `-i` (ignore case), `-S` (smart case), `-s` (case sensitive), `-w` (whole word), `-v` (invert), `-U` (multiline), `--multiline-dotall`, `--regexp P`, `-f FILE` (pattern file)
- **Scope &amp; Filtering:** `-r <DIR|FILE>`, `--roots D1,D2`, `-t TYPE`, `-T TYPE`, `--ext rs,toml`, `-g PAT` (including `!neg`), `--changed` (git-dirty files only), `--no-comments`, `--profile code|all`, `-u/-uu/-uuu`, `--max-filesize SZ`, `-z` (`.gz`/`.zip`)
- **Output Shaping:** `--summary`, `--rank`, `--group` (lossless `## <path>` headings), `--block`/`--fn` (enclosing function), `-l` (files only), `--files-without-match`, `-c` (count lines), `--count-matches`, `-o` (only matching), `--unique`, `-A N` / `-B N` / `-C N` (context up to 50 lines), `--col`, `--trim`, `--sort path`, `--replace TMPL` (dry-run preview), `--fmt jsonl`, `--stats`, `-m N`, `-b TOK` / `--budget TOK`, `--all` (unclipped budget)

</details>

<details>
<summary><strong>Repo Hygiene, Watching &amp; System Commands</strong></summary>

| Command | What It Does |
| :--- | :--- |
| `vx map [DIR] [-r DIR] [--depth N] [--top N]` | Directory structure overview |
| `vx bloat [DIR] [-r DIR] [--top N]` | Largest files and folders |
| `vx dupes [DIR] [-r DIR] [--min-size B] [--max-files N]` | Duplicate file detection |
| `vx gc [--status\|--dry-run]` | Inspect or clean stale, dead-root, TTL-expired &amp; over-cap cache files |
| `vx mark` / `vx since <mark\|10m\|1h>` | Track filesystem changes since a mark or duration |
| `vx wait <path\|glob> [--timeout MS]` | Wait until a matching file event appears |
| `vx stat <path...>` | Compact file metadata check (no args prints usage; use `vx ping` for daemon stats) |
| `vx refresh [DIR]` | Force live index refresh |
| `vx policy [--reload]` | Inspect or reload local allow-root / deny policy |
| `vx install-path [--status\|--remove]` | Add/check/remove `vx` in user `PATH` (no admin) |
| `vx license [status\|set <KEY>\|clear]` | Offline license activation &amp; beta status |
| `vx mcp` / `vx ping` / `vx stop` / `vx about` | MCP server, health check, clean shutdown &amp; version info |

</details>

<br>

## Security &amp; Privacy

Because `vx` ships compiled binaries rather than source code, don't just take our word for it — verify it yourself (full guide in **[SECURITY.md](./SECURITY.md)**):

- **Strictly read-only** — never edits or deletes source files.
- **Zero telemetry &amp; offline** — no outbound network requests (verify on Linux with `unshare -n vx grep main -r .`, or monitor/block sockets on Windows/macOS).
- **Hard sensitive deny-list** — `.env`, `.env.*`, `*.env` (except example/sample/template variants), `.ssh/`, `id_rsa`, `client_secret.json`, `.npmrc`, `.pypirc`, `.netrc`, `.git-credentials`, `*.p12`, `*.pfx`, and credential stores are blocked (`exit 77`) across directory scans (`grep -r`, `investigate`, `search`, `ctx`, `map`, `outline`) and direct single-file commands (`slice`, `outline`, `stat`, `grep -r <file>`), including resolved symlinks, junctions, and hardlinks. See [`SECURITY.md`](./SECURITY.md) for the exact unprivileged OS boundary.
- **Path-traversal guard &amp; strict MCP annotations** — `../` segments are rejected, and `vx mcp` declares `readOnlyHint: true`, `destructiveHint: false`, `idempotentHint: true`, `openWorldHint: false`.
- **Clean exit codes** — `0` ok · `2` unreachable · `64` usage · `65` bad input · `69` missing/unindexed/not git · `75` timeout · `77` policy denied.

### Checksums &amp; VirusTotal (`v1.6.2`)

| Platform | Archive | SHA-256 | VirusTotal |
| :--- | :--- | :--- | :--- |
| **Windows** (x86_64) | `vx-windows-x86_64.zip` | `a3a8d68c9ee9ef415a869a5e7be77346ccab79dc191800345502b31100a099bc` | [1 / 66](https://www.virustotal.com/gui/file/a3a8d68c9ee9ef415a869a5e7be77346ccab79dc191800345502b31100a099bc) * |
| **Linux** (x86_64) | `vx-linux-x86_64.tar.gz` | `59788c4362469f85581f76f504ced5ca6218c08e34461411323287bbebe44c8d` | [0 / 62](https://www.virustotal.com/gui/file/59788c4362469f85581f76f504ced5ca6218c08e34461411323287bbebe44c8d) |
| **macOS** (arm64) | `vx-macos-arm64.tar.gz` | `be12af43ca53929a3fc0c0099d7b26b63a04873f1a51b5bd54b6f80af45a6fb2` | [0 / 61](https://www.virustotal.com/gui/file/be12af43ca53929a3fc0c0099d7b26b63a04873f1a51b5bd54b6f80af45a6fb2) |

<sub>* Windows: 1 flag on an unsigned binary; the other 65 vendors report clean. Verify SHA-256 against <code>SHA256SUMS.txt</code> before running. Linux requires <code>glibc &gt;= 2.34</code> (Debian 12+, Ubuntu 22.04+, RHEL 9+); macOS ARM64 requires <code>macOS 11+</code>. Full self-verification commands in <a href="./SECURITY.md">SECURITY.md</a>.</sub>

---

<p align="center">
  <a href="https://registry.modelcontextprotocol.io/v0/servers?search=io.github.Dhanesh-code/vx">Official MCP Registry</a> ·
  <a href="https://mcpservers.org/servers/dhanesh-code/vx">mcpservers.org</a> ·
  <a href="https://mcprush.com/to/vx-mcp?ref=badge">MCPRush</a> ·
  <a href="https://github.com/Dhanesh-code/vx/blob/main/CHANGELOG.md">Changelog</a> ·
  <a href="https://github.com/Dhanesh-code/vx/blob/main/BENCHMARKS.md">Benchmarks</a> ·
  <a href="https://github.com/Dhanesh-code/vx/blob/main/SECURITY.md">Security</a> ·
  <a href="https://github.com/Dhanesh-code/vx/issues">Report Issue</a>
</p>

<p align="center">
  <a href="https://mcprush.com/to/vx-mcp?ref=badge"><picture><source media="(prefers-color-scheme: dark)" srcset="https://mcprush.com/badge/vx-mcp/score.svg"><source media="(prefers-color-scheme: light)" srcset="https://mcprush.com/badge/vx-mcp/score.svg?theme=light"><img alt="vx MCP on mcprush" src="https://mcprush.com/badge/vx-mcp/score.svg" height="20"></picture></a>
</p>

<sub>Binary releases only — no source code is published in this repository. Licensed under the [Proprietary Binary License](./LICENSE). © 2026 Dhanesh Singh. All Rights Reserved.</sub>
