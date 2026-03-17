require("dotenv").config();
const http = require("http");
const { Server } = require("socket.io");

const connectDB = require("./src/config/database");
const app = require("./src/app");
const startStreaming = require("./src/sockets/socketHandler");

const ServerModel = require("./src/models/server.model");

// Seeder: يضيف السيرفرات إذا لم تكن موجودة
const seedServers = async () => {
  const count = await ServerModel.countDocuments();
  if (count === 0) {
    const servers = [
      { id: "server-1", tags: { location: "us-east", tier: "production" } },
      { id: "server-2", tags: { location: "eu-west", tier: "staging" } },
      { id: "server-3", tags: { location: "asia", tier: "dev" } },
    ];
    await ServerModel.create(servers);
    console.log("Seeded 3 servers successfully");
  }
};

const startServer = async () => {
  try {
    // الاتصال بقاعدة البيانات أولاً
    await connectDB();

    // إضافة السيرفرات في حالة عدم وجودها
    await seedServers();

    const server = http.createServer(app);

    // إعداد Socket.IO مع CORS آمن (يمكنك تعديل origin لاحقًا للإنتاج)
    const io = new Server(server, {
      cors: { origin: process.env.CLIENT_URL || "*" },
    });

    // بدء البث (streaming)
    startStreaming(io);

    // استخدام PORT من .env أو 3000 افتراضي
    const PORT = process.env.PORT || 3000;
    server.listen(PORT, () => console.log(`Server running on port ${PORT}`));
  } catch (error) {
    console.error("Failed to start server:", error);
    process.exit(1); // إنهاء السيرفر عند الفشل
  }
};

startServer();
