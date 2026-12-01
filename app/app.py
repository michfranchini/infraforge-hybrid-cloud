
import os
import socket
from flask import Flask, jsonify

app = Flask(__name__)


@app.route("/")
def index():
    return jsonify({
        "application": "Hybrid Cloud DevOps Lab",
        "version": os.getenv("APP_VERSION", "1.0.0"),
        "environment": os.getenv("APP_ENV", "on-premises"),
        "hostname": socket.gethostname(),
        "status": "running"
    })


@app.route("/health")
def health():
    return jsonify({"status": "healthy"}), 200
