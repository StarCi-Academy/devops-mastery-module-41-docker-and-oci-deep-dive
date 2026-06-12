const express = require("express");

const app = express();
const port = process.env.PORT || 3000;

app.get("/", (_req, res) => {
  res.json({ status: "ok", message: "image layers and build cache demo" });
});

app.listen(port, () => {
  console.log(`demo-app listening on port ${port}`);
});
