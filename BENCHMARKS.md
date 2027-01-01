# `vx` Cross-Platform Benchmarks (`v1.6.1`)

Apples-to-apples performance, scale, and token-efficiency benchmarks comparing **`vx` (CLI + persistent MCP)** against **`ripgrep` (`rg`)**, **`fd`**, **`ugrep`**, **`git`**, and full-file reads on **Windows**, **Linux (`ubuntu-latest`)**, and **macOS ARM64 (`macos-latest`)**.

<p align="center">
  <a href="#at-a-glance-scorecard">Scorecard</a> ·
  <a href="#latency--context-charts">Charts</a> ·
  <a href="#honest-caveats--where-vx-ties-or-loses">Caveats</a> ·
  <a href="#verified-scale--limits">Scale Limits</a> ·
  <a href="#full-raw-tables">Raw Data</a> ·
  <a href="#methodology--reproducibility">Methodology</a>
</p>

---

## At-a-Glance Scorecard

Every number below is **persistent MCP stdio median** (CLI in parentheses) on warm repositories unless marked cold or unindexed. Full hit-count and file-list parity verified.

| Workload | Windows `x86_64` | Linux `x86_64` | macOS `arm64` | vs Baseline |
| :--- | ---: | ---: | ---: | :--- |
| **Warm grep** (`rust-lang/rust`, 65k+) | `0.90 ms` (`6.46`) | **`0.62 ms`** (`1.65`) | `0.53 ms` (`3.23`) | **`350×–1,068×`** vs `rg` |
| **`investigate`** (`rust-lang/rust`, auto-expanded) | `5.46 ms` (`12.65`) | **`3.47 ms`** (`6.09`) | `6.01 ms` (`8.89`) | **`57×–123×`** vs `rg` |
| **`investigate`** (`llvm-project`, 150k+) | — *(Unix CI)* | `15.86 ms` (`17.50`) | **`14.71 ms`** (`16.97`) | **`96×–97×`** vs `rg` |
| **`ctx --symbols`** (`rust-lang/rust`) | `29.17 ms` (`43.25`) | **`6.89 ms`** (`9.00`) | `9.83 ms` (`13.10`) | Code-first orientation |
| **`batch --dedupe`** (4 cmds, `rust-lang/rust`) | `31.82 ms` | **`9.70 ms`** (`11.40`) | `11.49 ms` (`15.15`) | Parallel fan-out |
| **`diff --stat`** (`rust-lang/rust`) | `0.25 ms` (`6.73`) | **`0.08 ms`** (`0.74`) | `0.20 ms` (`2.90`) | **`441×–1,897×`** vs `git` |
| **`search *.rs -n 50`** (`rust-lang/rust`) | `0.88 ms` (`6.65`) | **`0.09 ms`** (`0.78`) | `0.11 ms` (`2.22`) | **`10.4×–30.5×`** vs `fd` |
| **1 GB unindexed `-c`** (full scan) | `95.96 ms` (`9,481 MB/s`) | `89.84 ms` (`11,008 MB/s`) | **`75.62 ms`** (`13,677 MB/s`) | **`1.43×–3.55×`** vs `rg` |
| **Cold #1** (`torvalds/linux`, unindexed) | `n/a` *(see caveats)* | **`12.75 s`** (`drop_caches=3`) | `1.08 s` *(unpriv Darwin)* | **`1.27×`** Linux · `0.86×` macOS |
| **5,000-line test log** (`vx trim`, stdin) | `6.48 ms` | **`2.22 ms`** | `5.22 ms` | **`99.7%`** tok saved (`3/3` errs) |

---

## Latency & Context Charts

### Speed — `vx` MCP vs Baseline
<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="./assets/bench-dark.svg">
    <source media="(prefers-color-scheme: light)" srcset="./assets/bench-light.svg">
    <img alt="vx MCP vs baseline latency comparison" src="./assets/bench-dark.svg" width="100%">
  </picture>
</p>

### Context Window Impact — Tokens Sent to the Model
<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="./assets/bench-tokens-dark.svg">
    <source media="(prefers-color-scheme: light)" srcset="./assets/bench-tokens-light.svg">
    <img alt="vx token reduction vs raw tool output" src="./assets/bench-tokens-dark.svg" width="100%">
  </picture>
</p>

### Scale Throughput — Unindexed ~1 GB Full Scan (`-c`, Shared Scale)
<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="./assets/bench-scale-dark.svg">
    <source media="(prefers-color-scheme: light)" srcset="./assets/bench-scale-light.svg">
    <img alt="vx vs ripgrep 1 GB full-scan throughput across Windows, Linux, and macOS" src="./assets/bench-scale-dark.svg" width="100%">
  </picture>
</p>

### Cold #1 — First Unindexed Run (Full Transparency)
<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="./assets/bench-cold-dark.svg">
    <source media="(prefers-color-scheme: light)" srcset="./assets/bench-cold-light.svg">
    <img alt="vx vs ripgrep cold first-run comparison on Linux and macOS" src="./assets/bench-cold-dark.svg" width="100%">
  </picture>
</p>

---

## Honest Caveats & Where `vx` Ties or Loses

1. **macOS Cold #1 (`1.08 s` vs `rg 0.92 s`, `0.86×`):** Improved from `5.96–8.12 s` in `v1.5.0`, but unprivileged Darwin cannot drop OS page cache before `rg` runs second against pages warmed by `vx`. Queries #2+ are **`12×–1,112×`** faster than `rg`.
2. **Windows CLI `S2` (`-F -m 200`, `6.45 ms` vs `rg 5.73 ms`, `0.89×`):** Process launch + local IPC overhead makes Windows CLI slightly trail `rg` on ultra-short early-exit queries; persistent **MCP mode** drops it to **`0.37 ms`** (`15.46×` faster than `rg`).
3. **Windows initial uncached build (Defender active):** First uncached read of `65,783` files on local Windows NTFS took `80.65 s` under real-time antivirus scanning; subsequent daemon restart reloads from the persisted local index take **`575.01 ms`**.
4. **Linux `llvm-project` transient VM disk stall:** On run `53153770500`, `rg` hit a `23–45 s` Azure disk stall on `M1`/`M2`/`M5` (`outlier n=1`). Un-stalled Linux `rg` baselines from `53146501988` (`1,594 / 1,560 / 1,519 ms`) are used in tables below so ratios are never inflated.
5. **File-count deltas (`0.5%–1.7%`):** Default noise-directory skips (`bin/`, `build/`, `pkg/`) account for small differences on broad Linux/Rust queries (`L3`/`L5`/`L6`/`L7`/`L8`/`R3`); exact rare queries (`L1` `51/51`, `L2` `51/51`, `L4` `11/11`, `R1` `17/17`) match `100%`.
6. **`ugrep` `/dev/null` pitfall (corrected):** Piping `ugrep` to `/dev/null` silently triggers `ugrep`'s `-q` early-exit mode on high-match alternations. Every `ugrep` row below drains through a real 64 KB pipe (`95` / `11` / `52,307–52,308` lines).
7. **Windows `A6`/`A9` freshness:** The scorecard and notes include freshly measured `v1.6.1` Windows MCP `A6 = 31.82 ms`, `A9 = 29.17 ms` (`CLI A9 = 43.25 ms`), `A1 = 5.46 ms`, `A13 = 0.25 ms`, `F2 = 0.88 ms`, `R1 = 0.90 ms`. The collapsible full Windows table (`1b`) also retains the complete `std_bench`-style baseline matrix.
8. **Not extrapolated:** `MB/s` is reported **only** on full-scan rows (`S1`, `S2-full`, `S3`, `S4`, `S6`, `S7-full`), never extrapolated from `-m 200` early-exit timings.

---

## Verified Scale & Limits

| Dimension | Honestly Verified Ceiling | Default Cap / Override |
| :--- | :--- | :--- |
| **Monorepo indexing** | **`150k+` files** (`llvm/llvm-project`, Linux + macOS) | `250,000` files/root overlay cap · not yet tested above `250k` |
| **Single-file scan** | **`~1 GB` unindexed** across Windows, Linux, macOS | `4 MB` (`code`) / `32 MB` (`all`) default · override `--max-filesize 2G` |
| **Cross-file `investigate` graph** | Up to **`4,000`** code files; co-change skips commits `> 30` files | Exact text/symbol matches remain unbounded; scope with `-r <subdir>` |
| **`batch` parallel fan-out** | Up to **`24`** sub-commands per call | `3,200`-token shared water-fill budget · override `-b <TOK>` or `--all` |
| **Regex safety** | Linear-time execution (ReDoS-proof) | No lookarounds or backrefs · use `--and`/`--not` or `-F` |
| **Supported targets** | Windows `x86_64`, Linux `x86_64`, macOS `arm64` | Not yet built for Linux `arm64` or Intel macOS |

---

## Full Raw Tables

All measurements kept intact inside collapsible sections so nothing is hidden or summarized away.

<details>
<summary><strong>1. Windows Local Hardware (i9-14900HX · `rust-lang/rust` 65,783 files · `242.9 MB` / `971.7 MB` · `sharkdp/fd`)</strong></summary>

- **Environment:** Windows 11 x86_64, Intel Core i9-14900HX (24C/32T), 15.7 GB RAM, NVMe SSD, `rg 16.0.0`, `fd 10.5.2`, `ugrep 7.8.5`, `git 2.56.1`.
- **Fresh `v1.6.1` quick refresh (`rust-lang/rust`):** MCP `R1` `0.90 ms`, `A1` `5.46 ms` (CLI `12.65 ms`), `A6` `31.82 ms`, `A9` `29.17 ms` (CLI `43.25 ms`), `A13` `0.25 ms` (CLI `6.73 ms`), `F2` `0.88 ms` (CLI `6.65 ms`).

#### 1a. Single-File Throughput (`242.9 MB` & `971.7 MB` unindexed `.rs` concat)

| Test | CLI ms | MCP ms | `rg` ms | CLI/`rg` | MCP/`rg` | CLI MB/s | `rg` MB/s | Hits (`vx`/`rg`) |
|---|---:|---:|---:|---:|---:|---:|---:|---|
| S1 `MirBorrowckCtxt` (`242.9 MB`, full) | `34.58` | **`30.16`** | `108.99` | `3.15x` | `3.61x` | `7,026` | `2,228` | `104 / 104` |
| S2 `fn ` (`242.9 MB`, `-F -m 200` each) | `6.45` | **`0.37`** | `5.73` | `0.89x` | `15.46x` | `n/a (early-exit)` | `n/a (early-exit)` | `200 / 200` |
| S2-full `fn ` (`242.9 MB`, `-F -c`) | `34.85` | **`24.46`** | `105.96` | `3.04x` | `4.33x` | `6,970` | `2,292` | `403,534 / 403,534` |
| S3 `fn\s+\w+_borrowck` (`242.9 MB`, full) | `32.25` | **`25.68`** | `117.64` | `3.65x` | `4.58x` | `7,532` | `2,065` | `18 / 18` |
| S4 `-i mirborrowckctxt` (`242.9 MB`, full) | `31.99` | **`25.03`** | `108.68` | `3.40x` | `4.34x` | `7,593` | `2,235` | `104 / 104` |
| S5 No-literal `[A-Za-z]{30}` (`242.9 MB`, `-m 200`) | `6.08` | **`0.89`** | `7.50` | `1.23x` | `8.41x` | `n/a (early-exit)` | `n/a (early-exit)` | `200 / 200` |
| S6 Middle-anchor `[A-Z]\w+\s+MirBorrowckCtxt` | `32.70` | **`25.00`** | `96.00` | `2.94x` | `3.84x` | `7,428` | `2,530` | `0 / 0` |
| S7 **1 GB (`971.7 MB`)** `-n -m 200` | `113.48` | **`98.52`** | `168.66` | `1.49x` | `1.71x` | `n/a (early-exit)` | `n/a (early-exit)` | `200 / 200` |
| S7-full **1 GB (`971.7 MB`)** `-c` | `102.49` | **`95.96`** | `364.25` | `3.55x` | `3.80x` | **`9,481`** | `2,667` | `416 / 416` |

#### 1b. `rust-lang/rust` Warm (`65,783` files)

| Case | CLI ms | MCP ms | `rg` ms | CLI/`rg` | MCP/`rg` | `ugrep` ms | MCP/`ugrep` | `vx`/`rg` files | `vx`/`rg` tok |
|---|---:|---:|---:|---:|---:|---:|---:|---|---|
| R1 `MirBorrowckCtxt` | `6.46` | **`0.80`** | `314.55` | `48.7x` | `391.4x` | `386.60` | `481.1x` | `17 / 17` | `640 / 1,846` |
| R2 `--summary --rank` | `6.30` | **`0.84`** | `306.77` | `48.7x` | `366.9x` | `n/a` | `n/a` | `n/a` | `517 / 1,846` |
| R3 `\b[A-Z]{12,}\b` | `11.30` | **`5.77`** | `355.55` | `31.5x` | `61.6x` | `383.54` | `66.5x` | `298 / 315` | `632 / 65,750` |
| R4 `refs MirBorrowckCtxt` | `7.53` | **`2.57`** | `303.66` | `40.3x` | `118.0x` | `n/a` | `n/a` | `n/a` | `834 / 1,846` |
| R5 `--files-without-match` | `7.79` | **`2.39`** | `213.65` | `27.4x` | `89.4x` | `n/a` | `n/a` | `n/a` | `425 / 771,400` |

#### 1c. Windows File Search (`rust-lang/rust`, vs `fd` & `rg --files`)

| Case | CLI ms | MCP ms | `fd` ms | CLI/`fd` | MCP/`fd` | `rg --files` ms | `vx` tok |
|---|---:|---:|---:|---:|---:|---:|---:|
| F1 exact `borrowck_errors.rs` | `6.97` | **`1.67`** | `47.27` | `6.8x` | `28.3x` | `36.22` | `29` |
| F2 wildcard `*.rs` (`-n 50`) | `5.95` | **`0.34`** | `5.99` | `1.0x` | `17.6x` | `44.25` | `1,092` |
| F3 wildcard `*.toml` (`-n 50`) | `5.36` | **`0.22`** | `6.36` | `1.2x` | `28.5x` | `36.99` | `806` |
| F4 substring `borrowck` | `7.43` | **`1.83`** | `45.24` | `6.1x` | `24.7x` | `36.24` | `882` |
| F5 `--sort size` | `6.07` | **`0.62`** | `n/a` | `n/a` | `n/a` | `n/a` | `756` |
| F6 cursor `@c:50` | `5.88` | **`0.32`** | `n/a` | `n/a` | `n/a` | `n/a` | `1,127` |
| F7 `--hidden` | `7.49` | **`1.81`** | `46.99` | `6.3x` | `26.0x` | `n/a` | `713` |
| F8 `--fmt jsonl` | `5.78` | **`0.35`** | `n/a` | `n/a` | `n/a` | `n/a` | `1,159` |

#### 1d. Windows Feature Matrix (`rust-lang/rust`, `A1–A16`)

| Feature | CLI ms | MCP ms | `vx` tok | Baseline | Base ms | Base tok | Notes |
|---|---:|---:|---:|---|---:|---:|---|
| A1 `investigate` (`explain`, `-b 1500`) | `10.45` | **`4.28`** | `2,081` | `rg -n` | `309.44` | `1,895` | `v1.6.1`: `12.65 / 5.46 ms` |
| A2 `expand e1` (`-b 600`) | `4.78` | **`0.69`** | `635` | full file | `n/a` | `6,314` | stale-checked |
| A3 `impact MirBorrowckCtxt` | `8.12` | **`3.07`** | `872` | `rg -n` | `309.44` | `1,895` | defs+callers+tests |
| A4 `outline` (`borrow_set.rs`) | `5.29` | **`0.18`** | `548` | full file | `n/a` | `6,314` | cached |
| A5 `slice --block` | `5.69` | **`0.40`** | `367` | full file | `n/a` | `6,314` | exact block |
| A6 `batch --dedupe` (4 cmds) | `76.04` | **`31.82`** | `1,820` | 1× `rg -n` | `309.44` | `1,895` | `v1.6.1` MCP (`68.35` pre-`v1.6.0`) |
| A7 `grep --and/--not` | `21.24` | **`11.68`** | `159` | `none` | `n/a` | `n/a` | boolean (`files=2, hits=5`) |
| A8 `grep --group` | `5.76` | **`0.86`** | `536` | `rg -n` | `309.44` | `1,895` | lossless grouping |
| A9 `ctx --symbols` | `43.25` | **`29.17`** | `472` | `none` | `n/a` | `n/a` | `v1.6.1` (`73.12 / 68.68` pre-`v1.6.0`) |
| A10 `map --depth 2` | `14.02` | **`2.87`** | `121` | `fd -d 2 -t d` | `16.26` | `n/a` | dir summary |
| A11 `bloat --top 10` | `8.52` | **`2.83`** | `83` | `none` | `n/a` | `n/a` | largest files |
| A12 `dupes` (`rustc_borrowck`) | `5.39` | **`0.23`** | `50` | `none` | `n/a` | `n/a` | exact hashes |
| A13 `diff --stat` | `5.01` | **`0.20`** | `20` | `git diff --stat` | `209.93` | `0` | `v1.6.1`: `6.73 / 0.25 ms` |
| A14 `trim` (5,000-line log) | `6.48` | `n/a (stdin)` | `92` | raw log | `n/a` | `35,990` | `99.7%` saved, `3/3` errs |
| A15 `diagnose` (1 frame) | `5.31` | `n/a (stdin)` | `431` | full file | `n/a` | `6,314` | frame → block |
| A16 `gc --status` | `5.79` | **`0.46`** | `73` | `none` | `n/a` | `n/a` | cache audit |

#### 1e. Windows Feature Suite (`sharkdp/fd`)

| Feature | CLI ms | MCP ms | `vx` tok | Baseline | Base ms | Base tok |
|---|---:|---:|---:|---|---:|---:|
| `search *.rs` (`-n 50`) | `5.79` | **`0.26`** | `233` | `fd` / `rg --files` | `6.24 / 8.46` | `203` |
| `grep Batch -r` | `5.91` | **`0.30`** | `370` | `rg -n` | `10.52` | `435` |
| `grep --and/--not` | `n/a` | `n/a` | `n/a` | `none` | `n/a` | `n/a` | *(pre-fix omitted; see 1d A7)* |
| `grep --group` | `5.59` | **`0.29`** | `310` | `rg -n` | `10.52` | `435` |
| `investigate` (`explain`, `-b 1500`) | `6.86` | **`1.22`** | `824` | `rg -n` | `10.27` | `445` |
| `impact ExecutionMode` | `6.24` | **`1.04`** | `669` | `rg -n` | `10.27` | `445` |
| `outline src/config.rs` | `5.32` | **`0.17`** | `42` | full file | `n/a` | `1,252` |
| `slice --block` (`::is_printing`) | `5.52` | **`0.28`** | `46` | full file | `n/a` | `1,252` |
| `batch --dedupe` (4 cmds) | `69.13` | **`5.82`** | `995` | `none` | `n/a` | `n/a` |
| `ctx --symbols` | `11.51` | **`5.08`** | `400` | `none` | `n/a` | `n/a` |
| `map --depth 2` | `5.51` | **`0.23`** | `107` | `fd -d 2 -t d` | `11.35` | `n/a` |
| `bloat --top 10` | `5.14` | **`0.22`** | `92` | `none` | `n/a` | `n/a` |
| `dupes --top 10` | `5.06` | **`0.23`** | `40` | `none` | `n/a` | `n/a` |
| `diff --stat -r` | `5.00` | **`0.21`** | `20` | `git diff --stat` | `26.94` | `0` |
| `gc --status` | `5.85` | **`0.49`** | `73` | `none` | `n/a` | `n/a` |
| `trim` (5,000-line log) | `6.71` | `n/a (stdin)` | `92` | raw log | `n/a` | `35,990` |
| `diagnose` (1 frame) | `5.72` | `n/a (stdin)` | `262` | full file | `n/a` | `1,252` |

</details>

<details>
<summary><strong>2. Linux `x86_64` (`ubuntu-latest`, 2 vCPUs · `torvalds/linux`, `rust-lang/rust`, `ugrep`, `1 GB`)</strong></summary>

- **Cold #1 (`drop_caches=3`):** `v1.6.x` `53161343670`: **`13,088.78 ms`** vs `rg 16,206.58 ms` (**`1.24x`**) · `eaa84b8`: **`12,752.01 ms`** vs `rg 16,157.90 ms` (**`1.27x`**).

#### 2a. `torvalds/linux` Warm (`hyperfine 1.19.0` w1/r3 on L1/L4/L5/L7; MCP w2/r7)

| Case | CLI ms | MCP ms | `rg` ms | CLI/`rg` | MCP/`rg` | Method | `vx`/`rg` files | `vx`/`rg` tok |
|---|---:|---:|---:|---:|---:|---|---|---|
| L1 `PM_SUSPEND_MEM` | `17.55` | **`17.38`** | `660.12` | `37.6x` | `38.0x` | `hf(1,3)` | `51 / 51` | `604 / 2,568` |
| L2 `-i pm_suspend_mem` | `19.50` | **`18.13`** | `711.20` | `36.5x` | `39.2x` | `med(7/3)` | `51 / 51` | `604 / 2,568` |
| L3 `-w schedule` | `6.22` | **`5.17`** | `721.98` | `116.1x` | `139.6x` | `med(7/3)` | `1,605 / 1,638` | `637 / 140,225` |
| L4 `struct\s+task_struct\s*\{` | `36.42` | `57.40` | `722.81` | `19.8x` | `12.6x` | `hf(1,3)` | `11 / 11` | `239 / 308` |
| L5 5-way alternation | `7.24` | **`5.84`** | `852.43` | `117.7x` | `146.1x` | `hf(1,3)` | `12,790 / 12,851` | `595 / 1,531,006` |
| L6 `-F EXPORT_SYMBOL(` | `2.58` | **`1.49`** | `654.57` | `253.5x` | `438.1x` | `med(7/3)` | `2,708 / 2,913` | `604 / 445,270` |
| L7 `\b[A-Z]{6,}_[A-Z]{6,}\b` | `3.92` | **`2.34`** | `3,195.09` | `815.4x` | `1,365.8x` | `hf(1,3)` | `26,313 / 26,763` | `657 / 4,147,074` |
| L8 `\b[A-Z]{12,}\b` | `7.28` | **`6.10`** | `3,032.99` | `416.4x` | `497.2x` | `med(5/2)` | `9,457 / 9,619` | `662 / 992,350` |

#### 2b. `ugrep` Spot-Check (`torvalds/linux`, 64 KB pipe drain)

| Case | CLI ms | MCP ms | `rg` ms | `ugrep` ms | CLI/`ug` | MCP/`ug` | `ug` lines |
|---|---:|---:|---:|---:|---:|---:|---:|
| U1 `PM_SUSPEND_MEM` | `11.89` | **`10.55`** | `660.12` | `773.47` | `65.1x` | `73.3x` | `95` |
| U2 `struct\s+task_struct\s*\{` | `31.54` | **`29.22`** | `722.81` | `721.21` | `22.9x` | `24.7x` | `11` |
| U3 5-way alternation | `5.42` | **`3.72`** | `852.43` | `858.77` | `158.5x` | `231.0x` | `52,308` |

#### 2c. `rust-lang/rust` Warm

| Case | CLI ms | MCP ms | `rg` ms | CLI/`rg` | MCP/`rg` | `vx`/`rg` files | `vx`/`rg` tok |
|---|---:|---:|---:|---:|---:|---|---|
| R1 `MirBorrowckCtxt` | `1.65` | **`0.62`** | `433.27` | `262.2x` | `701.9x` | `17 / 17` | `641 / 2,066` |
| R2 `--summary --rank` | `1.83` | **`0.76`** | `433.27` | `236.1x` | `568.3x` | `n/a` | `518 / 2,066` |
| R3 `\b[A-Z]{12,}\b` | `3.25` | **`2.22`** | `967.88` | `297.9x` | `436.8x` | `300 / 315` | `539 / 71,498` |
| R4 `refs MirBorrowckCtxt` | `7.18` | **`6.89`** | `433.27` | `60.3x` | `62.9x` | `n/a` | `835 / 2,066` |
| R5 `--files-without-match` | `1.80` | **`0.67`** | `686.82` | `382.3x` | `1,021.5x` | `n/a` | `437 / 933,047` |

#### 2d. Single-File Throughput (`260.5 MB` & `1,042.1 MB` unindexed)

| Pattern | CLI ms | MCP ms | `rg` ms | CLI/`rg` | MCP/`rg` | CLI MB/s | `rg` MB/s | Hits (`vx`/`rg`) |
|---|---:|---:|---:|---:|---:|---:|---:|---|
| S1 `PM_SUSPEND_MEM` (full) | `34.75` | `34.79` | `49.17` | `1.42x` | `1.41x` | `7,497` | `5,298` | `53 / 53` |
| S2 `return 0;` (`-F -m 200` each) | `1.27` | **`0.37`** | `1.80` | `1.41x` | `4.80x` | `n/a (early-exit)` | `n/a (early-exit)` | `200 / 200` |
| S2-full `return 0;` (`-F -c`) | `31.31` | `31.42` | `45.85` | `1.46x` | `1.46x` | `8,320` | `5,682` | `34,536 / 34,536` |
| S3 `struct\s+task_struct\s*\{` (full) | `37.72` | `37.63` | `54.09` | `1.43x` | `1.44x` | `6,906` | `4,817` | `0 / 0` |
| S4 `-i pm_suspend_mem` (full) | `35.96` | `35.58` | `58.41` | `1.62x` | `1.64x` | `7,244` | `4,460` | `53 / 53` |
| S5 No-literal `[A-Za-z]{30}` (`-m 200`) | `24.06` | **`23.56`** | `315.84` | `13.13x` | `13.40x` | `n/a (early-exit)` | `n/a (early-exit)` | `200 / 200` |
| S6 Middle-anchor `[A-Z]\w+\s+PM_SUSPEND_MEM` | `35.61` | `35.36` | `46.61` | `1.31x` | `1.32x` | `7,316` | `5,589` | `0 / 0` |
| S7 **1 GB (`1,042.1 MB`)** `-n -m 200` *(53153770500)* | `125.33` | `123.64` | `196.54` | `1.57x` | `1.59x` | `n/a (early-exit)` | `n/a (early-exit)` | `200 / 200` |
| S7-full **1 GB (`1,042.1 MB`)** `-c` *(53153770500)* | `94.68` | **`89.84`** | `135.64` | `1.43x` | `1.51x` | **`11,008`** | `7,683` | `212 / 212` |

#### 2e. AI Agent Token & Call Savings

| Task | `vx` calls | CLI ms | MCP ms | `vx` tok | `rg` calls | `rg` ms | `rg` tok | Saved |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| T1 rust: localize `MirBorrowckCtxt` | `1` | `4.51` | **`3.50`** | `1,238` | `2` | `814.80` | `2,524` | `51.0%` |
| T2 linux: orient + localize `PM_SUSPEND_MEM` | `1` | `24.84` | **`23.59`** | `615` | `2` | `814.58` | `2,141,447` | `100.0%` |
| T3 rust: `TypeckResults` summary vs raw `rg` | `1` | `2.53` | **`1.24`** | `638` | `1` | `411.93` | `8,171` | `92.2%` |

</details>

<details>
<summary><strong>3. macOS `arm64` (`macos-latest`, 5 CPUs · `torvalds/linux`, `rust-lang/rust`, `ugrep`, `1 GB`)</strong></summary>

- **Cold #1 (unprivileged Darwin):** `53162527824`: **`1,075.83 ms`** vs `rg 921.06 ms` (`0.86x` — improved from `5.96–8.12 s`).

#### 3a. `torvalds/linux` Warm (`hyperfine 1.19.0` w1/r3 on L1/L4/L5/L7; MCP w2/r7)

| Case | CLI ms | MCP ms | `rg` ms | CLI/`rg` | MCP/`rg` | Method | `vx`/`rg` files | `vx`/`rg` tok |
|---|---:|---:|---:|---:|---:|---|---|---|
| L1 `PM_SUSPEND_MEM` | `22.77` | `23.48` | `881.32` | `38.7x` | `37.5x` | `hf(1,3)` | `51 / 51` | `621 / 2,592` |
| L2 `-i pm_suspend_mem` | `34.77` | **`20.35`** | `1,067.70` | `30.7x` | `52.5x` | `med(7/3)` | `51 / 51` | `621 / 2,592` |
| L3 `-w schedule` | `11.70` | **`10.51`** | `880.07` | `75.2x` | `83.7x` | `med(7/2)` | `1,605 / 1,638` | `545 / 141,168` |
| L4 `struct\s+task_struct\s*\{` | `40.16` | **`32.63`** | `903.29` | `22.5x` | `27.7x` | `hf(1,3)` | `11 / 11` | `239 / 311` |
| L5 5-way alternation | `8.02` | **`5.21`** | `950.56` | `118.6x` | `182.4x` | `hf(1,3)` | `12,789 / 12,850` | `618 / 1,544,054` |
| L6 `-F EXPORT_SYMBOL(` | `4.63` | **`2.44`** | `918.65` | `198.5x` | `375.8x` | `med(7/3)` | `2,708 / 2,913` | `561 / 449,464` |
| L7 `\b[A-Z]{6,}_[A-Z]{6,}\b` | `9.62` | **`7.62`** | `1,565.15` | `162.8x` | `205.5x` | `hf(1,3)` | `26,309 / 26,759` | `646 / 4,181,208` |
| L8 `\b[A-Z]{12,}\b` | `5.57` | **`2.77`** | `1,616.17` | `290.1x` | `584.0x` | `med(7/2)` | `9,456 / 9,618` | `625 / 999,408` |

#### 3b. `ugrep` Spot-Check (`torvalds/linux`, 64 KB pipe drain)

| Case | CLI ms | MCP ms | `rg` ms | `ugrep` ms | CLI/`ug` | MCP/`ug` | `ug` lines |
|---|---:|---:|---:|---:|---:|---:|---:|
| U1 `PM_SUSPEND_MEM` | `20.54` | **`19.89`** | `881.32` | `1,162.80` | `56.6x` | `58.5x` | `95` |
| U2 `struct\s+task_struct\s*\{` | `33.98` | **`33.29`** | `903.29` | `1,000.75` | `29.5x` | `30.1x` | `11` |
| U3 5-way alternation | `7.82` | **`4.62`** | `950.56` | `1,157.13` | `147.9x` | `250.2x` | `52,307` |

#### 3c. `rust-lang/rust` Warm

| Case | CLI ms | MCP ms | `rg` ms | CLI/`rg` | MCP/`rg` | `vx`/`rg` files | `vx`/`rg` tok |
|---|---:|---:|---:|---:|---:|---|---|
| R1 `MirBorrowckCtxt` | `3.23` | **`0.53`** | `570.13` | `176.3x` | `1,068.3x` | `17 / 17` | `452 / 2,080` |
| R2 `--summary --rank` | `2.66` | **`0.51`** | `570.13` | `214.6x` | `1,112.3x` | `n/a` | `518 / 2,080` |
| R3 `\b[A-Z]{12,}\b` | `7.07` | **`3.99`** | `656.00` | `92.7x` | `164.5x` | `300 / 315` | `613 / 71,857` |
| R4 `refs MirBorrowckCtxt` | `7.99` | **`5.45`** | `570.13` | `71.4x` | `104.7x` | `n/a` | `835 / 2,080` |
| R5 `--files-without-match` | `3.62` | **`1.03`** | `734.34` | `202.9x` | `709.7x` | `n/a` | `438 / 943,147` |

#### 3d. Single-File Throughput (`260.5 MB` & `1,042.1 MB` unindexed)

| Pattern | CLI ms | MCP ms | `rg` ms | CLI/`rg` | MCP/`rg` | CLI MB/s | `rg` MB/s | Hits (`vx`/`rg`) |
|---|---:|---:|---:|---:|---:|---:|---:|---|
| S1 `PM_SUSPEND_MEM` (full) | `28.17` | **`24.92`** | `49.77` | `1.77x` | `2.00x` | `9,250` | `5,235` | `53 / 53` |
| S2 `return 0;` (`-F -m 200` each) | `2.77` | **`0.66`** | `3.72` | `1.34x` | `5.61x` | `n/a (early-exit)` | `n/a (early-exit)` | `200 / 200` |
| S2-full `return 0;` (`-F -c`) | `25.85` | **`21.58`** | `43.31` | `1.68x` | `2.01x` | `10,081` | `6,016` | `34,536 / 34,536` |
| S3 `struct\s+task_struct\s*\{` (full) | `32.13` | **`25.37`** | `58.41` | `1.82x` | `2.30x` | `8,109` | `4,461` | `0 / 0` |
| S4 `-i pm_suspend_mem` (full) | `26.44` | **`25.03`** | `75.44` | `2.85x` | `3.01x` | `9,853` | `3,453` | `53 / 53` |
| S5 No-literal `[A-Za-z]{30}` (`-m 200`) | `98.91` | **`84.60`** | `372.35` | `3.76x` | `4.40x` | `n/a (early-exit)` | `n/a (early-exit)` | `200 / 200` |
| S6 Middle-anchor `[A-Z]\w+\s+PM_SUSPEND_MEM` | `24.79` | **`22.83`** | `47.09` | `1.90x` | `2.06x` | `10,510` | `5,532` | `0 / 0` |
| S7 **1 GB (`1,042.1 MB`)** `-n -m 200` *(53152689382)* | `81.15` | `80.79` | `147.53` | `1.82x` | `1.83x` | `n/a (early-exit)` | `n/a (early-exit)` | `200 / 200` |
| S7-full **1 GB (`1,042.1 MB`)** `-c` *(53152689382)* | `76.20` | **`75.62`** | `150.18` | `1.97x` | `1.99x` | **`13,677`** | `6,939` | `212 / 212` |

#### 3e. AI Agent Token & Call Savings

| Task | `vx` calls | CLI ms | MCP ms | `vx` tok | `rg` calls | `rg` ms | `rg` tok | Saved |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| T1 rust: localize `MirBorrowckCtxt` | `1` | `8.04` | **`5.88`** | `1,239` | `2` | `1,079.08` | `2,541` | `51.2%` |
| T2 linux: orient + localize `PM_SUSPEND_MEM` | `1` | `35.73` | **`33.22`** | `622` | `2` | `922.03` | `2,167,301` | `100.0%` |
| T3 rust: `TypeckResults` summary vs raw `rg` | `1` | `4.38` | **`1.82`** | `638` | `1` | `523.83` | `8,222` | `92.2%` |

</details>

<details>
<summary><strong>4. Cross-Platform File Search vs `fd` & `rg --files` (`rust-lang/rust`, Linux & macOS)</strong></summary>

| Case | Linux CLI | Linux MCP | Linux `fd` | Linux MCP/`fd` | Linux `rg --files` | macOS CLI | macOS MCP | macOS `fd` | macOS MCP/`fd` | macOS `rg --files` |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| F1 Exact `borrowck_errors.rs` | `3.52` | **`2.04`** | `106.50` | `52.2x` | `n/a` | `6.43` | **`4.00`** | `87.85` | `22.0x` | `n/a` |
| F2 Wildcard `*.rs` (`-n 50`) | `0.78` | **`0.09`** | `0.94` | `10.4x` | `121.79` | `2.22` | **`0.11`** | `3.44` | `30.5x` | `79.94` |
| F3 Wildcard `*.toml` (`-n 50`) | `0.87` | **`0.10`** | `1.02` | `10.3x` | `89.27` | `2.03` | **`0.11`** | `3.22` | `29.6x` | `83.65` |
| F4 Substring `borrowck` | `6.55` | **`4.10`** | `114.76` | `28.0x` | `n/a` | `5.55` | **`3.38`** | `84.68` | `25.1x` | `n/a` |
| F5 `--sort size` | `3.58` | **`2.22`** | `n/a` | `n/a` | `n/a` | `4.77` | **`3.02`** | `n/a` | `n/a` | `n/a` |
| F6 Cursor `@c:50` | `0.81` | **`0.10`** | `n/a` | `n/a` | `n/a` | `1.99` | **`0.13`** | `n/a` | `n/a` | `n/a` |
| F7 Hidden (`--hidden`) | `3.89` | **`2.27`** | `114.40` | `50.4x` | `n/a` | `4.75` | **`3.06`** | `97.92` | `32.0x` | `n/a` |
| F8 Format JSONL | `0.84` | **`0.10`** | `n/a` | `n/a` | `n/a` | `2.20` | **`0.12`** | `n/a` | `n/a` | `n/a` |

</details>

<details>
<summary><strong>5. Full Feature Matrix (`A1–A16`, `rust-lang/rust`, Linux & macOS)</strong></summary>

| Feature | Linux CLI | Linux MCP | Linux tok | macOS CLI | macOS MCP | macOS tok | Baseline (Linux / macOS) | Notes |
|---|---:|---:|---:|---:|---:|---:|---|---|
| A1 `investigate` (`explain`, `-b 1500`) | `6.09` | **`3.47`** | `2,097` | `8.89` | **`6.01`** | `2,097` | `rg`: `425.91 / 570.13 ms` | auto-expanded (`123x / 95x`) |
| A2 `expand e441` (`-b 600`) | `1.03` | **`0.28`** | `639` | `2.80` | **`0.40`** | `640` | full file: `6,314 tok` | stale-checked, `90%` saved |
| A3 `impact MirBorrowckCtxt` | `4.12` | **`3.14`** | `873` | `8.30` | **`4.44`** | `874` | `rg -n`: `425.91 / 570.13 ms` | defs + callers + tests |
| A4 `outline` (`borrow_set.rs`) | `0.74` | **`0.06`** | `548` | `2.75` | **`0.10`** | `548` | full file: `6,314 tok` | `91%` saved |
| A5 `slice --block` | `0.80` | **`0.12`** | `367` | `2.59` | **`0.20`** | `367` | full file: `6,314 tok` | `94%` saved |
| A6 `batch --dedupe` (4 cmds) | `11.40` | **`9.70`** | `1,766` | `15.15` | **`11.49`** | `1,801` | `1x rg`: `425.91 / 570.13 ms` | `6x–7x` faster vs `v1.5.0` |
| A7 `grep --and/--not` | `7.88` | **`6.50`** | `159` | `11.35` | **`7.88`** | `159` | `none` | boolean (`files=2, hits=5`) |
| A8 `grep --group` | `1.06` | **`0.38`** | `537` | `2.90` | **`0.60`** | `361` | `rg -n`: `2,066 / 2,080 tok` | lossless grouping |
| A9 `ctx --symbols` | `9.00` | **`6.89`** | `416` | `13.10` | **`9.83`** | `448` | `none` | `6x–10x` faster vs `v1.5.0` |
| A10 `map --depth 2` | `4.13` | **`1.74`** | `131` | `5.06` | **`2.62`** | `131` | `fd -d 2 -t d`: `4.89 / 11.91 ms` | directory summary |
| A11 `bloat --top 10` | `4.05` | **`2.88`** | `89` | `4.95` | **`2.75`** | `89` | `none` | largest files |
| A12 `dupes` (`rustc_borrowck`) | `0.75` | **`0.08`** | `49` | `2.18` | **`0.15`** | `49` | `none` | exact content hashes |
| A13 `diff --stat` | `0.74` | **`0.08`** | `20` | `2.90` | **`0.20`** | `20` | `git`: `151.79 / 88.22 ms` | `1,897x / 441x` vs `git` |
| A14 `trim` (5,000-line log) | `2.22` | `n/a (stdin)` | `92` | `5.22` | `n/a (stdin)` | `92` | raw log: `35,990 tok` | `99.7%` saved, `3/3` errs |
| A15 `diagnose` (1 frame) | `1.08` | `n/a (stdin)` | `431` | `3.35` | `n/a (stdin)` | `431` | full file: `6,314 tok` | traceback → block |
| A16 `gc --status` | `0.71` | **`0.06`** | `49` | `1.89` | **`0.11`** | `49` | `none` | cache health audit |

</details>

<details>
<summary><strong>6. Polyglot Monorepo (`llvm/llvm-project`, 150k+ files, Linux & macOS)</strong></summary>

| Case | Linux CLI | Linux MCP | Linux Base (CLI / MCP) * | macOS CLI | macOS MCP | macOS Base (CLI / MCP) | Tokens (`vx` vs Base) |
|---|---:|---:|---|---:|---:|---|---|
| M1 `grep PassManager` | `3.19` | **`1.93`** | `rg 1,594.38` (`500x / 826x`) | `5.19` | **`3.44`** | `rg 1,663.50` (`321x / 484x`) | `507–657` vs `~192k` |
| M2 `grep -F llvm::StringRef` | `46.11` | **`9.26`** | `rg 1,559.93` (`33.8x / 168x`) | `7.24` | **`3.71`** | `rg 1,687.58` (`233x / 455x`) | `495–562` vs `~655k` |
| M3 `search *.cpp` (`-n 50`) | `1.03` | **`0.14`** | `fd 1.08` (`1.0x / 7.5x`) | `4.32` | **`0.18`** | `fd 6.57` (`1.5x / 36.7x`) | `428–649` vs `0` |
| M4 `search StringRef.h` | `13.74` | **`12.06`** | `fd 408.96` (`29.8x / 33.9x`) | `13.88` | **`10.92`** | `fd 257.05` (`18.5x / 23.5x`) | `27` vs `21` |
| M5 `investigate PassManager` | `17.50` | **`15.86`** | `rg 1,519.45` (`86.8x / 95.8x`) | `16.97` | **`14.71`** | `rg 1,433.25` (`84.5x / 97.4x`) | `1,972–2,025` vs `~192k` |
| M6 `diff --stat` | `0.92` | **`0.08`** | `git 350.16` (`381x / 4,267x`) | `2.75` | **`0.16`** | `git 222.02` (`80.7x / 1,349x`) | `20` vs `n/a` |

*\* On Linux `53153770500`, `rg` hit a transient `23–45 s` VM disk stall on `M1`/`M2`/`M5` (`outlier n=1`); un-stalled Linux `rg` baselines from `53146501988` are shown. Linux `M2` CLI (`46.11 ms`) also saw transient jitter vs `4.56 ms` CLI / `1.90 ms` MCP in `53150698537`.*

</details>

---

## Methodology & Reproducibility

- **Zero-pipe native harness:** Timed CLI reps route stdout/stderr to `Stdio::null()` for `vx`, `rg`, `fd`, and `git`; MCP rows use a persistent JSON-RPC stdio client with `isError` checks; **`ugrep` drains through a real 64 KB pipe** so it cannot auto-enable `-q`.
- **Standard tooling:** Pinned `hyperfine 1.19.0` (`--warmup 1 --runs 3` in `core`, `w1/r5` in `full`) on canonical `torvalds/linux` headline rows (`L1`/`L4`/`L5`/`L7`).
- **Cache discipline:** Linux Cold #1 executes `drop_caches=3` before both `vx` and `rg`. Unprivileged Darwin cannot drop page cache (disclosed above). Zero synthetic query-result caching.
- **Exact parity:** Both `vx` and baseline hit counts / `-l` file counts are verified on parity rows.
- **Security verification (`v1.6.1`):** `.env`, `.env.*`, `*.env` (except example/sample/template variants), `.ssh/`, `id_rsa`, `client_secret.json`, resolved symlinks (in-tree, out-of-tree, chained, Windows junctions), and in-tree hardlinks (including reverse links) are blocked (`exit 77` on direct reads) across cold scans, live post-warm updates, and reloads on Windows, Linux, and macOS. Full self-verification commands live in [`SECURITY.md`](./SECURITY.md).
- **Run provenance:** Linux `53161343670` (`v1.6.x` core), `53159254892` (`eaa84b8` core), `53153770500` / `53146501988` (1 GB & LLVM); macOS `53162527824` (`v1.6.x` core), `53152689382` (1 GB & LLVM); Windows local hardware (`v1.6.1` quick refresh + full matrix).

---

<sub>© 2026 Dhanesh Singh. All Rights Reserved.</sub>
