# Optional still encoder. Requires Pillow; never used by the website runtime.
from http.server import HTTPServer, BaseHTTPRequestHandler
from pathlib import Path
from PIL import Image
import base64, io, json

destination=Path(__file__).resolve().parents[1] / 'assets' / 'img'
allowed={f'{pose}-{size}' for pose in ['composed','open','unify','reason','govern','resolved'] for size in ['wide','compact']}
class Handler(BaseHTTPRequestHandler):
    def do_POST(self):
        payload=json.loads(self.rfile.read(int(self.headers['Content-Length'])))
        name=payload['name']
        if name not in allowed:
            self.send_error(400); return
        picture=Image.open(io.BytesIO(base64.b64decode(payload['data'].split(',')[1])))
        ratio=picture.width/payload['width']
        rect=[round(v*ratio) for v in payload['rect']]
        picture=picture.crop(rect)
        if picture.width>1400:
            picture.thumbnail((1400,1400),Image.Resampling.LANCZOS)
        encoded=io.BytesIO()
        picture.save(encoded,'WEBP',quality=90,method=6)
        target=destination/f'continuum-{name}.webp'
        temporary=target.with_suffix('.webp.tmp')
        temporary.write_bytes(encoded.getvalue())
        temporary.replace(target)
        self.send_response(200)
        self.send_header('Access-Control-Allow-Origin','http://127.0.0.1:5173')
        self.end_headers(); self.wfile.write(b'captured')
HTTPServer(('127.0.0.1',5174),Handler).serve_forever()
