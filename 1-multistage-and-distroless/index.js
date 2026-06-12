const http = require("http");
const bcrypt = require("bcrypt");

const PORT = process.env.PORT || 3000;

const server = http.createServer(async (req, res) => {
  if (req.url === "/health") {
    res.writeHead(200, { "Content-Type": "application/json" });
    res.end(
      JSON.stringify({
        status: "ok",
        node: process.version,
        platform: process.platform,
      }),
    );
    return;
  }

  if (req.url === "/hash") {
    // Exercises the native bcrypt addon so the runtime image must carry the
    // compiled .node binary produced in the builder stage.
    const hash = await bcrypt.hash("starci", 10);
    res.writeHead(200, { "Content-Type": "application/json" });
    res.end(JSON.stringify({ hash }));
    return;
  }

  res.writeHead(404, { "Content-Type": "application/json" });
  res.end(JSON.stringify({ error: "not found" }));
});

server.listen(PORT, () => {
  console.log(`demo-app listening on :${PORT}`);
});
