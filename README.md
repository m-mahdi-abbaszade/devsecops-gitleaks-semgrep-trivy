> **Warning:** this branch is intentionally vulnerable. The `security-scan` workflow is expected to fail here. See the `main` branch for the fixed version.

> **Warning:** this branch is intentionally vulnerable. The `security-scan` workflow is expected to fail here. See the `main` branch for the fixed version.

# devsecops-gitleaks-semgrep-trivy

![security-scan](https://github.com/m-mahdi-abbaszade/devsecops-gitleaks-semgrep-trivy/actions/workflows/security.yml/badge.svg?branch=main)

Video: (add link)

This demo shows three free security tools that run on every push and every pull request: Gitleaks finds secrets, Semgrep finds insecure code, and Trivy finds known CVEs in dependencies and in Docker images. The scans run in GitHub Actions, so a problem shows up in minutes, before the code is deployed. This is the "shift-left" idea: move the security checks left, close to the developer, and not to the end of the project.

## The three tools

| Tool | What it finds | Example command |
| --- | --- | --- |
| Gitleaks | Secrets in files and in Git history | `docker run --rm -v $(pwd):/repo zricethezav/gitleaks:latest detect --source /repo -v` |
| Semgrep | Insecure code (SAST, static application security testing) | `semgrep scan --config auto .` |
| Trivy | Known CVEs in dependencies and in Docker images | `docker build -t vuln-app . && trivy image --scanners vuln --severity HIGH,CRITICAL vuln-app` |

## What is wrong in the vulnerable app

- A hardcoded GitHub token in `app.py`.
- SQL injection: the query is built with an f-string, so user input becomes SQL code.
- Debug mode is on, and the app listens on `0.0.0.0`.
- Old libraries (`flask==1.1.1`, `jinja2==2.10.1`, and others) with known CVEs.
- An old base image (`python:3.8-slim`) with known CVEs.
- The container runs as root.

The fixed version reads the token from the environment, uses a parameterized query, turns debug off, listens on `127.0.0.1`, uses a new Flask and a new base image, and runs as a non-root user.

## How to follow along

Run the three scripts in this order:

```bash
bash scripts/install-tools.sh    # installs the tools (Ubuntu)
source ~/.bashrc
bash scripts/setup-vuln-app.sh   # creates ~/vuln-app with the vulnerable code
cd ~/vuln-app
```

Now run the three scans:

```bash
docker run --rm -v $(pwd):/repo zricethezav/gitleaks:latest detect --source /repo -v
semgrep scan --config auto .
docker build -t vuln-app . && trivy image --scanners vuln --severity HIGH,CRITICAL vuln-app
```

Fix the code and scan again:

```bash
cd ~/devsecops-gitleaks-semgrep-trivy
bash scripts/fix-vuln-app.sh
cd ~/vuln-app
docker run --rm -v $(pwd):/repo zricethezav/gitleaks:latest detect --source /repo -v
semgrep scan --config auto .
```

Do not run the app. It is only for scanning.

## Red vs green

This repository has two branches:

- `main`: the fixed code. The pipeline is green.
- `vulnerable`: the same repo, but with the vulnerable `app.py`, `requirements.txt`, and `Dockerfile`. The pipeline is red, because the scans find real problems.

Both branches use the same workflow, `.github/workflows/security.yml`. Only the code changes.

The file `.gitleaks.toml` allows one path only: `scripts/setup-vuln-app.sh`, because that script must contain the fake token to write the demo app. Every other file is still scanned. The default Gitleaks rules stay on.

## Important lesson

Deleting a leaked secret from the code is not enough. The old commit still contains it, and anyone can read the history. The token stays valid until you revoke it in GitHub. Always revoke first, then clean the code.

## Warning

The code in this repository is intentionally insecure. The token is fake and does not work. Nothing here should be deployed or used as a real application.

## License

MIT
