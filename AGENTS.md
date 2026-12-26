# Steam Sage Companion — Agent Guide

Open-source (MIT) local Go 1.26 companion helper providing read-only Steam collection discovery to Steam Sage over loopback (`127.0.0.1:43871`) after explicit local user approval (`docs/protocol.md`, `docs/privacy.md`, `docs/security.md`).

## Layout

- `cmd/steam-sage-companion/` and internal Go packages: CLI (`inspect`, `launch`, `settings`, `serve`, `install`, `uninstall`), local loopback server, origin pairing, and synthetic protocol fixtures.
- `scripts/`: `with-isolated-network.sh` (Linux user/network namespace test wrapper) and `build_release.py` (deterministic release archive + `SHA256SUMS` builder).
- `docs/`: `installation.md`, `privacy.md`, `protocol.md`, `security.md`, and `windows-preview.md`.
- `.github/workflows/`: `ci.yml` and `release.yml`.

## Local Verification

```bash
go build ./cmd/steam-sage-companion
go test ./...
```

- On Linux, run `scripts/with-isolated-network.sh go test -race ./...` so fixed-port loopback subprocess tests execute inside an isolated namespace.
- **8 GB macOS laptop rule:** Run targeted `go test` / `go vet` checks locally and let PR CI run the full Linux + Windows matrix.
- Scan branch commits before pushing: `gitleaks git --no-banner --log-opts="origin/main..HEAD" .`

## Privacy & Public Repository Rules

1. **Strict local privacy boundary:** Never upload data, require Steam credentials/API keys, or modify Steam files. Diagnostic outputs (`inspect`), logs, tests, and issue reports must never emit real filesystem paths, Steam account IDs, collection names, or raw user files — use synthetic fixtures only.
2. **Protocol parity:** Keep response envelopes, byte limits (`2 MiB`, `512` collections, `10,000` game IDs), and synthetic fixtures aligned with `docs/protocol.md`.
3. **Supply-chain hygiene:** Keep `go.mod`/`go.sum` public-only and pinned, and pin all GitHub Actions to 40-character commit SHAs with least-privilege permissions.
