const mongoose = require("mongoose");

const metricSchema = new mongoose.Schema({
  serverId: {
    type: String,
    required: true,
    index: true,
  },

  cpu: {
    type: Number,
    required: true,
  },

  memory: {
    type: Number,
    required: true,
  },

  latency: {
    type: Number,
    required: true,
  },

  timestamp: {
    type: Date,
    default: Date.now,
    index: true,
  },
});

metricSchema.index({ serverId: 1, timestamp: 1 });

module.exports = mongoose.model("Metric", metricSchema);
