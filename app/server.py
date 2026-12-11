"""Serve the PPS5 interface and its Steam launcher on loopback."""
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
import json
import os
from pathlib import Path
import subprocess
import sys
from threading import Lock


HOST = "127.0.0.1:4055"
STEAM = Path("/usr/local/bin/steam")
STEAM_LAUNCHER = Path("/usr/local/bin/pps5-steam")


class SteamApp:
    def __init__(self):
        self.lock = Lock()
        self.process = None
        self.failed = False

    def status(self):
        if self.process is not None:
            result = self.process.poll()
            if result is None:
                return "running"
            self.process = None
            self.failed = result != 0
        if not os.access(STEAM, os.X_OK):
            return "unavailable"
        return "failed" if self.failed else "ready"

    def launch(self):
        state = self.status()
        if state in ("running", "unavailable"):
            return state
        if os.getuid() == 0 or 0 in (*os.getgroups(), os.getgid()):
            return "blocked"
        try:
            log = Path.home() / ".local/share/pps5/steam.log"
            with log.open("wb") as stream:
                self.process = subprocess.Popen(
                    [STEAM_LAUNCHER], stdin=subprocess.DEVNULL,
                    stdout=stream, stderr=subprocess.STDOUT,
                )
        except OSError:
            self.failed = True
            return "failed"
        return "running"


class ConsolePage(BaseHTTPRequestHandler):
    def send_payload(self, payload, content_type):
        self.send_response(200)
        self.send_header("Content-Type", content_type)
        self.send_header("Content-Length", str(len(payload)))
        self.send_header("X-Content-Type-Options", "nosniff")
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        self.wfile.write(payload)

    def do_GET(self):
        if self.headers.get("Host") != HOST:
            self.send_error(403)
        elif self.path == "/":
            self.send_payload(self.server.page, "text/html; charset=utf-8")
        elif self.path == "/api/steam":
            with self.server.steam.lock:
                state = self.server.steam.status()
            self.send_payload(json.dumps({"state": state}).encode(), "application/json")
        else:
            self.send_error(404)

    def do_POST(self):
        if (self.headers.get("Host") != HOST
                or self.headers.get("Origin") != "http://" + HOST):
            self.send_error(403)
        elif self.path != "/api/steam":
            self.send_error(404)
        else:
            with self.server.steam.lock:
                state = self.server.steam.launch()
            self.send_payload(json.dumps({"state": state}).encode(), "application/json")


if __name__ == "__main__":
    with ThreadingHTTPServer(("127.0.0.1", 4055), ConsolePage) as server:
        server.page = Path(__file__).with_name("PPS5.html").read_bytes()
        server.steam = SteamApp()
        Path(sys.argv[1]).touch()
        server.serve_forever()

