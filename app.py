"""Prison Management System - Flask backend entry point.

Run locally:  python app.py
"""
import logging
import os

from flask import Flask

from auth import init_auth 
from errors import register_error_handlers
from routes import register_routes

try:
    from config_example import SECRET_KEY as _FILE_SECRET
except ImportError:
    _FILE_SECRET = None


def create_app():
    app = Flask(__name__)
    logging.basicConfig(level=logging.INFO,
                        format="%(asctime)s %(levelname)s %(name)s: %(message)s")

    secret = os.environ.get("SECRET_KEY") or _FILE_SECRET
    if not secret:
        app.logger.warning("No SECRET_KEY set; using a random one (sessions reset on restart).")
        secret = os.urandom(24)
    app.secret_key = secret
    app.config["MAX_CONTENT_LENGTH"] = 1_000_000  # forms are tiny; reject huge bodies

    register_error_handlers(app)
    register_routes(app)
    init_auth(app)
    return app


app = create_app()

if __name__ == "__main__":
    # Debug reloads on save. Set FLASK_DEBUG=0 for anything but local work.
    app.run(host="127.0.0.1", port=5000, debug=os.environ.get("FLASK_DEBUG", "1") == "1")
