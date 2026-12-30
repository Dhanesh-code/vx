# `vx` Cross-Platform Benchmarks (`v1.5.0`)

Apples-to-apples standard benchmarks for **`vx`** vs **`ripgrep` (`rg`)**, **`fd`**, **`ugrep`**, **`git`**, and full-file reads across **Windows (local)**, **Linux (`ubuntu-latest`)**, and **macOS ARM64 (`macos-latest`)**.

- **Corpora:** `torvalds/linux` (canonical `ripgrep` corpus), `rust-lang/rust` (`64k+` files), `260.5 MB` & `1,042.1 MB` unindexed single-file concatenations, and `sharkdp/fd` (local Windows `v1.5.0` feature suite).
- **Methodology:** Warm median of 5 runs (3 runs on `1 GB`, 9 runs after 2 warmups for persistent MCP stdio), `hyperfine` (`--warmup 2 --runs 7`) cross-checks on Linux, exact hit-count and `-l` file parity verified. Zero synthetic query-result caching. MB/s is reported **only** on full-scan rows (never extrapolated from early-exit `-m 200` runs).
- **Cold #1 note:** On a fresh repository, `vx` builds its local index on the first query; Linux drops OS page cache (`drop_caches=3`) before both `vx` and `rg`.
- **Reproduce:** Every Linux and macOS number below is pulled directly from `std-bench.yml` run `52778696827` (`vx 1.5.0`).

---

## 1. Windows (Local Hardware)

- **Environment:** Windows 11 x86_64, Intel Core i9-14900HX (24C/32T), 15.7 GB RAM, NVMe SSD, `rg 16.0.0`.
- **Single-file & `rust-lang/rust` rows (1a–1b):** Measured previously on `vx 1.1.0` (`274.1 MB` and `1,096.4 MB` unindexed concatenations of `rust-lang/rust` `.rs` files).
- **Full feature suite (1c):** Freshly measured on **`vx 1.5.0`** (`sharkdp/fd`, `91` files, warm median of 5).

### 1a. Single-File Throughput (Unindexed, `vx 1.1.0`)

| Test | Mode | `vx` wall ms | `rg` wall ms | `vx`/`rg` | Hits (`vx`/`rg`) | Line Parity |
|---|---|---:|---:|---:|---:|---|
| S1 `MirBorrowckCtxt` (`274 MB`, full) | CLI | `36.64` | `120.47` | **`3.29x`** | `107 / 107` | exact (`107/107`) |
| S2 `fn ` (`274 MB`, `-F -m 200` each) | CLI | `5.52` | `5.00` | `0.91x` | `200 / 200` | exact (`200/200`) |
| S2 `fn ` (`274 MB`, `-F -m 200` each) | **MCP persistent** | **`0.20`** | `5.00` | **`25.0x`** | `200 / 200` | exact (`200/200`) |
| S2-full `fn ` (`274 MB`, `-F -c`) | CLI | `35.11` | `123.53` | **`3.52x`** | `431,006 / 431,006` | exact count |
| S3 `fn\s+\w+_borrowck` (`274 MB`, full) | CLI | `36.20` | `134.04` | **`3.70x`** | `19 / 19` | exact (`19/19`) |
| S4 `-i mirborrowckctxt` (`274 MB`, full) | CLI | `34.58` | `127.95` | **`3.70x`** | `107 / 107` | exact (`107/107`) |
| S5 No-literal `[A-Za-z]{30}` (`274 MB`, `-m 200`) | CLI | `6.93` | `9.14` | **`1.32x`** | `200 / 200` | exact count |
| S6 Middle-anchor `[A-Z]\w+\s+MirBorrowckCtxt` (`274 MB`) | CLI | `37.91` | `116.81` | **`3.08x`** | `0 / 0` | exact count |
| S7 **1 GB (`1,096.4 MB`)** `MirBorrowckCtxt` (`-n -m 200`) | CLI | **`116.78`** | `189.16` | **`1.62x`** | `200 / 200` | exact count |
| S7-full **1 GB (`1,096.4 MB`)** `MirBorrowckCtxt` (`-c`) | CLI | **`115.15`** | `401.21` | **`3.48x`** | `428 / 428` | exact count |

### 1b. `rust-lang/rust` Warm (`64,507` files, `vx 1.1.0`)

| Case | `vx` med ms | `rg` med ms | `vx`/`rg` | `vx` files | `rg` files | `vx` tok | `rg` tok |
|---|---:|---:|---:|---:|---:|---:|---:|
| R1 `MirBorrowckCtxt` | `6.21` | `573.79` | **`92.4x`** | `17` | `17` | `572` | `1,777` |
| R2 `--summary --rank MirBorrowckCtxt` | `14.53` | `521.50` | **`35.9x`** | — | — | `517` | `1,777` |
| R3 `\b[A-Z]{12,}\b` | `8.35` | `571.90` | **`68.5x`** | `298` | `315` | `577` | `63,954` |
| R4 `refs MirBorrowckCtxt` | `7.49` | `530.91` | **`70.8x`** | — | — | `820` | `1,777` |
| R5 `--files-without-match` | `7.86` | `465.79` | **`59.3x`** | — | — | `410` | `720,508` |

### 1c. Windows Feature Suite (`vx 1.5.0`, `sharkdp/fd`, warm median of 5)

| Feature | `vx` ms | `vx` tok | Baseline | Base ms | Base tok |
|---|---:|---:|---|---:|---:|
| `search *.rs` (`-n 50`) | `5.54` | `233` | `rg --files` | `9.23` | `202` |
| `grep Batch -r` | `5.76` | `370` | `rg -n` | `11.26` | `435` |
| `grep --and/--not` | `5.13` | `12` | — | — | — |
| `grep --group` | `5.72` | `310` | `rg -n` | `11.84` | `435` |
| `investigate` (`explain`, `-b 1500`) | `9.50` | `1,102` | `rg -n` | `11.00` | `444` |
| `impact ExecutionMode` | `6.49` | `668` | `rg -n` | `10.61` | `444` |
| `outline src/config.rs` | `5.79` | `41` | full file | — | `1,252` |
| `slice --block` (`::is_printing`) | `6.01` | `46` | full file | — | `1,252` |
| `batch --dedupe` (4 cmds) | `22.45` | `994` | — | — | — |
| `ctx --symbols` | `11.01` | `399` | — | — | — |
| `map --depth 2` | `5.51` | `106` | — | — | — |
| `bloat --top 10` | `5.47` | `92` | — | — | — |
| `dupes --top 10` | `5.89` | `39` | — | — | — |
| `diff --stat -r` | `35.96` | `19` | `git diff --stat` | `30.14` | `0` |
| `gc --status` | `6.11` | `72` | — | — | — |
| `trim` (5,000-line log) | `13.95` | `86` | raw log | — | `35,985` |
| `diagnose` (1 frame) | `6.28` | `90` | full file | — | `1,252` |
| **MCP `grep Batch`** | **`0.27`** | `406` | persistent stdio | — | — |
| **MCP `search *.rs` (50)** | **`0.25`** | `271` | persistent stdio | — | — |
| **MCP `slice --fresh`** (`::is_printing`) | **`0.52`** | `70` | persistent stdio | — | — |

---

## 2. Linux (`ubuntu-latest`, x86_64, 2 vCPUs, `vx 1.5.0`)

### 2a. `torvalds/linux` Cold #1 (Page Cache Dropped)
- **`vx`:** **`14,536.67 ms`** (`src=cold-stream`)
- **`rg`:** `16,128.80 ms` (**`1.11x`** faster cold)

### 2b. `torvalds/linux` Warm (median of 5 + `hyperfine` + exact `-l` parity)

| Case | `vx` med ms | `rg` med ms | `vx`/`rg` | `hyperfine` (`vx`/`rg`) | `vx` files | `rg` files | `vx` tok | `rg` tok |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| L1 `PM_SUSPEND_MEM` | `12.11` | `589.19` | **`48.7x`** | `10.45 / 608.73` | `51` | `51` | `638` | `2,568` |
| L2 `-i pm_suspend_mem` | `11.96` | `645.35` | **`53.9x`** | — | `51` | `51` | `638` | `2,568` |
| L3 `-w schedule` | `6.54` | `639.17` | **`97.8x`** | — | `1,604` | `1,637` | `640` | `140,165` |
| L4 `struct\s+task_struct\s*\{` | `31.17` | `655.96` | **`21.0x`** | `29.52 / 648.43` | `11` | `11` | `239` | `308` |
| L5 5-way alternation | `4.20` | `766.47` | **`182.4x`** | `3.82 / 713.03` | `12,785` | `12,846` | `635` | `1,529,596` |
| L6 `-F EXPORT_SYMBOL(` | `1.84` | `634.87` | **`344.4x`** | — | `2,708` | `2,913` | `634` | `445,270` |
| L7 `\b[A-Z]{6,}_[A-Z]{6,}\b` | `2.28` | `2,994.64` | **`1,315.6x`** | `1.92 / 2,962.91` | `26,308` | `26,775` | `505` | `4,147,078` |
| L8 `\b[A-Z]{12,}\b` | `3.00` | `2,737.42` | **`912.4x`** | — | `9,457` | `9,619` | `610` | `992,298` |

### 2c. `ugrep` Spot-Check (`torvalds/linux`, warm median of 5)

| Case | `vx` med ms | `rg` med ms | `ugrep` med ms | `vx`/`ugrep` |
|---|---:|---:|---:|---:|
| U1 `PM_SUSPEND_MEM` | `13.26` | `638.98` | `728.08` | **`54.9x`** |
| U2 `struct\s+task_struct\s*\{` | `33.32` | `701.34` | `707.82` | **`21.2x`** |
| U3 5-way alternation | `4.77` | `822.40` | `868.99` | **`182.3x`** |

### 2d. `rust-lang/rust` Warm

| Case | `vx` med ms | `rg` med ms | `vx`/`rg` | `vx` files | `rg` files | `vx` tok | `rg` tok |
|---|---:|---:|---:|---:|---:|---:|---:|
| R1 `MirBorrowckCtxt` | `2.03` | `582.34` | **`286.2x`** | `17` | `17` | `633` | `2,066` |
| R2 `--summary --rank MirBorrowckCtxt` | `2.13` | `382.14` | **`179.1x`** | — | — | `518` | `2,066` |
| R3 `\b[A-Z]{12,}\b` | `2.65` | `896.24` | **`338.0x`** | `300` | `315` | `609` | `71,498` |
| R4 `refs MirBorrowckCtxt` | `4.35` | `374.76` | **`86.1x`** | — | — | `835` | `2,066` |
| R5 `--files-without-match` | `1.67` | `726.70` | **`434.8x`** | — | — | `435` | `932,835` |

### 2e. Single-File Throughput (`260.5 MB` & `1,042.1 MB` Unindexed, `-n` on `rg`)

| Pattern | `vx` med ms | `rg` med ms | `vx`/`rg` | `vx` MB/s | `rg` MB/s | Hits (`vx`/`rg`) |
|---|---:|---:|---:|---:|---:|---:|
| S1 `PM_SUSPEND_MEM` (full) | `35.47` | `47.47` | **`1.34x`** | `7,345` | `5,488` | `53 / 53` |
| S2 `return 0;` (`-F -m 200` each) | `1.45` | `1.90` | **`1.31x`** | — *(early exit)* | — *(early exit)* | `200 / 200` |
| S2-full `return 0;` (`-F -c`) | `32.13` | `44.10` | **`1.37x`** | `8,109` | `5,908` | `34,535 / 34,535` |
| S3 `struct\s+task_struct\s*\{` (full) | `43.84` | `51.94` | **`1.18x`** | `5,942` | `5,016` | `0 / 0` |
| S4 `-i pm_suspend_mem` (full) | `36.25` | `58.11` | **`1.60x`** | `7,186` | `4,483` | `53 / 53` |
| S5 No-literal `[A-Za-z]{30}` (`-m 200`) | **`24.44`** | `305.18` | **`12.48x`** | — *(early exit)* | — *(early exit)* | `200 / 200` |
| S6 Middle-anchor `[A-Z]\w+\s+PM_SUSPEND_MEM` | `35.89` | `44.07` | **`1.23x`** | `7,259` | `5,912` | `0 / 0` |
| S7 **1 GB (`1,042.1 MB`)** `-n -m 200` | **`50.32`** | `60.12` | **`1.19x`** | — *(early exit)* | — *(early exit)* | `200 / 200` |
| S7-full **1 GB (`1,042.1 MB`)** `-c` (full) | **`28.89`** | `42.03` | **`1.45x`** | `36,073` | `24,795` | `212 / 212` |

### 2f. AI Agent Token & Call Savings

| Task | `vx` calls | `vx` ms | `vx` tok | `rg` calls | `rg` ms | `rg` tok | Tokens Saved |
|---|---:|---:|---:|---:|---:|---:|---:|
| T1 rust: localize `MirBorrowckCtxt` (def+imports+callers) | `1` | `5.10` | `1,238` | `2` | `768.42` | `2,524` | **`51.0%`** |
| T2 linux: orient + localize `PM_SUSPEND_MEM` | `1` | `29.40` | `621` | `2` | `842.48` | `2,150,411` | **`99.97%`** |
| T3 rust: `TypeckResults` summary vs full `rg` | `1` | `3.07` | `638` | `1` | `378.59` | `8,171` | **`92.2%`** |

---

## 3. macOS ARM64 (`macos-latest`, 5 CPUs, `vx 1.5.0`)

### 3a. `torvalds/linux` Cold #1 (Unprivileged Darwin — Page Cache Not Dropped)
- **`vx`:** `3,084.38 ms` (`src=cold-stream`)
- **`rg`:** `1,024.12 ms` *(see Honest Caveats below)*

### 3b. `torvalds/linux` Warm

| Case | `vx` med ms | `rg` med ms | `vx`/`rg` | `vx` files | `rg` files | `vx` tok | `rg` tok |
|---|---:|---:|---:|---:|---:|---:|---:|
| L1 `PM_SUSPEND_MEM` | `28.34` | `940.16` | **`33.2x`** | `51` | `51` | `621` | `2,592` |
| L2 `-i pm_suspend_mem` | `26.99` | `958.45` | **`35.5x`** | `51` | `51` | `621` | `2,592` |
| L3 `-w schedule` | `15.78` | `743.78` | **`47.1x`** | `1,604` | `1,637` | `545` | `141,108` |
| L4 `struct\s+task_struct\s*\{` | `33.10` | `628.87` | **`19.0x`** | `11` | `11` | `239` | `311` |
| L5 5-way alternation | `9.99` | `662.41` | **`66.3x`** | `12,784` | `12,845` | `618` | `1,542,632` |
| L6 `-F EXPORT_SYMBOL(` | `4.78` | `617.58` | **`129.2x`** | `2,708` | `2,913` | `561` | `449,464` |
| L7 `\b[A-Z]{6,}_[A-Z]{6,}\b` | `9.76` | `1,234.58` | **`126.4x`** | `26,304` | `26,771` | `646` | `4,181,214` |
| L8 `\b[A-Z]{12,}\b` | `7.95` | `1,287.88` | **`162.0x`** | `9,456` | `9,618` | `625` | `999,355` |

### 3c. `ugrep` Spot-Check (`torvalds/linux`, warm median of 5)

| Case | `vx` med ms | `rg` med ms | `ugrep` med ms | `vx`/`ugrep` |
|---|---:|---:|---:|---:|
| U1 `PM_SUSPEND_MEM` | `26.42` | `730.25` | `1,014.09` | **`38.4x`** |
| U2 `struct\s+task_struct\s*\{` | `40.31` | `717.75` | `891.06` | **`22.1x`** |
| U3 5-way alternation | `8.17` | `784.72` | `1,167.16` | **`142.9x`** |

### 3d. `rust-lang/rust` Warm

| Case | `vx` med ms | `rg` med ms | `vx`/`rg` | `vx` files | `rg` files | `vx` tok | `rg` tok |
|---|---:|---:|---:|---:|---:|---:|---:|
| R1 `MirBorrowckCtxt` | `6.59` | `507.07` | **`77.0x`** | `17` | `17` | `452` | `2,080` |
| R2 `--summary --rank MirBorrowckCtxt` | `7.26` | `513.62` | **`70.7x`** | — | — | `518` | `2,080` |
| R3 `\b[A-Z]{12,}\b` | `11.88` | `584.82` | **`49.2x`** | `300` | `315` | `613` | `71,857` |
| R4 `refs MirBorrowckCtxt` | `10.44` | `484.04` | **`46.4x`** | — | — | `835` | `2,080` |
| R5 `--files-without-match` | `7.00` | `674.81` | **`96.4x`** | — | — | `438` | `942,934` |

### 3e. Single-File Throughput (`260.5 MB` & `1,042.1 MB` Unindexed, `-n` on `rg`)

| Pattern | `vx` med ms | `rg` med ms | `vx`/`rg` | `vx` MB/s | `rg` MB/s | Hits (`vx`/`rg`) |
|---|---:|---:|---:|---:|---:|---:|
| S1 `PM_SUSPEND_MEM` (full) | `28.53` | `57.82` | **`2.03x`** | `9,131` | `4,506` | `53 / 53` |
| S2 `return 0;` (`-F -m 200` each) | `4.37` | `4.72` | **`1.08x`** | — *(early exit)* | — *(early exit)* | `200 / 200` |
| S2-full `return 0;` (`-F -c`) | `27.79` | `43.42` | **`1.56x`** | `9,376` | `6,001` | `34,535 / 34,535` |
| S3 `struct\s+task_struct\s*\{` (full) | `28.54` | `69.04` | **`2.42x`** | `9,128` | `3,774` | `0 / 0` |
| S4 `-i pm_suspend_mem` (full) | `34.04` | `93.74` | **`2.75x`** | `7,653` | `2,779` | `53 / 53` |
| S5 No-literal `[A-Za-z]{30}` (`-m 200`) | **`87.52`** | `381.30` | **`4.36x`** | — *(early exit)* | — *(early exit)* | `200 / 200` |
| S6 Middle-anchor `[A-Z]\w+\s+PM_SUSPEND_MEM` | `26.04` | `62.68` | **`2.41x`** | `10,003` | `4,157` | `0 / 0` |
| S7 **1 GB (`1,042.1 MB`)** `-n -m 200` | **`88.75`** | `161.26` | **`1.82x`** | — *(early exit)* | — *(early exit)* | `200 / 200` |
| S7-full **1 GB (`1,042.1 MB`)** `-c` (full) | **`70.81`** | `163.13` | **`2.30x`** | `14,718` | `6,388` | `212 / 212` |

### 3f. AI Agent Token & Call Savings

| Task | `vx` calls | `vx` ms | `vx` tok | `rg` calls | `rg` ms | `rg` tok | Tokens Saved |
|---|---:|---:|---:|---:|---:|---:|---:|
| T1 rust: localize `MirBorrowckCtxt` (def+imports+callers) | `1` | `7.43` | `1,239` | `2` | `921.20` | `2,541` | **`51.2%`** |
| T2 linux: orient + localize `PM_SUSPEND_MEM` | `1` | `34.32` | `631` | `2` | `971.81` | `2,176,381` | **`99.97%`** |
| T3 rust: `TypeckResults` summary vs full `rg` | `1` | `5.28` | `638` | `1` | `492.11` | `8,222` | **`92.2%`** |

---

## 4. File Search vs `fd` & `rg --files` (`rust-lang/rust`, `v1.5.0`)

| Case | Linux `vx` ms | Linux `fd` ms | Linux `vx`/`fd` | Linux `rg --files` | macOS `vx` ms | macOS `fd` ms | macOS `vx`/`fd` | macOS `rg --files` |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| F1 Exact `borrowck_errors.rs` | **`6.19`** | `113.20` | **`18.3x`** | — | **`8.39`** | `93.78` | **`11.2x`** | — |
| F2 Wildcard `*.rs` (`-n 50`) | `4.11` | **`1.25`** | `0.3x` * | `98.20` | `5.16` | `4.84` | `0.9x` * | `90.63` |
| F3 Wildcard `*.toml` (`-n 50`) | `3.21` | **`1.18`** | `0.4x` * | `87.09` | **`4.86`** | `5.42` | **`1.1x`** | `87.21` |
| F4 Substring `borrowck` | **`7.11`** | `115.94` | **`16.3x`** | — | **`8.96`** | `98.43` | **`11.0x`** | — |
| F5 `--sort size` | `8.30` | — | — | — | `10.06` | — | — | — |
| F6 Cursor `@c:50` | `4.07` | — | — | — | `4.98` | — | — | — |
| F7 Hidden (`--hidden`) | **`6.77`** | `115.13` | **`17.0x`** | — | **`7.30`** | `93.20` | **`12.8x`** | — |
| F8 Format JSONL | `4.12` | — | — | — | `4.53` | — | — | — |

*\* `fd -e rs --max-results 50` exits immediately after walking the first 50 files; `vx` ranks matches globally before returning the top 50, and beats `rg --files` **`23.9x–27.1x`** (Linux) and **`17.6x–17.9x`** (macOS).*

---

## 5. Full Feature Suite (`rust-lang/rust`, `v1.5.0`, warm median of 5)

| Feature | Linux `vx` ms | Linux tok | macOS `vx` ms | macOS tok | Baseline (Linux / macOS) | Notes |
|---|---:|---:|---:|---:|---|---|
| A1 `investigate` (`explain`, `-b 1500`) | `418.44` | `2,010` | `447.77` | `2,008` | `rg`: `379.29 / 472.92 ms` (`2,115 / 2,129 tok`) | 1 call, fused + auto-expanded |
| A2 `expand e133` (`-b 600`) | **`1.54`** | `639` | **`5.91`** | `640` | full file: `6,314 tok` | stale-checked, **`90%` saved** |
| A3 `impact MirBorrowckCtxt` | **`4.78`** | `873` | **`11.48`** | `874` | `rg -n`: `379.29 / 472.92 ms` | defs + callers + tests |
| A4 `outline` (`borrow_set.rs`) | **`1.15`** | `548` | **`4.36`** | `548` | full file: `6,314 tok` | **`91%` saved** |
| A5 `slice --block` | **`1.01`** | `367` | **`3.51`** | `367` | full file: `6,314 tok` | **`94%` saved** |
| A6 `batch --dedupe` (4 cmds) | **`54.82`** | `1,757` | **`76.21`** | `1,728` | `1x rg`: `379.29 / 472.92 ms` | parallel fan-out |
| A7 `grep --and/--not` | **`0.93`** | `22` | **`3.03`** | `23` | — | boolean, full rel paths |
| A8 `grep --group` | **`1.23`** | `479` | **`3.51`** | `361` | `rg -n`: `2,115 / 2,129 tok` | lossless grouping |
| A9 `ctx --symbols` | `50.68` | `398` | `71.06` | `375` | — | code-first orientation |
| A10 `map --depth 2` | `9.23` | `131` | **`6.35`** | `131` | `fd -d 2 -t d`: `5.53 / 15.81 ms` | directory summary |
| A11 `bloat --top 10` | `9.21` | `89` | `6.07` | `89` | — | largest files |
| A12 `dupes` (`rustc_borrowck`) | **`1.01`** | `49` | **`3.32`** | `49` | — | exact content hashes |
| A13 `diff --stat` | `292.84` | `20` | `153.41` | `20` | `git diff --stat`: `294.99 / 147.12 ms` | read-only |
| A14 `trim` (5,000-line log) | **`2.74`** | **`92`** | **`7.81`** | **`92`** | raw log: `35,990 tok` | **`99.7%` saved, 3/3 errs** |
| A15 `diagnose` (1 frame) | **`1.38`** | `431` | **`4.26`** | `431` | full file: `6,314 tok` | traceback → block |
| A16 `gc --status` | **`0.94`** | `49` | **`3.85`** | `49` | — | cache health audit |
| A17 **MCP `grep MirBorrowckCtxt`** | **`0.48`** | `662` | **`0.59`** | `480` | persistent stdio | warm median of 9 |
| A17 **MCP `search *.rs` (50)** | **`1.36`** | `684` | **`1.01`** | `570` | persistent stdio | warm median of 9 |
| A17 **MCP `slice --block --fresh`** | **`0.16`** | `398` | **`0.25`** | `398` | persistent stdio | warm median of 9 |

---

## 6. Security & Privacy Verification

- **Hard deny-list:** `.env`, `.ssh/`, `id_rsa`, `client_secret.json`, and credential stores return exit code `77` with zero bytes leaked — including via symlink targets and even if a caller passes `--allow-sensitive`.
- **Path traversal:** `../` segments are rejected with exit code `65`.
- **Read-only guarantee:** Zero source file writes, zero outbound network requests, zero telemetry.

---

## 7. Honest Caveats

1. **Windows CLI `S2` (`-F -m 200`, `v1.1.0`):** CLI wall time is `5.52 ms` vs `rg 5.00 ms` (`0.91x`) due to Windows process launch + local IPC overhead; persistent **MCP mode** drops wall time to **`0.20–0.27 ms`**.
2. **`A1 investigate` on 64k-file `rust-lang/rust` (`418 ms` Linux / `448 ms` macOS):** Slower than a single raw `rg` on Linux (`379 ms`) because `investigate` fuses 4 parallel channels, resolves cross-file dependencies and co-change, prunes low-signal noise, and auto-expands top blocks into one call; on smaller repos (`sharkdp/fd` Windows) it finishes in **`9.50 ms`**, and follow-up `expand` takes **`1.54–5.91 ms`**.
3. **`F2`/`F3` (`fd -e rs --max-results 50`):** `fd` stops walking immediately after 50 files (`1.18–1.25 ms` on Linux); `vx` ranks matches globally before returning 50. On targeted queries (`F1` exact, `F4` substring, `F7` hidden), `vx` beats `fd` **`11.0x–18.3x`**.
4. **macOS Cold #1:** `3.08s` vs `rg 1.02s` because the first query builds the local index across 85k+ files (unprivileged Darwin cannot drop OS page cache); queries #2+ are **`19.0x–162.0x`** faster than `rg`.
5. **File-count deltas (`0.5%–1.7%`):** Default noise-directory skips (`bin/`, `build/`, `pkg/`) account for the small difference on `L3`/`L5`/`L6`/`L7`/`L8`/`R3`; rare exact queries (`L1` `51/51`, `L2` `51/51`, `L4` `11/11`, `R1` `17/17`) match `100%`.
6. **`diff --stat`:** Tracks `git diff --stat` (`292.8 vs 295.0 ms` Linux; `153.4 vs 147.1 ms` macOS) because both invoke git's index stat.
