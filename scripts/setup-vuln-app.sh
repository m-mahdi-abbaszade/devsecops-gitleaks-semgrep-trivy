#!/usr/bin/env bash
set -e

# Create ~/vuln-app with the intentionally vulnerable files.
# This script never deletes anything.

TARGET="$HOME/vuln-app"

if [ -e "$TARGET" ]; then
  echo "Error: $TARGET already exists. This script will not delete it."
  echo "Remove or rename it yourself, then run this script again."
  exit 1
fi

mkdir -p "$TARGET"
cd "$TARGET"

cat > app.py <<'EOF'
import sqlite3
from flask import Flask, request

app = Flask(__name__)
GITHUB_TOKEN = "ghp_1a2B3c4D5e6F7g8H9i0J1k2L3m4N5o6P7q8R"  # hardcoded secret (fake)

@app.route("/user")
def get_user():
    name = request.args.get("name")
    db = sqlite3.connect("users.db")
    query = f"SELECT * FROM users WHERE name = '{name}'"  # SQL injection
    return str(db.execute(query).fetchall())

if __name__ == "__main__":
    app.run(host="0.0.0.0", debug=True)
EOF

cat > requirements.txt <<'EOF'
flask==1.1.1
jinja2==2.10.1
markupsafe==2.0.1
itsdangerous==2.0.1
werkzeug==1.0.1
EOF

cat > Dockerfile <<'EOF'
FROM python:3.8-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install -r requirements.txt
COPY app.py .
CMD ["python", "app.py"]
EOF

git init -q
git config user.name "demo"
git config user.email "demo@example.com"
git add .
git commit -q -m "initial commit"

echo "Done. The vulnerable app is in $TARGET"
echo "Do not run it. It is only for scanning."
