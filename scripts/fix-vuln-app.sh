#!/usr/bin/env bash
set -e

# Replace the vulnerable files in ~/vuln-app with the fixed versions.
# This script never deletes anything.

TARGET="$HOME/vuln-app"

if [ ! -d "$TARGET" ]; then
  echo "Error: $TARGET does not exist. Run scripts/setup-vuln-app.sh first."
  exit 1
fi

cd "$TARGET"

cat > app.py <<'EOF'
import os
import sqlite3
from flask import Flask, request

app = Flask(__name__)
GITHUB_TOKEN = os.environ.get("GITHUB_TOKEN")  # loaded from environment

@app.route("/user")
def get_user():
    name = request.args.get("name")
    db = sqlite3.connect("users.db")
    rows = db.execute("SELECT * FROM users WHERE name = ?", (name,)).fetchall()
    return str(rows)

if __name__ == "__main__":
    app.run(host="127.0.0.1", debug=False)
EOF

cat > requirements.txt <<'EOF'
flask>=3.0.3
EOF

cat > Dockerfile <<'EOF'
FROM python:3.12-slim
WORKDIR /app
RUN apt-get update && apt-get upgrade -y && rm -rf /var/lib/apt/lists/*
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY app.py .
RUN useradd -m appuser
USER appuser
CMD ["python", "app.py"]
EOF

git add .
git commit -q -m "fix security issues"

echo "Done. The files in $TARGET are fixed and committed."
echo "Now scan again: docker run --rm -v \$(pwd):/repo zricethezav/gitleaks:latest detect --source /repo -v"
