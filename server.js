const http = require('http');
const net = require('net');

const PORT = parseInt(process.env.PORT || '8080', 10);
const CORE_HOST = '127.0.0.1';
const CORE_PORT = parseInt(process.env.CORE_PORT || '10000', 10);
const WS_PATH = process.env.WS_PATH || '/ws';

const server = http.createServer((req, res) => {
  if (req.url === '/' || req.url === '/healthz' || req.url === '/favicon.ico') {
    res.writeHead(200, { 'content-type': 'text/plain', 'cache-control': 'no-store' });
    res.end('ok\n');
    return;
  }
  res.writeHead(404, { 'content-type': 'text/plain' });
  res.end('not found\n');
});

// Forward WebSocket upgrades on WS_PATH straight to the local core.
server.on('upgrade', (req, socket, head) => {
  if (!req.url || req.url.split('?')[0] !== WS_PATH) {
    socket.write('HTTP/1.1 404 Not Found\r\n\r\n');
    socket.destroy();
    return;
  }

  const backend = net.connect(CORE_PORT, CORE_HOST, () => {
    let raw = `${req.method} ${req.url} HTTP/1.1\r\n`;
    for (let i = 0; i < req.rawHeaders.length; i += 2) {
      raw += `${req.rawHeaders[i]}: ${req.rawHeaders[i + 1]}\r\n`;
    }
    raw += '\r\n';
    backend.write(raw);
    if (head && head.length) backend.write(head);
    socket.pipe(backend);
    backend.pipe(socket);
  });

  backend.on('error', () => socket.destroy());
  socket.on('error', () => backend.destroy());
  backend.on('close', () => socket.destroy());
  socket.on('close', () => backend.destroy());
});

server.listen(PORT, '0.0.0.0', () => {
  console.log(`edge gateway listening on :${PORT}, ws -> ${CORE_HOST}:${CORE_PORT}${WS_PATH}`);
});
