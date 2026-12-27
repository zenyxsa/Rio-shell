# Security Policy

## Supported Versions

Only the latest release on the `main` branch receives security updates.

## Reporting a Vulnerability

If you discover a security vulnerability in Rio Shell, please report it responsibly:

1. **Do NOT open a public issue.**
2. Use [GitHub's private vulnerability reporting](https://github.com/zenyxsa/Rio-Shell/security/advisories/new).

You should receive a response as soon as practical. If the vulnerability is confirmed, a fix will be prioritized and released.

## Scope

Rio Shell is a desktop shell that runs with user-level permissions. Security concerns include:

- **Config injection** — malicious `config.json` values that execute arbitrary commands
- **Script injection** — untrusted input reaching shell scripts without sanitization
- **IPC abuse** — external processes calling IPC handlers with crafted arguments
- **Credential exposure** — API keys (Gemini, OpenRouter, etc.) leaking through logs or IPC
