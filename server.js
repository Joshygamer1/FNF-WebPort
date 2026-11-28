const http = require('http');
const fs = require('fs');
const p = require('path');

const PORT = 8021;

const m = {
  '.html': 'text/html',
  '.js': 'application/javascript',
  '.wasm': 'application/wasm',
  '.css': 'text/css',
  '.json': 'application/json',
  '.png': 'image/png',
  '.jpg': 'image/jpeg',
  '.svg': 'image/svg+xml',
  '.mp3': 'audio/mpeg',
  '.ogg': 'audio/ogg',
  '.wav': 'audio/wav',
  '.mp4': 'video/mp4',
  '.webm': 'video/webm',
  '.ogv': 'video/ogg',
  '.pck': 'application/octet-stream',
  '.data': 'application/octet-stream'
};

function log(status, url) {
  const t = new Date().toLocaleTimeString();
  console.log(t + '  ' + status + '  ' + url);
}

http.createServer((req, res) => {
  let u = decodeURIComponent(req.url.split('?')[0]);
  let f = p.join(__dirname, u === '/' ? 'index.html' : u);

  if (fs.existsSync(f) && fs.statSync(f).isDirectory()) {
    f = p.join(f, 'index.html');
  }

  fs.stat(f, (err, stat) => {
    if (err || !stat.isFile()) {
      log(404, u + '   <-- NOT FOUND');
      res.writeHead(404);
      return res.end('Not found');
    }

    const headers = {
      'Content-Type': m[p.extname(f).toLowerCase()] || 'application/octet-stream',
      'Accept-Ranges': 'bytes',
      'Cross-Origin-Opener-Policy': 'same-origin',
      'Cross-Origin-Embedder-Policy': 'require-corp'
    };

    const range = req.headers.range;
    if (range) {
      const match = /bytes=(\d*)-(\d*)/.exec(range);
      let start = match[1] ? parseInt(match[1], 10) : 0;
      let end = match[2] ? parseInt(match[2], 10) : stat.size - 1;

      if (!match[1] && match[2]) {
        start = stat.size - parseInt(match[2], 10);
        end = stat.size - 1;
      }

      if (start >= stat.size || end >= stat.size || start > end) {
        log(416, u + '   <-- BAD RANGE');
        res.writeHead(416, { 'Content-Range': 'bytes */' + stat.size });
        return res.end();
      }

      headers['Content-Range'] = 'bytes ' + start + '-' + end + '/' + stat.size;
      headers['Content-Length'] = end - start + 1;
      log(206, u + '   (bytes ' + start + '-' + end + ')');
      res.writeHead(206, headers);
      fs.createReadStream(f, { start, end }).pipe(res);
    } else {
      headers['Content-Length'] = stat.size;
      log(200, u);
      res.writeHead(200, headers);
      fs.createReadStream(f).pipe(res);
    }
  });
}).listen(PORT, () => {
  console.log('FNF server running on port ' + PORT);
  console.log('Every file the game asks for will show up below.');
});