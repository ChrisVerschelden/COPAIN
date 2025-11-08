import os
import hashlib
import hmac
import secrets
from functools import wraps
from typing import Optional

from flask import Flask, request, jsonify, g
from flask_sqlalchemy import SQLAlchemy
from werkzeug.security import generate_password_hash, check_password_hash

# ---------------------
# Configuration
# ---------------------
DATABASE_URL = os.getenv("DATABASE_URL", "sqlite:///./app.db")
APP_SECRET = os.getenv("APP_SECRET", "change-me-to-a-secret")  # used for HMAC if needed

# ---------------------
# App + DB init
# ---------------------
app = Flask(__name__)
app.config["SQLALCHEMY_DATABASE_URI"] = DATABASE_URL
app.config["SQLALCHEMY_TRACK_MODIFICATIONS"] = False

db = SQLAlchemy(app)

# ---------------------
# Models
# ---------------------
class User(db.Model):
    id = db.Column(db.Integer, primary_key=True)
    username = db.Column(db.String(120), unique=True, nullable=False)
    # we store a hash of the API token (so if DB leaks, token strings aren't exposed)
    token_hash = db.Column(db.String(255), nullable=False)

    def check_token(self, token: str) -> bool:
        """Check token using constant-time comparison against stored hash.
           We use werkzeug's check_password_hash which is slow & safe enough for tokens.
        """
        # If you used generate_password_hash to store token_hash:
        return check_password_hash(self.token_hash, token)

# ---------------------
# Helpers
# ---------------------
def hash_token(token: str) -> str:
    """Hash tokens for storage. Uses werkzeug generate_password_hash (PBKDF2 by default)."""
    return generate_password_hash(token)

def get_token_from_request() -> Optional[str]:
    """Extract token from Authorization header or X-API-Key header."""
    auth = request.headers.get("Authorization", "")
    if auth.startswith("Bearer "):
        return auth.split(None, 1)[1].strip()
    api_key = request.headers.get("X-API-Key")
    if api_key:
        return api_key.strip()
    # optionally allow token in query param for testing (not recommended in production)
    token_q = request.args.get("api_key")
    if token_q:
        return token_q
    return None

# ---------------------
# Auth decorator
# ---------------------
def require_api_token(f):
    @wraps(f)
    def decorated(*args, **kwargs):
        token = get_token_from_request()
        if not token:
            return jsonify({"error": "missing_token"}), 401

        # Find user whose token matches (we need to check each user's token_hash).
        # For scaling, you'd index tokens differently or use a lookup table (token id).
        user = None
        # caution: iterating all users is okay for small DBs; for production use token identifier
        for u in User.query.all():
            if u.check_token(token):
                user = u
                break

        if not user:
            return jsonify({"error": "invalid_token"}), 401

        # attach user to flask.g for handlers
        g.current_user = user
        return f(*args, **kwargs)
    return decorated

# ---------------------
# Routes
# ---------------------
@app.route("/")
def index():
    return jsonify({"message": "Hello — API server is running."})

@app.route("/protected")
@require_api_token
def protected():
    user = g.current_user
    return jsonify({
        "message": f"Hello, {user.username}! You have accessed a protected route.",
        "user_id": user.id
    })

# Public route: optionally check token but not required
@app.route("/maybe-token")
def maybe_token():
    token = get_token_from_request()
    if not token:
        return jsonify({"message": "No token provided."})
    # attempt find user
    found = None
    for u in User.query.all():
        if u.check_token(token):
            found = u
            break
    if found:
        return jsonify({"message": f"Token belongs to {found.username}"})
    return jsonify({"message": "Token not recognized."}), 401


# ---------------------
# CLI helpers (for dev)
# ---------------------
def init_db():
    """Creates DB file and tables."""
    with app.app_context():
        db.create_all()
        print("Initialized database (tables created).")


def create_user(username: str, token: Optional[str] = None):
    """Create a user and returns plaintext token if created/generated."""
    with app.app_context():
        if User.query.filter_by(username=username).first():
            raise RuntimeError("username_already_exists")
        if token is None:
            token = secrets.token_urlsafe(32)
        token_hash = hash_token(token)
        user = User(username=username, token_hash=token_hash)
        db.session.add(user)
        db.session.commit()
        print(f"Created user {username} with token (plaintext shown once):\n{token}")
        return token

# Allow running simple commands from CLI: init-db, add-user
if __name__ == "__main__":
    import sys
    if len(sys.argv) >= 2:
        cmd = sys.argv[1]
        if cmd == "init-db":
            init_db()
            sys.exit(0)
        if cmd == "create-user":
            if len(sys.argv) >= 3:
                username = sys.argv[2]
            else:
                print("usage: python app.py create-user <username> [<token>]")
                sys.exit(1)
            token = sys.argv[3] if len(sys.argv) >= 4 else None
            create_user(username, token)
            sys.exit(0)
    # default: run server
    app.run(host="0.0.0.0", port=64411, debug=True)