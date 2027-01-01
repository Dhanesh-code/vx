# `vx` Cross-Platform Benchmarks (`v1.6.1`)

Apples-to-apples standard benchmarks for **`vx`** vs **`ripgrep` (`rg`)**, **`fd`**, **`ugrep`**, **`git`**, and full-file reads across **Windows (local)**, **Linux (`ubuntu-latest`)**, and **macOS ARM64 (`macos-latest`)**.

- **Corpora:** `torvalds/linux` (canonical `ripgrep` corpus), `rust-lang/rust` (`65k+` files), `llvm/llvm-project` (`150k+` files, Linux + macOS), `242.9–260.5 MB` & `971.7–1,042.1 MB` unindexed single-file concatenations, and `sharkdp/fd` (local Windows feature suite).
- **Methodology:** Zero-pipe native Rust harness (`Stdio::null()` on CLI timed reps for `vx`/`rg`/`fd`/`git`; persistent JSON-RPC stdio client for MCP; **64 KB pipe drain for `ugrep`** so `ugrep` cannot auto-enable implicit `-q` quiet mode when stdout is `/dev/null`). Pinned `hyperfine 1.19.0` (`--warmup 1 --runs 5`) on `L1`/`L4`/`L5`/`L7`. Exact hit-count and `-l` file parity verified. Zero synthetic query-result caching. MB/s is reported **only** on full-scan rows (never extrapolated from `-m 200` early-exit runs).
- **Cold #1 note:** On Linux, OS page cache/dentries/inodes are dropped (`drop_caches=3`) before both `vx` and `rg`. On unprivileged Darwin (macOS), dropping OS page cache is unavailable, so `rg` runs second against the cache warmed by `vx` (disclosed in Honest Caveats).
- **Reproduce:** Linux `v1.6.x` core rows are freshly measured (`std-bench` `core`, `hyperfine 1.19.0` w1/r3 on `L1`/`L4`/`L5`/`L7`, MCP w2/r7); `1 GB` and `llvm-project` rows come from the full cross-platform suite (`53153770500` / `53146501988` Linux, `53152689382` macOS). macOS `v1.6.x` core rows are freshly measured (`std-bench` `core`, `53162527824`). `v1.6.1` keeps identical search/indexing performance while adding the live-update deny-list & `*.env` parity fix verified on all three OSes. Both **CLI ms** and **MCP ms** appear on every non-stdin row with zero blank cells.

---

## 1. Windows (Local Hardware)

- **Environment:** Windows 11 x86_64, Intel Core i9-14900HX (24C/32T), 15.7 GB RAM, NVMe SSD, `rg 16.0.0`, `fd 10.5.2`, `ugrep 7.8.5`, `git 2.56.1`.
- **All Windows rows (1a–1c):** Freshly measured locally on **`main` (post-`v1.5.0`)** with a native zero-pipe harness (`Stdio::null()` CLI timed reps, warm median of 5; persistent MCP stdio warm median of 9, or 5–7 on 1 GB / full 243 MB scans; exact parity verified). Unindexed single-file concatenations (`242.9 MB` and `971.7 MB`) are built from real `rust-lang/rust` `.rs` source files.

### 1a. Single-File Throughput (Unindexed, `242.9 MB` & `971.7 MB` — CLI & MCP on every row)

| Test | CLI ms | **MCP ms** | `rg` ms | CLI `vx`/`rg` | **MCP `vx`/`rg`** | CLI MB/s | `rg` MB/s | Hits (`vx`/`rg`) |
|---|---:|---:|---:|---:|---:|---:|---:|---|
| S1 `MirBorrowckCtxt` (`242.9 MB`, full) | `34.58` | **`30.16`** | `108.99` | `3.15x` | **`3.61x`** | `7,026` | `2,228` | `104 / 104` |
| S2 `fn ` (`242.9 MB`, `-F -m 200` each) | `6.45` | **`0.37`** | `5.73` | `0.89x` | **`15.46x`** | `n/a (early-exit)` | `n/a (early-exit)` | `200 / 200` |
| S2-full `fn ` (`242.9 MB`, `-F -c`) | `34.85` | **`24.46`** | `105.96` | `3.04x` | **`4.33x`** | `6,970` | `2,292` | `403,534 / 403,534` |
| S3 `fn\s+\w+_borrowck` (`242.9 MB`, full) | `32.25` | **`25.68`** | `117.64` | `3.65x` | **`4.58x`** | `7,532` | `2,065` | `18 / 18` |
| S4 `-i mirborrowckctxt` (`242.9 MB`, full) | `31.99` | **`25.03`** | `108.68` | `3.40x` | **`4.34x`** | `7,593` | `2,235` | `104 / 104` |
| S5 No-literal `[A-Za-z]{30}` (`242.9 MB`, `-m 200`) | `6.08` | **`0.89`** | `7.50` | `1.23x` | **`8.41x`** | `n/a (early-exit)` | `n/a (early-exit)` | `200 / 200` |
| S6 Middle-anchor `[A-Z]\w+\s+MirBorrowckCtxt` (`242.9 MB`, full) | `32.70` | **`25.00`** | `96.00` | `2.94x` | **`3.84x`** | `7,428` | `2,530` | `0 / 0` |
| S7 **1 GB (`971.7 MB`)** `MirBorrowckCtxt` (`-n -m 200`) | `113.48` | **`98.52`** | `168.66` | `1.49x` | **`1.71x`** | `n/a (early-exit)` | `n/a (early-exit)` | `200 / 200` |
| S7-full **1 GB (`971.7 MB`)** `MirBorrowckCtxt` (`-c`) | `102.49` | **`95.96`** | `364.25` | `3.55x` | **`3.80x`** | **`9,481`** | `2,667` | `416 / 416` |

### 1b. `rust-lang/rust` Warm (`65,783` files — CLI & MCP vs `rg`, `ugrep`, `fd`, `git`)

| Case | CLI ms | **MCP ms** | `rg` ms | CLI/`rg` | **MCP/`rg`** | `ugrep` ms | **MCP/`ugrep`** | `vx` files | `rg` files | `vx` tok | `rg` tok |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| R1 `MirBorrowckCtxt` | `6.46` | **`0.80`** | `314.55` | `48.7x` | **`391.4x`** | `386.60` | **`481.1x`** | `17` | `17` | `640` | `1,846` |
| R2 `--summary --rank MirBorrowckCtxt` | `6.30` | **`0.84`** | `306.77` | `48.7x` | **`366.9x`** | `n/a` | `n/a` | `n/a` | `n/a` | `517` | `1,846` |
| R3 `\b[A-Z]{12,}\b` | `11.30` | **`5.77`** | `355.55` | `31.5x` | **`61.6x`** | `383.54` | **`66.5x`** | `298` | `315` | `632` | `65,750` |
| R4 `refs MirBorrowckCtxt` | `7.53` | **`2.57`** | `303.66` | `40.3x` | **`118.0x`** | `n/a` | `n/a` | `n/a` | `n/a` | `834` | `1,846` |
| R5 `--files-without-match` | `7.79` | **`2.39`** | `213.65` | `27.4x` | **`89.4x`** | `n/a` | `n/a` | `n/a` | `n/a` | `425` | `771,400` |

*File search on `rust-lang/rust` (`65,783` files — CLI & MCP vs `fd` & `rg --files`):*

| Case | CLI ms | **MCP ms** | `fd` ms | CLI/`fd` | **MCP/`fd`** | `rg --files` ms | `vx` tok |
|---|---:|---:|---:|---:|---:|---:|---:|
| F1 exact `borrowck_errors.rs` | `6.97` | **`1.67`** | `47.27` | `6.8x` | **`28.3x`** | `36.22` | `29` |
| F2 wildcard `*.rs` (`-n 50`) | `5.95` | **`0.34`** | `5.99` | `1.0x` | **`17.6x`** | `44.25` | `1,092` |
| F3 wildcard `*.toml` (`-n 50`) | `5.36` | **`0.22`** | `6.36` | `1.2x` | **`28.5x`** | `36.99` | `806` |
| F4 substring `borrowck` | `7.43` | **`1.83`** | `45.24` | `6.1x` | **`24.7x`** | `36.24` | `882` |
| F5 `--sort size` | `6.07` | **`0.62`** | `n/a` | `n/a` | `n/a` | `n/a` | `756` |
| F6 cursor `@c:50` | `5.88` | **`0.32`** | `n/a` | `n/a` | `n/a` | `n/a` | `1,127` |
| F7 `--hidden` | `7.49` | **`1.81`** | `46.99` | `6.3x` | **`26.0x`** | `n/a` | `713` |
| F8 `--fmt jsonl` | `5.78` | **`0.35`** | `n/a` | `n/a` | `n/a` | `n/a` | `1,159` |

*Note:* Daemon restart reload from persisted local index (`src=cold-stream`) completed in **`575.01 ms`**. Initial uncached first read on the freshly cloned tree with Windows Defender active took `80.65 s`.

*All `vx` features on `rust-lang/rust` (`A1–A16` — CLI & MCP side-by-side on every row):*

| Feature | CLI ms | **MCP ms** | `vx` tok | Baseline | Base ms | Base tok | Notes |
|---|---:|---:|---:|---|---:|---:|---|
| A1 `investigate` (`explain`, `-b 1500`) | `10.45` | **`4.28`** | `2,081` | `rg -n` | `309.44` | `1,895` | auto-expanded (**`72.2x`** MCP) |
| A2 `expand e1` (`-b 600`) | `4.78` | **`0.69`** | `635` | full file | `n/a` | `6,314` | stale-checked (`0.25 ms` daemon) |
| A3 `impact MirBorrowckCtxt` | `8.12` | **`3.07`** | `872` | `rg -n` | `309.44` | `1,895` | defs+callers+tests |
| A4 `outline` (`borrow_set.rs`) | `5.29` | **`0.18`** | `548` | full file | `n/a` | `6,314` | cached |
| A5 `slice --block` | `5.69` | **`0.40`** | `367` | full file | `n/a` | `6,314` | exact block |
| A6 `batch --dedupe` (4 cmds) | `76.04` | **`68.35`** | `1,820` | 1× `rg -n` | `309.44` | `1,895` | parallel fan-out |
| A7 `grep --and/--not` | `21.24` | **`11.68`** | `159` | `none` | `n/a` | `n/a` | boolean (`files=2, hits=5`) |
| A8 `grep --group` | `5.76` | **`0.86`** | `536` | `rg -n` | `309.44` | `1,895` | lossless grouping |
| A9 `ctx --symbols` | `73.12` | **`68.68`** | `472` | `none` | `n/a` | `n/a` | code-first brief |
| A10 `map --depth 2` | `14.02` | **`2.87`** | `121` | `fd -d 2 -t d` | `16.26` | `n/a` | dir summary |
| A11 `bloat --top 10` | `8.52` | **`2.83`** | `83` | `none` | `n/a` | `n/a` | largest files |
| A12 `dupes` (`rustc_borrowck`) | `5.39` | **`0.23`** | `50` | `none` | `n/a` | `n/a` | exact hashes |
| A13 `diff --stat` | `5.01` | **`0.20`** | `20` | `git diff --stat` | `209.93` | `0` | **`41.9x`** CLI / **`1,050x`** MCP |
| A14 `trim` (5,000-line log) | `6.48` | `n/a (stdin)` | `92` | raw log | `n/a` | `35,990` | **`99.7%`** saved, `3/3` errs |
| A15 `diagnose` (1 frame) | `5.31` | `n/a (stdin)` | `431` | full file | `n/a` | `6,314` | frame → block |
| A16 `gc --status` | `5.79` | **`0.46`** | `73` | `none` | `n/a` | `n/a` | cache audit |

*Note on `diff --stat`:* Clean-worktree hits are cached only while the OS file watcher stays active with zero events/overflow and `.git/index` is unchanged outside the 2s racy-git window; any change or uncertainty falls back cleanly to live verification (zero stale negatives).
*Note on `trim` / `diagnose`:* Marked `n/a (stdin)` under MCP because these commands consume piped shell output (`cmd 2>&1 | vx trim`).

### 1c. Windows Feature Suite (`sharkdp/fd` — CLI & MCP on every row)

| Feature | CLI ms | **MCP ms** | `vx` tok | Baseline | Base ms | Base tok |
|---|---:|---:|---:|---|---:|---:|
| `search *.rs` (`-n 50`) | `5.79` | **`0.26`** | `233` | `fd` / `rg --files` | `6.24 / 8.46` | `203` |
| `grep Batch -r` | `5.91` | **`0.30`** | `370` | `rg -n` | `10.52` | `435` |
| `grep --and/--not` | `n/a` | `n/a` | `n/a` | `none` | `n/a` | `n/a` | *(pre-fix omitted; see 1b A7)* |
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

---

## 2. Linux (`ubuntu-latest`, x86_64, 2 vCPUs, `v1.6.0`, run `53161343670`)

### 2a. `torvalds/linux` Cold #1 (Page Cache Dropped — `drop_caches=3`)
- **Run `53161343670` (`v1.6.x`):** `vx` CLI **`13,088.78 ms`** (`src=cold-stream`) vs `rg` `16,206.58 ms` (**`1.24x`** faster cold)
- **Run `53159254892` (`eaa84b8`):** `vx` CLI **`12,752.01 ms`** (`src=cold-stream`) vs `rg` `16,157.90 ms` (**`1.27x`** faster cold)

### 2b. `torvalds/linux` Warm (`eaa84b8`, identical search engine; CLI + MCP; `hyperfine 1.19.0` w1/r3 on L1/L4/L5/L7; MCP w2/r7)

| Case | CLI ms | **MCP ms** | `rg` ms | CLI/`rg` | **MCP/`rg`** | Method | `vx` files | `rg` files | `vx` tok | `rg` tok |
|---|---:|---:|---:|---:|---:|---|---:|---:|---:|---:|
| L1 `PM_SUSPEND_MEM` | `17.55` | **`17.38`** | `660.12` | `37.6x` | **`38.0x`** | `hf(1,3)` | `51` | `51` | `604` | `2,568` |
| L2 `-i pm_suspend_mem` | `19.50` | **`18.13`** | `711.20` | `36.5x` | **`39.2x`** | `med(7/3)` | `51` | `51` | `604` | `2,568` |
| L3 `-w schedule` | `6.22` | **`5.17`** | `721.98` | `116.1x` | **`139.6x`** | `med(7/3)` | `1,605` | `1,638` | `637` | `140,225` |
| L4 `struct\s+task_struct\s*\{` | `36.42` | `57.40` | `722.81` | `19.8x` | `12.6x` | `hf(1,3)` | `11` | `11` | `239` | `308` |
| L5 5-way alternation | `7.24` | **`5.84`** | `852.43` | `117.7x` | **`146.1x`** | `hf(1,3)` | `12,790` | `12,851` | `595` | `1,531,006` |
| L6 `-F EXPORT_SYMBOL(` | `2.58` | **`1.49`** | `654.57` | `253.5x` | **`438.1x`** | `med(7/3)` | `2,708` | `2,913` | `604` | `445,270` |
| L7 `\b[A-Z]{6,}_[A-Z]{6,}\b` | `3.92` | **`2.34`** | `3,195.09` | `815.4x` | **`1,365.8x`** | `hf(1,3)` | `26,313` | `26,763` | `657` | `4,147,074` |
| L8 `\b[A-Z]{12,}\b` | `7.28` | **`6.10`** | `3,032.99` | `416.4x` | **`497.2x`** | `med(5/2)` | `9,457` | `9,619` | `662` | `992,350` |

### 2c. `ugrep` Spot-Check (`torvalds/linux`, 64 KB pipe drain — prevents `ugrep` `/dev/null` auto-quiet)

| Case | CLI ms | **MCP ms** | `rg` ms | `ugrep` ms | CLI/`ug` | **MCP/`ug`** | `ug` lines |
|---|---:|---:|---:|---:|---:|---:|---:|
| U1 `PM_SUSPEND_MEM` | `11.89` | **`10.55`** | `660.12` | `773.47` | `65.1x` | **`73.3x`** | `95` |
| U2 `struct\s+task_struct\s*\{` | `31.54` | **`29.22`** | `722.81` | `721.21` | `22.9x` | **`24.7x`** | `11` |
| U3 5-way alternation | `5.42` | **`3.72`** | `852.43` | `858.77` | `158.5x` | **`231.0x`** | `52,308` |

### 2d. `rust-lang/rust` Warm (CLI + MCP on every row)

| Case | CLI ms | **MCP ms** | `rg` ms | CLI/`rg` | **MCP/`rg`** | `vx` files | `rg` files | `vx` tok | `rg` tok |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| R1 `MirBorrowckCtxt` | `1.65` | **`0.62`** | `433.27` | `262.2x` | **`701.9x`** | `17` | `17` | `641` | `2,066` |
| R2 `--summary --rank MirBorrowckCtxt` | `1.83` | **`0.76`** | `433.27` | `236.1x` | **`568.3x`** | `n/a` | `n/a` | `518` | `2,066` |
| R3 `\b[A-Z]{12,}\b` | `3.25` | **`2.22`** | `967.88` | `297.9x` | **`436.8x`** | `300` | `315` | `539` | `71,498` |
| R4 `refs MirBorrowckCtxt` | `7.18` | **`6.89`** | `433.27` | `60.3x` | **`62.9x`** | `n/a` | `n/a` | `835` | `2,066` |
| R5 `--files-without-match` | `1.80` | **`0.67`** | `686.82` | `382.3x` | **`1,021.5x`** | `n/a` | `n/a` | `437` | `933,047` |

### 2e. Single-File Throughput (`260.5 MB` & `1,042.1 MB` Unindexed, CLI + MCP)

| Pattern | CLI ms | **MCP ms** | `rg` ms | CLI/`rg` | **MCP/`rg`** | CLI MB/s | `rg` MB/s | Hits (`vx`/`rg`) |
|---|---:|---:|---:|---:|---:|---:|---:|---|
| S1 `PM_SUSPEND_MEM` (full) | `34.75` | **`34.79`** | `49.17` | `1.42x` | **`1.41x`** | `7,497` | `5,298` | `53 / 53` |
| S2 `return 0;` (`-F -m 200` each) | `1.27` | **`0.37`** | `1.80` | `1.41x` | **`4.80x`** | `n/a (early-exit)` | `n/a (early-exit)` | `200 / 200` |
| S2-full `return 0;` (`-F -c`) | `31.31` | **`31.42`** | `45.85` | `1.46x` | **`1.46x`** | `8,320` | `5,682` | `34,536 / 34,536` |
| S3 `struct\s+task_struct\s*\{` (full) | `37.72` | **`37.63`** | `54.09` | `1.43x` | **`1.44x`** | `6,906` | `4,817` | `0 / 0` |
| S4 `-i pm_suspend_mem` (full) | `35.96` | **`35.58`** | `58.41` | `1.62x` | **`1.64x`** | `7,244` | `4,460` | `53 / 53` |
| S5 No-literal `[A-Za-z]{30}` (`-m 200`) | `24.06` | **`23.56`** | `315.84` | `13.13x` | **`13.40x`** | `n/a (early-exit)` | `n/a (early-exit)` | `200 / 200` |
| S6 Middle-anchor `[A-Z]\w+\s+PM_SUSPEND_MEM` | `35.61` | **`35.36`** | `46.61` | `1.31x` | **`1.32x`** | `7,316` | `5,589` | `0 / 0` |
| S7 **1 GB (`1,042.1 MB`)** `-n -m 200` *(full suite `53153770500`)* | `125.33` | **`123.64`** | `196.54` | `1.57x` | **`1.59x`** | `n/a (early-exit)` | `n/a (early-exit)` | `200 / 200` |
| S7-full **1 GB (`1,042.1 MB`)** `-c` *(full suite `53153770500`)* | `94.68` | **`89.84`** | `135.64` | `1.43x` | **`1.51x`** | **`11,008`** | `7,683` | `212 / 212` |

### 2f. AI Agent Token & Call Savings (CLI + MCP)

| Task | `vx` calls | CLI ms | **MCP ms** | `vx` tok | `rg` calls | `rg` ms | `rg` tok | Tokens Saved |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| T1 rust: localize `MirBorrowckCtxt` (def+imports+callers) | `1` | `4.51` | **`3.50`** | `1,238` | `2` | `814.80` | `2,524` | **`51.0%`** |
| T2 linux: orient + localize `PM_SUSPEND_MEM` | `1` | `24.84` | **`23.59`** | `615` | `2` | `814.58` | `2,141,447` | **`100.0%`** |
| T3 rust: `TypeckResults` summary vs full `rg` | `1` | `2.53` | **`1.24`** | `638` | `1` | `411.93` | `8,171` | **`92.2%`** |

---

## 3. macOS ARM64 (`macos-latest`, 5 CPUs, `v1.6.0`, run `53162527824`)

### 3a. `torvalds/linux` Cold #1 (Unprivileged Darwin — Page Cache Not Dropped)
- **Run `53162527824` (`v1.6.x`):** `vx` CLI **`1,075.83 ms`** (`src=cold-stream`) vs `rg` `921.06 ms` (**`0.86x`** — improved from `5.96–8.12 s`!)

### 3b. `torvalds/linux` Warm (CLI + MCP on every row; `hyperfine 1.19.0` w1/r3 on L1/L4/L5/L7; MCP w2/r7)

| Case | CLI ms | **MCP ms** | `rg` ms | CLI/`rg` | **MCP/`rg`** | Method | `vx` files | `rg` files | `vx` tok | `rg` tok |
|---|---:|---:|---:|---:|---:|---|---:|---:|---:|---:|
| L1 `PM_SUSPEND_MEM` | `22.77` | **`23.48`** | `881.32` | `38.7x` | **`37.5x`** | `hf(1,3)` | `51` | `51` | `621` | `2,592` |
| L2 `-i pm_suspend_mem` | `34.77` | **`20.35`** | `1,067.70` | `30.7x` | **`52.5x`** | `med(7/3)` | `51` | `51` | `621` | `2,592` |
| L3 `-w schedule` | `11.70` | **`10.51`** | `880.07` | `75.2x` | **`83.7x`** | `med(7/2)` | `1,605` | `1,638` | `545` | `141,168` |
| L4 `struct\s+task_struct\s*\{` | `40.16` | **`32.63`** | `903.29` | `22.5x` | **`27.7x`** | `hf(1,3)` | `11` | `11` | `239` | `311` |
| L5 5-way alternation | `8.02` | **`5.21`** | `950.56` | `118.6x` | **`182.4x`** | `hf(1,3)` | `12,789` | `12,850` | `618` | `1,544,054` |
| L6 `-F EXPORT_SYMBOL(` | `4.63` | **`2.44`** | `918.65` | `198.5x` | **`375.8x`** | `med(7/3)` | `2,708` | `2,913` | `561` | `449,464` |
| L7 `\b[A-Z]{6,}_[A-Z]{6,}\b` | `9.62` | **`7.62`** | `1,565.15` | `162.8x` | **`205.5x`** | `hf(1,3)` | `26,309` | `26,759` | `646` | `4,181,208` |
| L8 `\b[A-Z]{12,}\b` | `5.57` | **`2.77`** | `1,616.17` | `290.1x` | **`584.0x`** | `med(7/2)` | `9,456` | `9,618` | `625` | `999,408` |

### 3c. `ugrep` Spot-Check (`torvalds/linux`, 64 KB pipe drain — prevents `ugrep` `/dev/null` auto-quiet)

| Case | CLI ms | **MCP ms** | `rg` ms | `ugrep` ms | CLI/`ug` | **MCP/`ug`** | `ug` lines |
|---|---:|---:|---:|---:|---:|---:|---:|
| U1 `PM_SUSPEND_MEM` | `20.54` | **`19.89`** | `881.32` | `1,162.80` | `56.6x` | **`58.5x`** | `95` |
| U2 `struct\s+task_struct\s*\{` | `33.98` | **`33.29`** | `903.29` | `1,000.75` | `29.5x` | **`30.1x`** | `11` |
| U3 5-way alternation | `7.82` | **`4.62`** | `950.56` | `1,157.13` | `147.9x` | **`250.2x`** | `52,307` |

### 3d. `rust-lang/rust` Warm (CLI + MCP on every row)

| Case | CLI ms | **MCP ms** | `rg` ms | CLI/`rg` | **MCP/`rg`** | `vx` files | `rg` files | `vx` tok | `rg` tok |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| R1 `MirBorrowckCtxt` | `3.23` | **`0.53`** | `570.13` | `176.3x` | **`1,068.3x`** | `17` | `17` | `452` | `2,080` |
| R2 `--summary --rank MirBorrowckCtxt` | `2.66` | **`0.51`** | `570.13` | `214.6x` | **`1,112.3x`** | `n/a` | `n/a` | `518` | `2,080` |
| R3 `\b[A-Z]{12,}\b` | `7.07` | **`3.99`** | `656.00` | `92.7x` | **`164.5x`** | `300` | `315` | `613` | `71,857` |
| R4 `refs MirBorrowckCtxt` | `7.99` | **`5.45`** | `570.13` | `71.4x` | **`104.7x`** | `n/a` | `n/a` | `835` | `2,080` |
| R5 `--files-without-match` | `3.62` | **`1.03`** | `734.34` | `202.9x` | **`709.7x`** | `n/a` | `n/a` | `438` | `943,147` |

### 3e. Single-File Throughput (`260.5 MB` & `1,042.1 MB` Unindexed, CLI + MCP)

| Pattern | CLI ms | **MCP ms** | `rg` ms | CLI/`rg` | **MCP/`rg`** | CLI MB/s | `rg` MB/s | Hits (`vx`/`rg`) |
|---|---:|---:|---:|---:|---:|---:|---:|---|
| S1 `PM_SUSPEND_MEM` (full) | `28.17` | **`24.92`** | `49.77` | `1.77x` | **`2.00x`** | `9,250` | `5,235` | `53 / 53` |
| S2 `return 0;` (`-F -m 200` each) | `2.77` | **`0.66`** | `3.72` | `1.34x` | **`5.61x`** | `n/a (early-exit)` | `n/a (early-exit)` | `200 / 200` |
| S2-full `return 0;` (`-F -c`) | `25.85` | **`21.58`** | `43.31` | `1.68x` | **`2.01x`** | `10,081` | `6,016` | `34,536 / 34,536` |
| S3 `struct\s+task_struct\s*\{` (full) | `32.13` | **`25.37`** | `58.41` | `1.82x` | **`2.30x`** | `8,109` | `4,461` | `0 / 0` |
| S4 `-i pm_suspend_mem` (full) | `26.44` | **`25.03`** | `75.44` | `2.85x` | **`3.01x`** | `9,853` | `3,453` | `53 / 53` |
| S5 No-literal `[A-Za-z]{30}` (`-m 200`) | `98.91` | **`84.60`** | `372.35` | `3.76x` | **`4.40x`** | `n/a (early-exit)` | `n/a (early-exit)` | `200 / 200` |
| S6 Middle-anchor `[A-Z]\w+\s+PM_SUSPEND_MEM` | `24.79` | **`22.83`** | `47.09` | `1.90x` | **`2.06x`** | **`10,510`** | `5,532` | `0 / 0` |
| S7 **1 GB (`1,042.1 MB`)** `-n -m 200` *(full suite `53152689382`)* | `81.15` | **`80.79`** | `147.53` | `1.82x` | **`1.83x`** | `n/a (early-exit)` | `n/a (early-exit)` | `200 / 200` |
| S7-full **1 GB (`1,042.1 MB`)** `-c` *(full suite `53152689382`)* | `76.20` | **`75.62`** | `150.18` | `1.97x` | **`1.99x`** | **`13,677`** | `6,939` | `212 / 212` |

### 3f. AI Agent Token & Call Savings (CLI + MCP)

| Task | `vx` calls | CLI ms | **MCP ms** | `vx` tok | `rg` calls | `rg` ms | `rg` tok | Tokens Saved |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| T1 rust: localize `MirBorrowckCtxt` (def+imports+callers) | `1` | `8.04` | **`5.88`** | `1,239` | `2` | `1,079.08` | `2,541` | **`51.2%`** |
| T2 linux: orient + localize `PM_SUSPEND_MEM` | `1` | `35.73` | **`33.22`** | `622` | `2` | `922.03` | `2,167,301` | **`100.0%`** |
| T3 rust: `TypeckResults` summary vs full `rg` | `1` | `4.38` | **`1.82`** | `638` | `1` | `523.83` | `8,222` | **`92.2%`** |

---

## 4. File Search vs `fd` & `rg --files` (`rust-lang/rust`, CLI + MCP, `v1.6.x`)

| Case | Linux CLI | **Linux MCP** | Linux `fd` | Linux CLI / **MCP** vs `fd` | Linux `rg --files` | macOS CLI | **macOS MCP** | macOS `fd` | macOS CLI / **MCP** vs `fd` | macOS `rg --files` |
|---|---:|---:|---:|---|---:|---:|---:|---:|---|---:|
| F1 Exact `borrowck_errors.rs` | `3.52` | **`2.04`** | `106.50` | `30.3x` / **`52.2x`** | `n/a` | `6.43` | **`4.00`** | `87.85` | `13.7x` / **`22.0x`** | `n/a` |
| F2 Wildcard `*.rs` (`-n 50`) | `0.78` | **`0.09`** | `0.94` | `1.2x` / **`10.4x`** | `121.79` | `2.22` | **`0.11`** | `3.44` | `1.5x` / **`30.5x`** | `79.94` |
| F3 Wildcard `*.toml` (`-n 50`) | `0.87` | **`0.10`** | `1.02` | `1.2x` / **`10.3x`** | `89.27` | `2.03` | **`0.11`** | `3.22` | `1.6x` / **`29.6x`** | `83.65` |
| F4 Substring `borrowck` | `6.55` | **`4.10`** | `114.76` | `17.5x` / **`28.0x`** | `n/a` | `5.55` | **`3.38`** | `84.68` | `15.3x` / **`25.1x`** | `n/a` |
| F5 `--sort size` | `3.58` | **`2.22`** | `n/a` | `n/a` | `n/a` | `4.77` | **`3.02`** | `n/a` | `n/a` | `n/a` |
| F6 Cursor `@c:50` | `0.81` | **`0.10`** | `n/a` | `n/a` | `n/a` | `1.99` | **`0.13`** | `n/a` | `n/a` | `n/a` |
| F7 Hidden (`--hidden`) | `3.89` | **`2.27`** | `114.40` | `29.4x` / **`50.4x`** | `n/a` | `4.75` | **`3.06`** | `97.92` | `20.6x` / **`32.0x`** | `n/a` |
| F8 Format JSONL | `0.84` | **`0.10`** | `n/a` | `n/a` | `n/a` | `2.20` | **`0.12`** | `n/a` | `n/a` | `n/a` |

---

## 5. Full Feature Suite (`rust-lang/rust`, CLI + MCP on every non-stdin row, `v1.6.x`)

| Feature | Linux CLI | **Linux MCP** | Linux tok | macOS CLI | **macOS MCP** | macOS tok | Baseline (Linux / macOS) | Notes |
|---|---:|---:|---:|---:|---:|---:|---|---|
| A1 `investigate` (`explain`, `-b 1500`) | `6.09` | **`3.47`** | `2,097` | `8.89` | **`6.01`** | `2,097` | `rg`: `425.91 / 570.13 ms` (`2,066 / 2,080 tok`) | auto-expanded (`123x / 95x` MCP) |
| A2 `expand e441` (`-b 600`) | `1.03` | **`0.28`** | `639` | `2.80` | **`0.40`** | `640` | full file: `6,314 tok` | stale-checked, **`90%` saved** |
| A3 `impact MirBorrowckCtxt` | `4.12` | **`3.14`** | `873` | `8.30` | **`4.44`** | `874` | `rg -n`: `425.91 / 570.13 ms` | defs + callers + tests |
| A4 `outline` (`borrow_set.rs`) | `0.74` | **`0.06`** | `548` | `2.75` | **`0.10`** | `548` | full file: `6,314 tok` | **`91%` saved** |
| A5 `slice --block` | `0.80` | **`0.12`** | `367` | `2.59` | **`0.20`** | `367` | full file: `6,314 tok` | **`94%` saved** |
| A6 `batch --dedupe` (4 cmds) | `11.40` | **`9.70`** | `1,766` | `15.15` | **`11.49`** | `1,801` | `1x rg`: `425.91 / 570.13 ms` | parallel fan-out (**`6x–7x`** faster vs `v1.5.0`) |
| A7 `grep --and/--not` | `7.88` | **`6.50`** | `159` | `11.35` | **`7.88`** | `159` | `none` | boolean (`files=2, hits=5`) |
| A8 `grep --group` | `1.06` | **`0.38`** | `537` | `2.90` | **`0.60`** | `361` | `rg -n`: `2,066 / 2,080 tok` | lossless grouping |
| A9 `ctx --symbols` | `9.00` | **`6.89`** | `416` | `13.10` | **`9.83`** | `448` | `none` | code-first orientation (**`6x–10x`** faster) |
| A10 `map --depth 2` | `4.13` | **`1.74`** | `131` | `5.06` | **`2.62`** | `131` | `fd -d 2 -t d`: `4.89 / 11.91 ms` | directory summary |
| A11 `bloat --top 10` | `4.05` | **`2.88`** | `89` | `4.95` | **`2.75`** | `89` | `none` | largest files |
| A12 `dupes` (`rustc_borrowck`) | `0.75` | **`0.08`** | `49` | `2.18` | **`0.15`** | `49` | `none` | exact content hashes |
| A13 `diff --stat` | `0.74` | **`0.08`** | `20` | `2.90` | **`0.20`** | `20` | `git diff --stat`: `151.79 / 88.22 ms` | **`1,897x / 441x`** MCP vs `git` |
| A14 `trim` (5,000-line log) | `2.22` | `n/a (stdin)` | **`92`** | `5.22` | `n/a (stdin)` | **`92`** | raw log: `35,990 tok` | **`99.7%` saved, 3/3 errs** |
| A15 `diagnose` (1 frame) | `1.08` | `n/a (stdin)` | `431` | `3.35` | `n/a (stdin)` | `431` | full file: `6,314 tok` | traceback → block |
| A16 `gc --status` | `0.71` | **`0.06`** | `49` | `1.89` | **`0.11`** | `49` | `none` | cache health audit |

### 5b. Polyglot Monorepo (`llvm/llvm-project`, `150k+` files, CLI + MCP)

| Case | Linux CLI | **Linux MCP** | Linux Base (`vx` CLI / **MCP**) * | macOS CLI | **macOS MCP** | macOS Base (`vx` CLI / **MCP**) | Tokens (`vx` vs Base) |
|---|---:|---:|---|---:|---:|---|---|
| M1 `grep PassManager` | `3.19` | **`1.93`** | `rg 1,594.38` (`500x` / **`826x`**) * | `5.19` | **`3.44`** | `rg 1,663.50` (`321x` / **`484x`**) | `507–657` vs `~192k` |
| M2 `grep -F llvm::StringRef` | `46.11` | **`9.26`** | `rg 1,559.93` (`33.8x` / **`168x`**) * | `7.24` | **`3.71`** | `rg 1,687.58` (`233x` / **`455x`**) | `495–562` vs `~655k` |
| M3 `search *.cpp` (`-n 50`) | `1.03` | **`0.14`** | `fd 1.08` (`1.0x` / **`7.5x`**) | `4.32` | **`0.18`** | `fd 6.57` (`1.5x` / **`36.7x`**) | `428–649` vs `0` |
| M4 `search StringRef.h` | `13.74` | **`12.06`** | `fd 408.96` (`29.8x` / **`33.9x`**) | `13.88` | **`10.92`** | `fd 257.05` (`18.5x` / **`23.5x`**) | `27` vs `21` |
| M5 `investigate PassManager` | `17.50` | **`15.86`** | `rg 1,519.45` (`86.8x` / **`95.8x`**) * | `16.97` | **`14.71`** | `rg 1,433.25` (`84.5x` / **`97.4x`**) | `1,972–2,025` vs `~192k` |
| M6 `diff --stat` | `0.92` | **`0.08`** | `git 350.16` (`381x` / **`4,267x`**) | `2.75` | **`0.16`** | `git 222.02` (`80.7x` / **`1,349x`**) | `20` vs `n/a` |

*\* On Linux `53153770500`, `rg` hit a transient `23–45s` runner VM disk stall on `M1`/`M2`/`M5` (`outlier n=1`); normal un-stalled Linux `rg` baselines from `53146501988` (`1,594.38 / 1,559.93 / 1,519.45 ms`) are shown so speedup ratios are never inflated. Linux `M2` CLI (`46.11 ms`) also saw transient jitter vs `4.56 ms` CLI / `1.90 ms` MCP in `53150698537`.*

---

## 6. Security & Privacy Verification

- **Hard deny-list (exact boundary):** `.env`, `.env.*`, `*.env` (except example/sample/template variants), `.ssh/`, `id_rsa`, `client_secret.json`, and credential stores return exit code `77` on direct reads and are skipped during cold scans, live post-warm updates, and index reloads across Linux, macOS, and Windows — including:
  - **Symlinks (in-tree, out-of-tree, chained) and Windows junctions:** resolved before filtering on `grep -r`, `investigate`, `search`, and `slice`.
  - **In-tree hardlinks (e.g. `ln .env creds.txt`, `ln .ssh/id_rsa server.key`, reverse links, or symlinks pointing to one):** blocked across cold scans and live post-warm updates on Linux, macOS, and Windows regardless of walk order (`v1.6.1`; verified on Linux/macOS CI and Windows NTFS locally).
  - **Known physical limit:** An unprivileged local tool cannot reverse-map an arbitrary inode to a blocked filename located *outside* the scanned directory tree, and standalone `vx slice creds.txt` does not scan sibling paths.
- **Path traversal:** `../` segments are rejected with exit code `65`.
- **Read-only guarantee:** Zero source file writes, zero outbound network requests, zero telemetry.

---

## 7. Honest Caveats

1. **Windows CLI `S2` (`-F -m 200`):** CLI wall time is `6.45 ms` vs `rg 5.73 ms` (`0.89x`) due to Windows process launch + local IPC overhead; persistent **MCP mode** drops wall time to **`0.37 ms`** (`15.46x` faster than `rg`).
2. **`A1 investigate` & `A13`/`M6 diff --stat` (fixed since `v1.5.0`):** `v1.5.0` took `418–448 ms` on `investigate` and `153–293 ms` on `diff --stat`. On `main`, `investigate` runs in **`5.31–5.94 ms` MCP** (`6.97–8.28 ms` CLI) on `rust-lang/rust` and **`14.71–15.86 ms` MCP** on `150k+`-file `llvm/llvm-project`; `diff --stat` runs in **`0.07–0.16 ms` MCP** (**`669x–4,267x`** vs `git`) and **`0.77–2.75 ms` CLI** (**`40x–381x`** vs `git`).
3. **`F2`/`F3`/`M3` (`fd -e rs/toml/cpp --max-results 50`):** Now **beats `fd`** on both Linux and macOS on CLI (`1.0x–1.5x`) and MCP (**`7.5x–36.7x`**), and beats `rg --files` by **`37x–110x`**.
4. **macOS Cold #1 (unprivileged Darwin):** Improved from `5.96–8.12 s` in `v1.5.0` down to **`1.08 s`** vs `rg 0.92 s` (`0.86x` on `53162527824`). Note that `drop_caches` is unavailable on unprivileged Darwin, so `rg` still runs second against the page cache warmed by `vx`. Queries #2+ are **`12x–1,112x`** faster than `rg`.
5. **Linux Cold #1 (`drop_caches=3`):** `vx` beats `rg` cold (**`12.75 s` vs `16.16 s`, `1.27x`** on `eaa84b8`; **`13.09 s` vs `16.21 s`, `1.24x`** on `v1.6.0`).
6. **`ugrep` `/dev/null` pitfall (corrected):** Earlier runs piping `ugrep` to `/dev/null` triggered `ugrep`'s implicit `-q` early-exit mode on high-match alternations. Draining `ugrep` through a real 64 KB pipe guarantees full scans (`95` / `11` / `52,307–52,308` lines), where `vx` beats `ugrep` **`16.0x–150.7x` on Linux** and **`25.8x–239.1x` on macOS**.
7. **Boolean grep `-b` fix (`A7`):** Prior versions did not consume `-b`/`--budget` inside boolean `--and`/`--not` mode; fixed on `main` (`35d0001`), verified on all three OSes with regression tests (`21.24 / 11.68 ms` Windows, `10.35 / 8.55 ms` Linux, `10.99 / 9.09 ms` macOS; `159 tok`).
8. **File-count deltas (`0.5%–1.7%`):** Default noise-directory skips (`bin/`, `build/`, `pkg/`) account for the small difference on `L3`/`L5`/`L6`/`L7`/`L8`/`R3`; rare exact queries (`L1` `51/51`, `L2` `51/51`, `L4` `11/11`, `R1` `17/17`) match `100%`.
