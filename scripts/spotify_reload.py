import base64
import json
import os
import socket
import sys
import urllib.request
from urllib.parse import urlparse

# needs spotify launched with --remote-debugging-port=9222 (set in its flatpak spotify-flags.conf)
try:
  targets = json.load(urllib.request.urlopen('http://127.0.0.1:9222/json', timeout=1))
except OSError:
  sys.exit()  # spotify isn't running, nothing to reload

ws = urlparse(next((t['webSocketDebuggerUrl'] for t in targets if t['type'] == 'page'), ''))
if not ws.path:
  sys.exit()

# python has no websocket client in stdlib, so do the minimal handshake + one masked text frame by hand
with socket.create_connection((ws.hostname, ws.port), timeout=2) as s:
  key = base64.b64encode(os.urandom(16)).decode()
  s.sendall(
    f'GET {ws.path} HTTP/1.1\r\nHost: {ws.netloc}\r\nUpgrade: websocket\r\nConnection: Upgrade\r\n'
    f'Sec-WebSocket-Key: {key}\r\nSec-WebSocket-Version: 13\r\n\r\n'.encode()
  )
  if b' 101 ' not in s.recv(1024):
    sys.exit('spotify refused the devtools connection')

  payload = json.dumps({'id': 1, 'method': 'Page.reload'}).encode()
  mask = os.urandom(4)
  s.sendall(bytes([0x81, 0x80 | len(payload)]) + mask + bytes(b ^ mask[i % 4] for i, b in enumerate(payload)))
  s.recv(1024)
