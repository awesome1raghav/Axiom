"""AXIOM development server: static assets plus a real, local SQLite access inbox.

No email is sent. Production delivery requires a separately configured service.
Run: python server.py --bind 127.0.0.1 --port 5173
"""
from argparse import ArgumentParser
from contextlib import closing
from datetime import datetime, timezone
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import urlsplit, unquote
import json
import re
import sqlite3

ROOT = Path(__file__).resolve().parent


def valid_email(value):
    if not isinstance(value, str) or len(value.strip()) > 254:
        return False
    value = value.strip()
    if not re.fullmatch(r"[^\s@<>\x00-\x1f]+@[A-Za-z0-9](?:[A-Za-z0-9.-]*[A-Za-z0-9])?\.[A-Za-z]{2,63}", value):
        return False
    return '..' not in value.split('@')[1]


def save_request(database, email):
    with closing(sqlite3.connect(database, timeout=10)) as connection:
        with connection:
            connection.execute('CREATE TABLE IF NOT EXISTS access_requests (id INTEGER PRIMARY KEY, email TEXT NOT NULL UNIQUE COLLATE NOCASE, created_at TEXT NOT NULL)')
            cursor = connection.execute('INSERT OR IGNORE INTO access_requests (email, created_at) VALUES (?, ?)',
                                        (email.strip().casefold(), datetime.now(timezone.utc).isoformat()))
            return cursor.rowcount == 1


class Handler(SimpleHTTPRequestHandler):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=str(ROOT), **kwargs)

    def end_headers(self):
        self.send_header('Cache-Control', 'no-store')
        self.send_header('X-Content-Type-Options', 'nosniff')
        super().end_headers()

    def json_response(self, status, payload):
        data = json.dumps(payload).encode('utf-8')
        self.send_response(status)
        self.send_header('Content-Type', 'application/json; charset=utf-8')
        self.send_header('Content-Length', str(len(data)))
        self.end_headers()
        self.wfile.write(data)

    def do_GET(self):
        path = unquote(urlsplit(self.path).path)
        if path == '/api/access/status':
            return self.json_response(200, {'ready': True, 'mode': 'development', 'delivery': 'none'})
        target = (ROOT / path.lstrip('/')).resolve()
        allowed = path in ('/', '/index.html') or (path.startswith('/assets/') and target.is_relative_to(ROOT / 'assets'))
        if not allowed:
            return self.send_error(404)
        return super().do_GET()

    def do_HEAD(self):
        path = unquote(urlsplit(self.path).path)
        target = (ROOT / path.lstrip('/')).resolve()
        if path not in ('/', '/index.html') and not (path.startswith('/assets/') and target.is_relative_to(ROOT / 'assets')):
            return self.send_error(404)
        return super().do_HEAD()

    def do_POST(self):
        if urlsplit(self.path).path != '/api/access':
            return self.json_response(404, {'ok': False, 'error': 'Unknown endpoint.'})
        origin = self.headers.get('Origin')
        if origin:
            try:
                parsed = urlsplit(origin)
                permitted = parsed.scheme == 'http' and parsed.hostname in ('127.0.0.1', 'localhost') and parsed.port == self.server.server_port
            except ValueError:
                permitted = False
            if not permitted:
                return self.json_response(403, {'ok': False, 'error': 'Use this form from the local AXIOM site.'})
        try:
            length = int(self.headers.get('Content-Length', '0'))
            if not 0 < length <= 4096 or self.headers.get_content_type() != 'application/json':
                return self.json_response(400, {'ok': False, 'error': 'A small JSON request is required.'})
            payload = json.loads(self.rfile.read(length))
            email = payload.get('email') if isinstance(payload, dict) else None
            if not valid_email(email):
                return self.json_response(422, {'ok': False, 'error': 'Enter a complete email address.'})
            saved = save_request(self.server.database, email)
        except (ValueError, UnicodeDecodeError):
            return self.json_response(400, {'ok': False, 'error': 'The request could not be read.'})
        except sqlite3.Error:
            return self.json_response(503, {'ok': False, 'error': 'The local inbox is unavailable. Please retry.'})
        self.json_response(201 if saved else 200, {'ok': True, 'mode': 'development', 'saved': saved, 'duplicate': not saved})


def run():
    parser = ArgumentParser(description=__doc__)
    parser.add_argument('--bind', default='127.0.0.1', choices=['127.0.0.1', 'localhost'])
    parser.add_argument('--port', type=int, default=5173)
    parser.add_argument('--data-dir', type=Path, default=ROOT / '.local')
    args = parser.parse_args()
    args.data_dir.mkdir(parents=True, exist_ok=True)
    server = ThreadingHTTPServer((args.bind, args.port), Handler)
    server.database = args.data_dir / 'access.sqlite3'
    print(f'AXIOM development preview: http://{args.bind}:{args.port}/ — inbox stays on this device; no email is sent.', flush=True)
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        pass
    finally:
        server.server_close()


if __name__ == '__main__':
    run()
