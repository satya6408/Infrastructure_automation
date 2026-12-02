from flask import Flask, jsonify
import socket
import os

app = Flask(__name__)

@app.route("/")
def home():
    return jsonify({
        "application": "Infrastructure Monitoring Project",
        "status": "running",
        "server": socket.gethostname()
    })

@app.route("/health")
def health():
    return jsonify({
        "status": "healthy",
        "server": socket.gethostname()
    }), 200

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8000)
