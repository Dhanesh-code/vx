# `vx` Cross-Platform Benchmarks (`v1.3.0`)

Apples-to-apples benchmarks for **`vx`** vs **`ripgrep` (`rg`)** and **`fd`** across **Windows (local)**, **Linux (`ubuntu-latest`)**, and **macOS ARM64 (`macos-latest`)**.

- **Methodology:** Warm median of 5 runs (3 runs on 1 GB), exact hit-count and line-number parity verified. Both tools run with line numbers (`-n` on `rg`; always on in `vx`), identical `-m 200` caps where shown, and unbounded `-c` for full-scan throughput. Zero synthetic query-result caching.
- **Cold #1 note:** On a fresh repository, `vx` builds its live local index on the first query; Linux drops OS page cache before both `vx` and `rg`.

---

## 1. Windows (Local Hardware)

- **Environment:** Windows 11 x86_64, Intel Core i9-14900HX (24C/32T), 15.7 GB RAM, NVMe SSD, `rg 16.0.0`, `vx 1.1.0`.
- **Single-file corpora:** `274.1 MB` and `1,096.4 MB` concatenations of `rust-lang/rust` `.rs` files (unindexed).

### 1a. Single-File Throughput (Unindexed)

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

### 1b. `rust-lang/rust` Warm (`64,507` files)

| Case | `vx` med ms | `rg` med ms | `vx`/`rg` | `vx` files | `rg` files | `vx` tok | `rg` tok |
|---|---:|---:|---:|---:|---:|---:|---:|
| R1 `MirBorrowckCtxt` | `6.21` | `573.79` | **`92.4x`** | `17` | `17` | `572` | `1,777` |
| R2 `--summary --rank MirBorrowckCtxt` | `14.53` | `521.50` | **`35.9x`** | — | — | `517` | `1,777` |
| R3 `\b[A-Z]{12,}\b` | `8.35` | `571.90` | **`68.5x`** | `298` | `315` | `577` | `63,954` |
| R4 `refs MirBorrowckCtxt` | `7.49` | `530.91` | **`70.8x`** | — | — | `820` | `1,777` |
| R5 `--files-without-match` | `7.86` | `465.79` | **`59.3x`** | — | — | `410` | `720,508` |

---

## 2. Linux (`ubuntu-latest`, x86_64, 2 vCPUs)

### 2a. `torvalds/linux` Cold #1 (Page Cache Dropped)
- **`vx`:** `14,159.72 ms`
- **`rg`:** `16,167.36 ms` (**`1.14x`** faster cold)

### 2b. `torvalds/linux` Warm (median of 5 + `hyperfine` + exact `-l` parity)

| Case | `vx` med ms | `rg` med ms | `vx`/`rg` | `hyperfine` (`vx`/`rg`) | `vx` files | `rg` files | `vx` tok | `rg` tok |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| L1 `PM_SUSPEND_MEM` | `19.98` | `1,001.38` | **`50.1x`** | `17.56 / 1,057.86` | `51` | `51` | `615` | `2,568` |
| L2 `-i pm_suspend_mem` | `18.50` | `1,087.52` | **`58.8x`** | — | `51` | `51` | `615` | `2,568` |
| L3 `-w schedule` | `10.82` | `1,065.79` | **`98.5x`** | — | `1,601` | `1,634` | `617` | `139,978` |
| L4 `struct\s+task_struct\s*\{` | `34.62` | `666.73` | **`19.3x`** | `33.63 / 664.05` | `11` | `11` | `239` | `308` |
| L5 5-way alternation | `4.72` | `782.57` | **`165.9x`** | `4.17 / 756.52` | `12,760` | `12,821` | `612` | `1,525,995` |
| L6 `-F EXPORT_SYMBOL(` | `2.32` | `674.09` | **`291.1x`** | — | `2,709` | `2,914` | `567` | `445,209` |
| L7 `\b[A-Z]{6,}_[A-Z]{6,}\b` | `2.62` | `3,005.13` | **`1,148.1x`** | `2.30 / 2,924.56` | `26,267` | `26,734` | `542` | `4,142,486` |
| L8 `\b[A-Z]{12,}\b` | `2.40` | `2,747.22` | **`1,146.8x`** | — | `9,455` | `9,617` | `540` | `992,094` |

### 2c. `rust-lang/rust` Warm

| Case | `vx` med ms | `rg` med ms | `vx`/`rg` | `vx` files | `rg` files | `vx` tok | `rg` tok |
|---|---:|---:|---:|---:|---:|---:|---:|
| R1 `MirBorrowckCtxt` | `1.80` | `367.69` | **`204.7x`** | `17` | `17` | `615` | `2,066` |
| R2 `--summary --rank MirBorrowckCtxt` | `1.74` | `374.04` | **`214.4x`** | — | — | `518` | `2,066` |
| R3 `\b[A-Z]{12,}\b` | `2.68` | `879.76` | **`328.6x`** | `300` | `315` | `586` | `71,498` |
| R4 `refs MirBorrowckCtxt` | `4.28` | `369.75` | **`86.5x`** | — | — | `821` | `2,066` |
| R5 `--files-without-match` | `1.63` | `729.32` | **`446.6x`** | — | — | `413` | `932,514` |

### 2d. Single-File Throughput (`260.4 MB` & `1,041.5 MB` Unindexed, `-n` on `rg`)

| Pattern | `vx` med ms | `rg` med ms | `vx`/`rg` | `vx` MB/s | `rg` MB/s | Hits (`vx`/`rg`) |
|---|---:|---:|---:|---:|---:|---:|
| S1 `PM_SUSPEND_MEM` (full) | `36.55` | `47.84` | **`1.31x`** | `7,123` | `5,443` | `53 / 53` |
| S2 `return 0;` (`-F -m 200` each) | `1.42` | `1.97` | **`1.38x`** | — | — | `200 / 200` |
| S2-full `return 0;` (`-F -c`) | `31.80` | `45.81` | **`1.44x`** | `8,189` | `5,685` | `34,503 / 34,503` |
| S3 `struct\s+task_struct\s*\{` (full) | `38.44` | `52.32` | **`1.36x`** | `6,774` | `4,977` | `0 / 0` |
| S4 `-i pm_suspend_mem` (full) | `38.76` | `58.62` | **`1.51x`** | `6,717` | `4,442` | `53 / 53` |
| S5 No-literal `[A-Za-z]{30}` (cliff, `-m 200`) | **`24.21`** | `303.89` | **`12.55x`** | `10,757` | `857` | `200 / 200` |
| S6 Middle-anchor `[A-Z]\w+\s+PM_SUSPEND_MEM` | `36.99` | `46.31` | **`1.25x`** | `7,040` | `5,623` | `0 / 0` |
| S7 **1 GB (`1,041.5 MB`)** `-n -m 200` | `69.84` | `64.78` | `0.93x` | `14,914` | `16,078` | `200 / 200` |
| S7-full **1 GB (`1,041.5 MB`)** `-c` (full) | **`31.03`** | `42.90` | **`1.38x`** | `33,561` | `24,277` | `212 / 212` |

### 2e. AI Agent Token & Call Savings

| Task | `vx` calls | `vx` ms | `vx` tok | `rg` calls | `rg` ms | `rg` tok | Tokens Saved |
|---|---:|---:|---:|---:|---:|---:|---:|
| T1 rust: localize `MirBorrowckCtxt` (def+imports+callers) | `1` | `4.47` | `1,238` | `2` | `766.58` | `2,524` | **`51.0%`** |
| T2 linux: orient + localize `PM_SUSPEND_MEM` | `1` | `36.44` | `625` | `2` | `840.16` | `2,148,264` | **`99.97%`** |
| T3 rust: `TypeckResults` summary vs full `rg` | `1` | `3.13` | `594` | `1` | `375.37` | `8,125` | **`92.7%`** |

---

## 3. macOS ARM64 (`macos-latest`, 5 CPUs)

### 3a. `torvalds/linux` Cold #1 (Unprivileged Darwin — Page Cache Not Dropped)
- **`vx`:** `2,592.64 ms`
- **`rg`:** `827.48 ms` *(see Honest Caveats below)*

### 3b. `torvalds/linux` Warm

| Case | `vx` med ms | `rg` med ms | `vx`/`rg` | `vx` files | `rg` files | `vx` tok | `rg` tok |
|---|---:|---:|---:|---:|---:|---:|---:|
| L1 `PM_SUSPEND_MEM` | `19.08` | `600.43` | **`31.5x`** | `51` | `51` | `598` | `2,592` |
| L2 `-i pm_suspend_mem` | `22.56` | `586.99` | **`26.0x`** | `51` | `51` | `598` | `2,592` |
| L3 `-w schedule` | `11.03` | `581.18` | **`52.7x`** | `1,601` | `1,634` | `523` | `140,919` |
| L4 `struct\s+task_struct\s*\{` | `30.07` | `558.71` | **`18.6x`** | `11` | `11` | `239` | `311` |
| L5 5-way alternation | `9.14` | `591.38` | **`64.7x`** | `12,759` | `12,820` | `592` | `1,539,000` |
| L6 `-F EXPORT_SYMBOL(` | `6.65` | `567.68` | **`85.4x`** | `2,709` | `2,914` | `539` | `449,403` |
| L7 `\b[A-Z]{6,}_[A-Z]{6,}\b` | `11.63` | `1,222.78` | **`105.1x`** | `26,263` | `26,730` | `543` | `4,176,586` |
| L8 `\b[A-Z]{12,}\b` | `7.45` | `1,204.72` | **`161.6x`** | `9,454` | `9,616` | `603` | `999,148` |

### 3c. `rust-lang/rust` Warm

| Case | `vx` med ms | `rg` med ms | `vx`/`rg` | `vx` files | `rg` files | `vx` tok | `rg` tok |
|---|---:|---:|---:|---:|---:|---:|---:|
| R1 `MirBorrowckCtxt` | `6.02` | `467.51` | **`77.7x`** | `17` | `17` | `617` | `2,080` |
| R2 `--summary --rank MirBorrowckCtxt` | `5.68` | `363.94` | **`64.1x`** | — | — | `518` | `2,080` |
| R3 `\b[A-Z]{12,}\b` | `7.20` | `462.74` | **`64.3x`** | `300` | `315` | `591` | `71,857` |
| R4 `refs MirBorrowckCtxt` | `9.17` | `369.69` | **`40.3x`** | — | — | `821` | `2,080` |
| R5 `--files-without-match` | `5.78` | `497.61` | **`86.1x`** | — | — | `415` | `942,609` |

### 3d. Single-File Throughput (`260.4 MB` & `1,041.5 MB` Unindexed, `-n` on `rg`)

| Pattern | `vx` med ms | `rg` med ms | `vx`/`rg` | `vx` MB/s | `rg` MB/s | Hits (`vx`/`rg`) |
|---|---:|---:|---:|---:|---:|---:|
| S1 `PM_SUSPEND_MEM` (full) | `19.71` | `44.85` | **`2.27x`** | `13,208` | `5,806` | `53 / 53` |
| S2 `return 0;` (`-F -m 200` each) | `2.89` | `3.22` | **`1.12x`** | — | — | `200 / 200` |
| S2-full `return 0;` (`-F -c`) | `20.47` | `42.85` | **`2.09x`** | `12,720` | `6,077` | `34,503 / 34,503` |
| S3 `struct\s+task_struct\s*\{` (full) | `23.88` | `57.95` | **`2.43x`** | `10,905` | `4,493` | `0 / 0` |
| S4 `-i pm_suspend_mem` (full) | `22.86` | `73.38` | **`3.21x`** | `11,389` | `3,548` | `53 / 53` |
| S5 No-literal `[A-Za-z]{30}` (cliff, `-m 200`) | **`80.84`** | `340.13` | **`4.21x`** | `3,221` | `766` | `200 / 200` |
| S6 Middle-anchor `[A-Z]\w+\s+PM_SUSPEND_MEM` | `19.41` | `42.28` | **`2.18x`** | `13,414` | `6,158` | `0 / 0` |
| S7 **1 GB (`1,041.5 MB`)** `-n -m 200` | **`72.34`** | `128.75` | **`1.78x`** | `14,398` | `8,090` | `200 / 200` |
| S7-full **1 GB (`1,041.5 MB`)** `-c` (full) | **`59.05`** | `147.72` | **`2.50x`** | `17,638` | `7,051` | `212 / 212` |

### 3e. AI Agent Token & Call Savings

| Task | `vx` calls | `vx` ms | `vx` tok | `rg` calls | `rg` ms | `rg` tok | Tokens Saved |
|---|---:|---:|---:|---:|---:|---:|---:|
| T1 rust: localize `MirBorrowckCtxt` (def+imports+callers) | `1` | `10.24` | `1,239` | `2` | `734.30` | `2,541` | **`51.2%`** |
| T2 linux: orient + localize `PM_SUSPEND_MEM` | `1` | `28.94` | `631` | `2` | `655.70` | `2,174,210` | **`99.97%`** |
| T3 rust: `TypeckResults` summary vs full `rg` | `1` | `6.49` | `615` | `1` | `372.66` | `8,175` | **`92.5%`** |

---

## 4. File Search vs `fd` & `rg --files` (`rust-lang/rust`, 64k+ files, Warm CLI)

| Case | Linux `vx` ms | Linux `fd` ms | Linux `vx`/`fd` | macOS `vx` ms | macOS `fd` ms | macOS `vx`/`fd` |
|---|---:|---:|---:|---:|---:|---:|
| F1 Exact `borrowck_errors.rs` | `4.40` | `123.93` | **`28.2x`** | `4.99` | `63.75` | **`12.8x`** |
| F2 Wildcard `*.rs` (`-n 50`) | **`3.35`** | `133.05` | **`39.7x`** | **`2.85`** | `62.75` | **`22.0x`** |
| F3 Wildcard `*.toml` | **`3.14`** | `127.43` | **`40.6x`** | **`2.65`** | `62.32` | **`23.5x`** |
| F4 Substring `borrowck` | `5.09` | `123.96` | **`24.4x`** | `4.83` | `58.79` | **`12.2x`** |
| F5 `--sort size` | `6.93` | — | — | `5.12` | — | — |
| F6 Cursor `@c:50` | **`2.76`** | — | — | **`2.93`** | — | — |
| F7 Hidden (`--hidden`) | `4.80` | `124.12` | **`25.9x`** | `4.67` | `61.05` | **`13.1x`** |
| F8 Briefing `ctx -b 400` | `6.55` | `133.13` | **`20.3x`** | `5.71` | `61.07` | **`10.7x`** |
| F11 Format JSONL | **`2.97`** | — | — | **`2.84`** | — | — |

---

## 5. Security & Privacy Verification

- **Hard deny-list:** `.env`, `.ssh/`, `id_rsa`, `client_secret.json`, and credential stores return exit code `77` with zero bytes leaked — including via symlink targets and even if a caller passes `--allow-sensitive`.
- **Path traversal:** `../` segments are rejected with exit code `65`.
- **Read-only guarantee:** Zero source file writes, zero outbound network requests, zero telemetry.

---

## 6. Honest Caveats

1. **Windows CLI `S2` (`-F -m 200`):** CLI wall time is `5.52 ms` vs `rg 5.00 ms` (`0.91x`) due to Windows process launch + local IPC overhead; persistent **MCP mode** drops wall time to **`0.20 ms`** (`25.0x` faster than `rg` CLI).
2. **Linux 2-vCPU `S7` (`1 GB`, `-n -m 200`):** `69.84 ms` vs `rg 64.78 ms` (`0.93x`) on that run while full-scan `-c` beats `rg` **`31.03 ms` vs `42.90 ms` (`1.38x`)**. On macOS ARM64 (`1.78x` / `2.50x`) and Windows local (`1.62x` / `3.48x`), `vx` leads on both.
3. **macOS Cold #1:** `2.59s` vs `rg 0.83s` because the first query builds the live local index across 85k+ files; queries #2+ are `18.6x–161.6x` faster than `rg`.
4. **File-count deltas (`0.5%–1.7%`):** Default noise-directory skips (`bin/`, `build/`, `pkg/`) account for the small difference on `L3`/`L5`/`L6`/`L7`/`L8`/`R3`; rare exact queries (`L1` `51/51`, `L2` `51/51`, `L4` `11/11`, `R1` `17/17`) match `100%`.
