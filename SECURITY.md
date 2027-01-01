# Security & Privacy Policy

`vx` is designed to be **local-first, read-only, and verifiable**. Because this repository distributes compiled binaries rather than source code, this document states plainly what `vx` accesses, what it never does, and how you can verify those claims yourself.

## Guarantees

- **Strictly read-only:** `vx` never edits, renames, or deletes files inside your repositories.
- **Zero telemetry & zero outbound network:** `vx` makes no network requests of any kind and works completely offline.
- **Hard sensitive-file deny-list:** Credential files and secret stores (such as `.env`, `.env.*`, `*.env` — excluding example/sample/template variants — `.ssh/`, `id_rsa`, `client_secret.json`, `.npmrc`, `.pypirc`, `.netrc`, `.git-credentials`, `*.p12`, `*.pfx`, and browser credential stores) are blocked from reads — even if `--allow-sensitive` is passed:
  - **Blocked across all paths:** sensitive names (including Windows NTFS alternate data streams, trailing dots/spaces, and 8.3 short names), resolved symlink targets (in-tree, out-of-tree, chained, and Windows junctions), directory scans (cold and live post-warm across `grep -r`, `investigate`, `search`, `ctx`, `map`, `outline`), and direct single-file operations (`slice`, `outline`, `stat`, `grep -r <file>`).
  - **Hardlinks:**
    - **Windows (NTFS):** unprivileged volume-wide hardlink checking blocks ordinary-named hardlinks to sensitive files anywhere on the same NTFS volume across both directory scans and direct single-file commands. *(Falls back to the bounded parent/repo check on filesystems that do not support hardlink enumeration.)*
    - **Linux & macOS:** blocked during directory scans (cold and live post-warm, regardless of walk order), **and** on direct single-file operations (`slice`, `outline`, `stat`, `grep -r <file>`) by checking the resolved target's parent directory (plus immediate sensitive subdirectories) and a bounded explicit `-r` / `.git` repo root / working-directory scan when link count `> 1`.
  - **Physical unprivileged limit (Linux & macOS):** an unprivileged local process cannot reverse-map an arbitrary inode to a sensitive filename located *outside* the target's parent directory and scanned directory tree.
- **Path-traversal protection:** `../` segments are rejected.
- **Minimal MCP permissions:** `vx mcp` declares `readOnlyHint: true`, `destructiveHint: false`, `idempotentHint: true`, and `openWorldHint: false`.
- **What `vx` touches on disk:** Only the directories you explicitly ask it to search, plus its own per-user local cache/config directory (for local index/state files and settings).

## Verify It Yourself (Don't Just Trust Us)

### 1. VirusTotal &amp; Checksums (`v1.6.2`)

Every release archive ships with `SHA256SUMS.txt`. Updated VirusTotal scan links are added as each release is scanned:

| Platform | Archive | SHA-256 | VirusTotal |
| :--- | :--- | :--- | :--- |
| Windows (x86_64) | `vx-windows-x86_64.zip` | `a3a8d68c9ee9ef415a869a5e7be77346ccab79dc191800345502b31100a099bc` | [1 / 66](https://www.virustotal.com/gui/file/a3a8d68c9ee9ef415a869a5e7be77346ccab79dc191800345502b31100a099bc) * |
| Linux (x86_64) | `vx-linux-x86_64.tar.gz` | `59788c4362469f85581f76f504ced5ca6218c08e34461411323287bbebe44c8d` | [0 / 62](https://www.virustotal.com/gui/file/59788c4362469f85581f76f504ced5ca6218c08e34461411323287bbebe44c8d) |
| macOS (arm64) | `vx-macos-arm64.tar.gz` | `be12af43ca53929a3fc0c0099d7b26b63a04873f1a51b5bd54b6f80af45a6fb2` | [0 / 61](https://www.virustotal.com/gui/file/be12af43ca53929a3fc0c0099d7b26b63a04873f1a51b5bd54b6f80af45a6fb2) |

*\* Windows: 1 flag on an unsigned binary; the other 65 security vendors report clean.*

### 2. Verify Archive Checksums

`install.ps1` and `install.sh` verify SHA-256 automatically against `SHA256SUMS.txt`. To check manually:

```powershell
# Windows (PowerShell)
Get-FileHash .\vx-windows-x86_64.zip -Algorithm SHA256
```

```sh
# macOS / Linux
shasum -a 256 -c SHA256SUMS.txt
```

### 3. Prove Zero Network Access

- **Linux** (kernel-enforced empty network namespace):
  ```sh
  unshare -n vx grep main -r .
  ```
- **Windows** (inspect sockets; or add an outbound Windows Firewall block rule):
  ```powershell
  Get-NetTCPConnection -OwningProcess (Get-Process vx,vortex-agentd -ErrorAction SilentlyContinue).Id
  ```
- **macOS:** Turn off Wi-Fi or monitor with LuLu / Little Snitch while running any `vx` command.

### 4. Test the Sensitive-File Deny-List

Create a temporary folder containing a dummy `.env` file (with fake text like `TEST_SECRET=example`), then try reading it:

```sh
vx slice /path/to/temp/.env 1-10
```

`vx` refuses access and exits with code `77` (`policy denied`).

### 5. OS Signing Notice

Current `v1.6.2` binaries are unsigned (no commercial Windows Authenticode certificate or macOS Apple notarization yet), so Windows SmartScreen or macOS Gatekeeper may show an unknown-publisher prompt on first run. Always compare your downloaded file against `SHA256SUMS.txt` and the VirusTotal links above before running it.

## Reporting a Vulnerability

If you find a security issue, path-escape bug, deny-list bypass, or unexpected behavior:

- Open a private report via GitHub Security Advisories on this repository (preferred), or
- Open a minimal issue at [`Dhanesh-code/vx/issues`](https://github.com/Dhanesh-code/vx/issues) **without** posting live secrets or sensitive local paths.

Please include your OS, architecture, `vx --version`, and minimal reproduction steps.

---

<sub>© 2026 Dhanesh Singh. All Rights Reserved.</sub>
