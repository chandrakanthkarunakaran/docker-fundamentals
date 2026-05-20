import io
import os
from datetime import datetime, timezone

import redis
from flask import Flask
from PIL import Image, ImageDraw

app = Flask(__name__)

REDIS_HOST = os.environ.get("REDIS_HOST", "localhost")
REDIS_PORT = int(os.environ.get("REDIS_PORT", 6379))
APP_TITLE = os.environ.get("APP_TITLE", "Docker Fundamentals")

# Path inside the container — bind-mounted to ./logs/ on the host via compose.
LOG_FILE = "/app/logs/visits.log"

r = redis.Redis(host=REDIS_HOST, port=REDIS_PORT, decode_responses=True)

os.makedirs("/app/logs", exist_ok=True)


def append_log(count):
    timestamp = datetime.now(timezone.utc).strftime("%Y-%m-%d %H:%M:%S UTC")
    with open(LOG_FILE, "a") as f:
        f.write(f"{timestamp} | visit #{count}\n")


@app.route("/")
def index():
    count = r.incr("visits")
    append_log(count)
    return f"""
    <html>
      <body style="font-family:sans-serif;text-align:center;padding:60px">
        <h1>{APP_TITLE}</h1>
        <p>This page has been visited <strong>{count}</strong> time(s).</p>
        <p>Redis host: <code>{REDIS_HOST}:{REDIS_PORT}</code></p>
        <p>
          <a href="/health">Health check</a> &nbsp;|&nbsp;
          <a href="/badge">Visit badge (PNG)</a> &nbsp;|&nbsp;
          <a href="/logs">View visit log</a>
        </p>
      </body>
    </html>
    """


@app.route("/logs")
def view_logs():
    try:
        with open(LOG_FILE) as f:
            lines = f.readlines()
        rows = "".join(f"<tr><td>{line.strip()}</td></tr>" for line in lines)
        return f"""
        <html>
          <body style="font-family:sans-serif;padding:40px">
            <h2>Visit log — written inside container, read from host volume</h2>
            <p>File path inside container: <code>{LOG_FILE}</code><br>
               Host path: <code>./logs/visits.log</code></p>
            <table border="1" cellpadding="6" cellspacing="0">{rows}</table>
            <p><a href="/">Back</a></p>
          </body>
        </html>
        """
    except FileNotFoundError:
        return "<p>No log entries yet. <a href='/'>Visit the home page first.</a></p>"


@app.route("/badge")
def badge():
    count = r.get("visits") or "0"
    img = Image.new("RGB", (240, 70), color=(30, 144, 255))
    draw = ImageDraw.Draw(img)
    draw.text((15, 25), f"Visits: {count}", fill="white")
    buf = io.BytesIO()
    img.save(buf, format="PNG")
    buf.seek(0)
    return buf.getvalue(), 200, {"Content-Type": "image/png"}


@app.route("/health")
def health():
    try:
        r.ping()
        return {"status": "ok", "redis": "connected"}, 200
    except Exception as e:
        return {"status": "error", "redis": str(e)}, 500


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
