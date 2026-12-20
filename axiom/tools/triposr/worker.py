"""Loopback-only TripoSR worker. Private data and weights live under .local.

GPU inference, CPU marching cubes via scikit-image (avoids native CUDA builds).
No model API, telemetry integration or public image host is used.
"""
import argparse
import base64
import hashlib
import hmac
import io
import json
import os
from pathlib import Path
import queue
import re
import sys
import threading
import time
import types
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

ROOT = Path(__file__).resolve().parents[3]
DATA = ROOT / '.local' / 'triposr'
SOURCE = DATA / 'source'
JOBS = DATA / 'jobs'
CONFIG = DATA / 'worker.json'
MAX_IMAGE = 7 * 1024 * 1024
MAX_GLB = 8 * 1024 * 1024
ID = re.compile(r'^[a-f0-9]{32}$')
LOCK = threading.Lock()
WORK = queue.Queue(maxsize=1)
records = {}
pipeline = None
background = None


def configure():
    DATA.mkdir(parents=True, exist_ok=True)
    JOBS.mkdir(exist_ok=True)
    # These paths are local; image pixels never go to Hugging Face.
    os.environ['HF_HOME'] = str(DATA / 'models')
    os.environ['U2NET_HOME'] = str(DATA / 'background')
    os.environ['HF_HUB_DISABLE_TELEMETRY'] = '1'
    os.environ['DO_NOT_TRACK'] = '1'
    if not CONFIG.exists():
        import secrets
        CONFIG.write_text(json.dumps({'url': 'http://127.0.0.1:8766',
                                      'token': secrets.token_urlsafe(32)}))
    return json.loads(CONFIG.read_text())


def load_model():
    global pipeline, background
    if pipeline is not None:
        return
    import torch
    import numpy as np
    from skimage.measure import marching_cubes
    if not torch.cuda.is_available():
        raise RuntimeError('CUDA unavailable; a compatible PyTorch build is required.')

    # Upstream expects torchmcubes' x/y/z vertex convention and torch outputs.
    # scikit-image returns input-array axis order; upstream then reverses axes.
    def cpu_marching_cubes(volume, threshold):
        vertices, faces, _, _ = marching_cubes(volume.cpu().numpy(), threshold)
        return (torch.from_numpy(np.ascontiguousarray(vertices[:, ::-1])),
                torch.from_numpy(np.ascontiguousarray(faces.astype(np.int64))))

    shim = types.ModuleType('torchmcubes')
    shim.marching_cubes = cpu_marching_cubes
    sys.modules['torchmcubes'] = shim
    sys.path.insert(0, str(SOURCE))
    from tsr.system import TSR
    import rembg
    pipeline = TSR.from_pretrained('stabilityai/TripoSR', 'config.yaml', 'model.ckpt')
    pipeline.renderer.set_chunk_size(4096)
    pipeline = pipeline.to('cuda').eval()
    background = rembg.new_session('u2netp', providers=['CPUExecutionProvider'])


def generate(image_bytes, destination):
    import numpy as np
    import torch
    from PIL import Image, ImageOps
    import rembg
    load_model()
    from tsr.utils import resize_foreground
    Image.MAX_IMAGE_PIXELS = 16_000_000
    image = ImageOps.exif_transpose(Image.open(io.BytesIO(image_bytes)))
    if image.width * image.height > 16_000_000:
        raise ValueError('Image is too large; use a closer crop below 16 megapixels.')
    image.thumbnail((1024, 1024))
    rgba = rembg.remove(image.convert('RGBA'), session=background)
    rgba = resize_foreground(rgba, 0.85)
    array = np.asarray(rgba).astype(np.float32) / 255.0
    rgb = array[:, :, :3] * array[:, :, 3:4] + (1 - array[:, :, 3:4]) * 0.5
    image = Image.fromarray((rgb * 255).astype(np.uint8))
    torch.cuda.reset_peak_memory_stats()
    with torch.inference_mode():
        codes = pipeline([image], device='cuda')
        mesh = pipeline.extract_mesh(codes, True, resolution=128)[0]
    if not len(mesh.faces) or len(mesh.faces) > 100_000:
        raise ValueError('Generated geometry is empty or exceeds the preview limit.')
    glb = mesh.export(file_type='glb')
    if len(glb) > MAX_GLB or glb[:4] != b'glTF':
        raise ValueError('Generated model exceeds the preview size limit.')
    destination.write_bytes(glb)
    return {'triangles': len(mesh.faces), 'bytes': len(glb),
            'peakGpuMb': round(torch.cuda.max_memory_allocated() / 1024**2),
            'engine': 'TripoSR / GPU inference / CPU marching cubes / grid128'}


def process():
    while True:
        job_id, image = WORK.get()
        start = time.monotonic()
        with LOCK:
            records[job_id].update(status='running', message='Generating the approximation locally.')
        try:
            result = generate(image, JOBS / f'{job_id}.glb')
            with LOCK:
                records[job_id].update(result, status='ready', message='AI-generated approximation',
                                       seconds=round(time.monotonic() - start, 2))
        except Exception as error:
            # Log type only: never include image bodies, file content or tokens.
            print(f'Generation failed: {type(error).__name__}', flush=True)
            message = ('GPU memory exhausted. Close other GPU apps and retry.'
                       if 'out of memory' in str(error).lower()
                       else 'Local generation failed. Check worker setup and retry.')
            with LOCK:
                records[job_id].update(status='failed', message=message)
        finally:
            WORK.task_done()


class Handler(BaseHTTPRequestHandler):
    token = ''

    def log_message(self, *_):
        pass

    def send(self, status, value, mime='application/json'):
        body = json.dumps(value).encode() if mime == 'application/json' else value
        self.send_response(status)
        self.send_header('Content-Type', mime)
        self.send_header('Content-Length', str(len(body)))
        self.send_header('Cache-Control', 'no-store')
        self.end_headers()
        self.wfile.write(body)

    def authorized(self):
        return hmac.compare_digest(self.headers.get('Authorization', ''), 'Bearer ' + self.token)

    def do_GET(self):
        if not self.authorized():
            return self.send(401, {'error': 'unauthorized'})
        if self.path == '/health':
            return self.send(200, {'available': True, 'warm': pipeline is not None})
        match = re.fullmatch(r'/jobs/([a-f0-9]{32})(/result)?', self.path)
        if not match:
            return self.send(404, {'error': 'not_found'})
        job_id = match[1]
        with LOCK:
            record = dict(records.get(job_id, {}))
        if not record:
            return self.send(404, {'error': 'worker_restarted'})
        if match[2]:
            path = JOBS / f'{job_id}.glb'
            if record.get('status') != 'ready' or not path.exists():
                return self.send(409, {'error': 'not_ready'})
            return self.send(200, path.read_bytes(), 'model/gltf-binary')
        self.send(200, record)

    def do_POST(self):
        if not self.authorized():
            return self.send(401, {'error': 'unauthorized'})
        if self.path != '/jobs':
            return self.send(404, {'error': 'not_found'})
        try:
            size = int(self.headers.get('Content-Length', '0'))
            if size <= 0 or size > 10 * 1024 * 1024:
                return self.send(413, {'error': 'too_large'})
            value = json.loads(self.rfile.read(size))
            job_id = value['id']
            if not isinstance(job_id, str) or not ID.fullmatch(job_id):
                raise ValueError('id')
            image = base64.b64decode(value['image'], validate=True)
            if not image or len(image) > MAX_IMAGE:
                raise ValueError('image')
            digest = hashlib.sha256(image).hexdigest()
            with LOCK:
                old = records.get(job_id)
                if old:
                    return self.send(200 if old['digest'] == digest else 409, old)
                if len(records) >= 32:
                    return self.send(429, {'error': 'restart_worker_to_clear_jobs'})
                records[job_id] = {'status': 'queued', 'message': 'Waiting for the local GPU.', 'digest': digest}
                try:
                    WORK.put_nowait((job_id, image))
                except queue.Full:
                    del records[job_id]
                    return self.send(429, {'error': 'busy'})
            self.send(202, {'status': 'queued'})
        except (ValueError, KeyError, TypeError):
            self.send(400, {'error': 'invalid_request'})


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('--self-test', type=Path)
    args = parser.parse_args()
    config = configure()
    if args.self_test:
        start = time.monotonic()
        result = generate(args.self_test.read_bytes(), JOBS / 'self-test.glb')
        print(json.dumps({**result, 'seconds': round(time.monotonic() - start, 2)}))
    else:
        Handler.token = config['token']
        threading.Thread(target=process, daemon=True).start()
        print('AXIOM TripoSR worker: http://127.0.0.1:8766 (private)', flush=True)
        ThreadingHTTPServer(('127.0.0.1', 8766), Handler).serve_forever()
