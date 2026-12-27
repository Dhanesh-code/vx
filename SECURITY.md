# Security & Privacy Policy

`vx` is designed to be **local-first, read-only, and verifiable**. Because this repository distributes compiled binaries rather than source code, this document states plainly what `vx` accesses, what it never does, and how you can verify those claims yourself.

## Guarantees

- **Strictly read-only:** `vx` never edits, renames, or deletes files inside your repositories.
- **Zero telemetry & zero outbound network:** `vx` makes no network requests of any kind and works completely offline.
- **Hard sensitive-file deny-list:** Credential files and secret stores (such as `.env`, `.ssh/`, `id_rsa`, `client_secret.json`, and browser credential stores) are blocked from reads — including through symlinks and even if `--allow-sensitive` is passed.
- **Path-traversal protection:** `../` segments are rejected.
- **Minimal MCP permissions:** `vx mcp` declares `readOnlyHint: true`, `destructiveHint: false`, `idempotentHint: true`, and `openWorldHint: false`.
- **What `vx` touches on disk:** Only the directories you explicitly ask it to search, plus its own per-user local cache/config directory (for local index/state files and settings).

## Verify It Yourself (Don't Just Trust Us)

### 1. VirusTotal &amp; Checksums (`v1.1.1`)

Every release archive ships with `SHA256SUMS.txt`. Updated VirusTotal scan links are added as each release is scanned:

| Platform | Archive | SHA-256 | VirusTotal |
| :--- | :--- | :--- | :--- |
| Windows (x86_64) | `vx-windows-x86_64.zip` | `bf6b4a8d5705a6e46d491c7e87dc3ed32fdece5bb668481dd6ab4cd61d1f4d0f` | [1 / 68](https://www.virustotal.com/gui/file/bf6b4a8d5705a6e46d491c7e87dc3ed32fdece5bb668481dd6ab4cd61d1f4d0f) * |
| Linux (x86_64) | `vx-linux-x86_64.tar.gz` | `46efb4fa570f70fa0bc50d050653a68904bb974698a17e921bccc5b92f8ca2c8` | [0 / 63](https://www.virustotal.com/gui/file/46efb4fa570f70fa0bc50d050653a68904bb974698a17e921bccc5b92f8ca2c8) |
| macOS (arm64) | `vx-macos-arm64.tar.gz` | `a0b0a1c43dfd13308bcfbf0cd2f9e8edbf854684d4d07169ce473cf78ed7e21a` | [0 / 63](https://www.virustotal.com/gui/file/a0b0a1c43dfd13308bcfbf0cd2f9e8edbf854684d4d07169ce473cf78ed7e21a) |

*\* On Windows, only **Bkav Pro** reports a generic heuristic flag (`W32.Malware.F42FCCC9`); the other 67 security vendors report clean. Fresh, unsigned, stripped native binaries commonly trigger isolated heuristic false positives on smaller AV engines.*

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

Current `v1.1.1` binaries are unsigned (no commercial Windows Authenticode certificate or macOS Apple notarization yet), so Windows SmartScreen or macOS Gatekeeper may show an unknown-publisher prompt on first run. Always compare your downloaded file against `SHA256SUMS.txt` and the VirusTotal links above before running it.

## Reporting a Vulnerability

If you find a security issue, path-escape bug, deny-list bypass, or unexpected behavior:

- Open a private report via GitHub Security Advisories on this repository (preferred), or
- Open a minimal issue at [`Dhanesh-code/vx/issues`](https://github.com/Dhanesh-code/vx/issues) **without** posting live secrets or sensitive local paths.

Please include your OS, architecture, `vx --version`, and minimal reproduction steps.

---

<sub>© 2026 Dhanesh Singh. All Rights Reserved.</sub>
