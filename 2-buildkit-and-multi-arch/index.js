// Simple Express server with bcrypt to exercise a native compiled addon.
// bcrypt forces npm to compile a .node binary, which makes cache mount and
// cross-arch build behaviour visible (QEMU must emulate the compile step when
// building linux/arm64 on an amd64 host).
const http = require("http");
const bcrypt = require("bcrypt");

const PORT = process.env.PORT || 3000;

const server = http.createServer(async (req, res) => {
  // Health-check: used by Flow 2 to confirm the pulled arm64 image starts.
  if (req.url === "/health") {
    res.writeHead(200, { "Content-Type": "application/json" });
    res.end(
      JSON.stringify({
        status: "ok",
        node: process.version,
        // process.arch reflects the architecture the Node binary was built for,
        // NOT the host kernel arch — useful to confirm arm64 vs amd64 binary.
        arch: process.arch,
        platform: process.platform,
      }),
    );
    return;
  }

  // Hash endpoint: exercises bcrypt native addon so the runtime image must
  // carry the compiled .node binary produced in the builder stage.
  if (req.url === "/hash") {
    const hash = await bcrypt.hash("starci", 10);
    res.writeHead(200, { "Content-Type": "application/json" });
    res.end(JSON.stringify({ hash }));
    return;
  }

  res.writeHead(404, { "Content-Type": "application/json" });
  res.end(JSON.stringify({ error: "not found" }));
});

server.listen(PORT, () => {
  // Log the arch at startup so lab participants can see it in docker logs.
  console.log(`demo-app listening on :${PORT} (arch=${process.arch})`);
});
