const { generateMetricsForServers } = require("../services/metricGenerator");
const Server = require("../models/server.model");

const startStreaming = (io) => {
  setInterval(async () => {
    try {
      const servers = await Server.find();

      const metrics = await generateMetricsForServers(servers);

      io.emit("metrics", metrics);
    } catch (error) {
      console.error("Streaming error:", error);
    }
  }, 500);
};

module.exports = startStreaming;
