"""Minimal RFC 3161 HTTP front end for `openssl ts -reply` (dev TSA). POST / with application/timestamp-query."""

import subprocess
import tempfile
import threading
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

MAX_QUERY = 4096
LOCK = threading.Lock()  # openssl increments the serial file; one reply at a time


class Handler(BaseHTTPRequestHandler):
    def do_GET(self) -> None:
        if self.path == "/healthz":
            self._send(200, "text/plain", b"ok")
        elif self.path == "/ca.pem":
            self._send(200, "application/x-pem-file", Path("/data/ca.pem").read_bytes())
        else:
            self._send(404, "text/plain", b"not found")

    def do_POST(self) -> None:
        length = int(self.headers.get("Content-Length") or 0)
        if self.headers.get("Content-Type") != "application/timestamp-query" or not 0 < length <= MAX_QUERY:
            self._send(400, "text/plain", b"expected application/timestamp-query")
            return
        query = self.rfile.read(length)
        with tempfile.TemporaryDirectory() as d, LOCK:
            q, r = Path(d, "q.tsq"), Path(d, "r.tsr")
            q.write_bytes(query)
            res = subprocess.run(  # noqa: S603 - fixed argv, no shell
                ["openssl", "ts", "-reply", "-config", "/opt/tsa/tsa.cnf", "-queryfile", str(q), "-out", str(r)],
                capture_output=True,
                timeout=10,
                check=False,
            )
            if res.returncode != 0 or not r.exists():
                self._send(500, "text/plain", b"timestamp failed")
                return
            self._send(200, "application/timestamp-reply", r.read_bytes())

    def _send(self, code: int, ctype: str, body: bytes) -> None:
        self.send_response(code)
        self.send_header("Content-Type", ctype)
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def log_message(self, fmt: str, *args: object) -> None:  # quieter logs: method + status only
        print(f"tsa {self.command} {args[1] if len(args) > 1 else ''}", flush=True)


ThreadingHTTPServer(("0.0.0.0", 8318), Handler).serve_forever()  # noqa: S104 - container-internal port
