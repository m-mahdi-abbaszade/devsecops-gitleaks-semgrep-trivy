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
