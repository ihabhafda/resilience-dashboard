const Metric = require("../models/metric.model");

exports.getMetricsSince = async (req, res) => {
  try {
    const since = req.query.since;

    if (!since) {
      return res.status(400).json({
        message: "Missing 'since' query parameter",
      });
    }

    const sinceDate = new Date(since);

    const metrics = await Metric.find({
      timestamp: { $gt: sinceDate },
    })
      .sort({ timestamp: 1 })
      .limit(10000);

    res.json(metrics);
  } catch (error) {
    console.error("Error fetching metrics:", error);

    res.status(500).json({
      message: "Server error",
    });
  }
};
