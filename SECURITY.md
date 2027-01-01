# Security & Privacy Policy

`vx` is designed to be **local-first, read-only, and verifiable**. Because this repository distributes compiled binaries rather than source code, this document states plainly what `vx` accesses, what it never does, and how you can verify those claims yourself.

## Guarantees

- **Strictly read-only:** `vx` never edits, renames, or deletes files inside your repositories.
- **Zero telemetry & zero outbound network:** `vx` makes no network requests of any kind and works completely offline.
- **Hard sensitive-file deny-list:** Credential files and secret stores (such as `.env`, `.ssh/`, `id_rsa`, `client_secret.json`, and browser credential stores) are blocked from reads — even if `--allow-sensitive` is passed — across `grep -r`, `investigate`, `search`, and `slice`:
  - **Blocked:** sensitive names, resolved symlink targets (in-tree, out-of-tree, chained, and Windows junctions), and in-tree hardlinks (e.g. `ln .env creds.txt`, `ln .ssh/id_rsa server.key`, or symlinks pointing to one) during directory scans regardless of walk order.
  - **Physical unprivileged limit:** an unprivileged local tool cannot reverse-map an arbitrary inode to a blocked filename located *outside* the scanned directory tree, and standalone `vx slice creds.txt` does not scan sibling paths.
- **Path-traversal protection:** `../` segments are rejected.
- **Minimal MCP permissions:** `vx mcp` declares `readOnlyHint: true`, `destructiveHint: false`, `idempotentHint: true`, and `openWorldHint: false`.
- **What `vx` touches on disk:** Only the directories you explicitly ask it to search, plus its own per-user local cache/config directory (for local index/state files and settings).

## Verify It Yourself (Don't Just Trust Us)

### 1. VirusTotal &amp; Checksums (`v1.6.0`)

Every release archive ships with `SHA256SUMS.txt`. Updated VirusTotal scan links are added as each release is scanned:

| Platform | Archive | SHA-256 | VirusTotal |
| :--- | :--- | :--- | :--- |
| Windows (x86_64) | `vx-windows-x86_64.zip` | `63120302f22c87b8e85abeb883c520364b9b8418848e94d3302cb223f849e4c3` | [1 / 49](https://www.virustotal.com/gui/file/63120302f22c87b8e85abeb883c520364b9b8418848e94d3302cb223f849e4c3) * |
| Linux (x86_64) | `vx-linux-x86_64.tar.gz` | `adbd74d9a7832801d72c34532497579e3f7888aa9c26a8bdc180742f0c07dd4f` | [0 / 61](https://www.virustotal.com/gui/file/adbd74d9a7832801d72c34532497579e3f7888aa9c26a8bdc180742f0c07dd4f) |
| macOS (arm64) | `vx-macos-arm64.tar.gz` | `cfcc741a4aa08f4f52e0ee46ad159c903f9ad7a0242e5756aee15d878c4a1702` | [0 / 63](https://www.virustotal.com/gui/file/cfcc741a4aa08f4f52e0ee46ad159c903f9ad7a0242e5756aee15d878c4a1702) |

*\* Windows: 1 flag on an unsigned binary (Bkav Pro); the other 48 security vendors report clean.*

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

Current `v1.6.0` binaries are unsigned (no commercial Windows Authenticode certificate or macOS Apple notarization yet), so Windows SmartScreen or macOS Gatekeeper may show an unknown-publisher prompt on first run. Always compare your downloaded file against `SHA256SUMS.txt` and the VirusTotal links above before running it.

## Reporting a Vulnerability

If you find a security issue, path-escape bug, deny-list bypass, or unexpected behavior:

- Open a private report via GitHub Security Advisories on this repository (preferred), or
- Open a minimal issue at [`Dhanesh-code/vx/issues`](https://github.com/Dhanesh-code/vx/issues) **without** posting live secrets or sensitive local paths.

Please include your OS, architecture, `vx --version`, and minimal reproduction steps.

---

<sub>© 2026 Dhanesh Singh. All Rights Reserved.</sub>
