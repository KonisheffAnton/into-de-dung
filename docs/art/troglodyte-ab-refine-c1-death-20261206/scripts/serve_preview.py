from http.server import ThreadingHTTPServer,SimpleHTTPRequestHandler
from functools import partial
from pathlib import Path
import json
R=Path(__file__).resolve().parent
s=ThreadingHTTPServer(('127.0.0.1',0),partial(SimpleHTTPRequestHandler,directory=str(R/'preview')))
u=f'http://127.0.0.1:{s.server_port}/'
(R/'server.json').write_text(json.dumps({'url':u}),encoding='utf-8')
print(u,flush=True)
s.serve_forever()
