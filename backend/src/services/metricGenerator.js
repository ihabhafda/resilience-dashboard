const Metric = require("../models/metric.model");

const generateMetric = (serverId) => {
  return {
    serverId,
    cpu: Math.random() * 100,
    memory: Math.random() * 100,
    latency: Math.random() * 200,
    timestamp: new Date(),
  };
};

const generateMetricsForServers = async (servers) => {
  const metrics = servers.map((server) => generateMetric(server.name));

  // إدخال جماعي (أسرع بكثير)
  await Metric.insertMany(metrics);

  return metrics;
};

module.exports = {
  generateMetric,
  generateMetricsForServers,
};
