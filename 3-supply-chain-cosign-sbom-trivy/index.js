const http = require("http");
const bcrypt = require("bcrypt");

const PORT = process.env.PORT || 3000;

// Simple HTTP server — health probe + bcrypt hash endpoint.
// Used as the demo-app image for supply chain lesson (cosign/syft/trivy).
const server = http.createServer(async (req, res) => {
  if (req.url === "/health") {
    // Health probe: admission controllers and readiness checks call this.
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
    // Exercises the native bcrypt addon — ensures the compiled .node binary
    // is correctly copied from the builder stage into the distroless runtime.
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
