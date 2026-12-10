"""Serve only the bundled PPS5 interface on the local machine."""
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
import sys


class ConsolePage(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path != "/":
            self.send_error(404)
            return
        self.send_response(200)
        self.send_header("Content-Type", "text/html; charset=utf-8")
        self.send_header("Content-Length", str(len(PAGE)))
        self.send_header("X-Content-Type-Options", "nosniff")
        self.end_headers()
        self.wfile.write(PAGE)


if __name__ == "__main__":
    PAGE = Path(__file__).with_name("PPS5.html").read_bytes()
    with ThreadingHTTPServer(("127.0.0.1", 4055), ConsolePage) as server:
        Path(sys.argv[1]).touch()
        server.serve_forever()

