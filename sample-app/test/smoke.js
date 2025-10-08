const http = require('http');
const { spawn } = require('child_process');

const server = spawn(process.execPath, ['app.js'], { stdio: ['ignore', 'pipe', 'pipe'] });

let ready = false;
let gotResponse = false;
let timeoutId;

function tryProbe() {
  if (gotResponse) return;
  const req = http.get('http://127.0.0.1:3000/healthz', (res) => {
    gotResponse = true;
    console.log('status', res.statusCode);
    cleanup(res.statusCode === 200 ? 0 : 2);
  });
  req.on('error', () => {
    // Retry shortly until timeout
    if (!gotResponse) setTimeout(tryProbe, 200);
  });
}

function cleanup(code) {
  clearTimeout(timeoutId);
  if (!server.killed) server.kill();
  // Give a moment for process to exit gracefully
  setTimeout(() => process.exit(code), 100);
}

server.stdout.on('data', (buf) => {
  const line = buf.toString();
  if (!ready && line.includes('Server listening on port')) {
    ready = true;
    tryProbe();
  }
});

server.on('error', (err) => {
  console.error('server spawn error', err.message);
  cleanup(4);
});

server.on('exit', (code) => {
  if (!gotResponse) {
    console.error('server exited before health check, code:', code);
    cleanup(5);
  }
});

// Fallback: if no ready log after 3s, still attempt probes
setTimeout(() => {
  if (!ready) tryProbe();
}, 300);

// Global timeout to avoid hanging CI
timeoutId = setTimeout(() => {
  console.error('smoke test timeout');
  cleanup(6);
}, 10000);


