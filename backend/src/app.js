const express = require("express");
const Metric = require("./models/metric.model");

const app = express();
app.use(express.json());

app.get("/metrics", async (req, res) => {
  const since = req.query.since ? new Date(req.query.since) : new Date(0);
  const metrics = await Metric.find({ timestamp: { $gt: since } }).sort({
    timestamp: 1,
  });
  res.json(metrics);
});

module.exports = app;
