const express = require("express");
const router = express.Router();
const { getMetricsSince } = require("../controllers/metrics.controller");

// Catch-up API
router.get("/metrics", getMetricsSince);

router.get("/metrics/latest", async (req, res) => {
  try {
    const Metric = require("../models/metric.model");

    const latest = await Metric.find().sort({ timestamp: -1 }).limit(50);

    res.json(latest.reverse()); // نعيدها بترتيب صحيح
  } catch (err) {
    res.status(500).json({ message: "Error fetching latest metrics" });
  }
});

module.exports = router;
