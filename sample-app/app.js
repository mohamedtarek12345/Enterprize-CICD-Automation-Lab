const http = require('http');

// Use PORT from environment if provided, otherwise fall back to a non-privileged port 3000.
// Avoid using port 80 by default to prevent EACCES on systems that require elevated privileges.
const port = parseInt(process.env.PORT, 10) || 3000;

const server = http.createServer((req, res) => {
  if (req.url === '/healthz') {
    res.writeHead(200, { 'Content-Type': 'text/plain' });
    res.end('ok');
    return;
  }
  if (req.url === '/ready') {
    res.writeHead(200, { 'Content-Type': 'text/plain' });
    res.end('ready');
    return;
  }
  res.writeHead(200, { 'Content-Type': 'text/plain' });
  res.end('Hello from sample-app!');
});

server.on('error', (err) => {
  // Handle common listen errors gracefully with helpful messages.
  if (err.code === 'EACCES') {
    console.error(`Permission denied when trying to bind to port ${port}. Try running with a different PORT or elevated privileges.`);
    process.exit(1);
  } else if (err.code === 'EADDRINUSE') {
    console.error(`Port ${port} is already in use. Choose a different PORT.`);
    process.exit(1);
  } else {
    console.error('Server error:', err);
    process.exit(1);
  }
});

server.listen(port, () => console.log(`Server listening on port ${port}`));
