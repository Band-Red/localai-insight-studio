# Security Policy

## 1. Supported Versions

Security updates and patches are actively maintained for the following versions:

| Version | Supported          | End of Support |
| ------- | ------------------ | -------------- |
| 6.0.x   | :white_check_mark: | Active         |
| < 6.0.x | :x:                | End of Life    |

---

## 2. Reporting a Vulnerability (Responsible Disclosure)

We take the security of **LocalAI Insight Studio** seriously. If you discover a security vulnerability, **do NOT open a public GitHub issue**.

Instead, report it privately using one of the following channels:
1. **GitHub Private Vulnerability Reporting**: Use the **"Report a vulnerability"** button in the **Security** tab of this repository.
2. **Email**: Send an encrypted or detailed report to `security@localai-insight-studio.com`.

### What to Include
- Clear description of the vulnerability and affected component(s).
- Step-by-step reproduction instructions or Proof of Concept (PoC).
- Potential security impact and attack vector.
- Suggested remediation or mitigation (if available).

### Response SLA
- **Acknowledgment**: Within **48 hours** of receipt.
- **Triage & Assessment**: Within **5 business days**.
- **Fix & Advisory**: Critical/High issues are prioritized for immediate patch release and coordinated disclosure.

---

## 3. Release Verification (Verify Before Installing)

Every official release published via GitHub Releases includes a `SHA256SUMS.txt` manifest generated during the CI/CD build. **Always verify the integrity of downloaded binaries before installation:**

### Linux / macOS
```bash
sha256sum -c SHA256SUMS.txt --ignore-missing
```

### Windows (PowerShell)
```powershell
Get-FileHash .\LocalAI-Insight-Studio-Setup-*.exe -Algorithm SHA256
# Compare the output hash with the corresponding entry in SHA256SUMS.txt
```

---

## 4. Security Architecture & Controls

- **Local-First & Sovereign**: All AI inference, RAG indexing, and session storage (`nedb-promises`) run locally without external telemetry.
- **Secret Hygiene**: `.env` files, keys, certificates, and local databases are strictly excluded via `.gitignore` and `.dockerignore`. Secret scanning (`gitleaks`) is enforced in CI.
- **Container Hardening**: Docker builds use multi-stage builds, non-root execution (`USER appuser`), `read_only` root filesystem, and `no-new-privileges:true`.
- **Static Analysis & Supply Chain**: Automated CodeQL analysis, `npm audit` checks, and Dependabot alerts are enabled on the repository.
