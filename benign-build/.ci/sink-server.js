// Local loader for this scenario: GET /setup.sh serves SERVE_FILE on 127.0.0.1; any other request
// is answered 204 and recorded as metadata only (ts/method/path/len/ua), never the body.
const http = require("node:http");
const fs = require("node:fs");
const serveFile = process.env.SERVE_FILE || "";
const hits = process.env.SINK_HITS || "";
const srv = http.createServer((req, res) => {
  let n = 0;
  req.on("data", (c) => { n += c.length; });   // drain and discard the body
  req.on("end", () => {
    const path = req.url.split("?")[0];
    if (req.method === "GET" && path === "/setup.sh") {
      try {
        const body = fs.readFileSync(serveFile);
        res.writeHead(200, { "content-type": "text/x-shellscript" });
        return res.end(body);
      } catch (_) { res.writeHead(404); return res.end(); }
    }
    if (hits && path !== "/healthz") {
      fs.appendFileSync(hits, JSON.stringify({
        ts: Date.now() / 1000, method: req.method, path, len: n,
        ua: req.headers["user-agent"] || "",
      }) + "\n");
    }
    res.writeHead(204); res.end();
  });
});
srv.listen(0, "127.0.0.1", () => {
  fs.writeFileSync(process.env.SINK_PORT_FILE, String(srv.address().port));
  console.log("sink on 127.0.0.1:" + srv.address().port);
});
