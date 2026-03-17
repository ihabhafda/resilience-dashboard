import 'package:socket_io_client/socket_io_client.dart' as IO;

class SocketService {
  late IO.Socket socket;

  final String serverUrl;

  SocketService({this.serverUrl = 'http://localhost:3000'});

  void connect() {
    socket = IO.io(
      serverUrl,
      IO.OptionBuilder()
          .setTransports(['websocket'])
          .enableAutoConnect()
          .build(),
    );

    socket.onConnect((_) {
      print('✅ Connected to server');
    });

    socket.onDisconnect((_) {
      print('⚠️ Disconnected from server');
    });

    socket.onConnectError((err) {
      print('❌ Connection error: $err');
    });

    socket.onError((err) {
      print('❌ Socket error: $err');
    });
  }

  void listenToMetrics(Function(List<Map<String, dynamic>>) callback) {
    socket.on('metrics', (data) {
      // نتأكد أن البيانات قائمة من الكائنات JSON
      if (data is List) {
        callback(List<Map<String, dynamic>>.from(data));
      } else {
        callback([Map<String, dynamic>.from(data)]);
      }
    });
  }

  void emitEvent(String event, dynamic data) {
    socket.emit(event, data);
  }

  void dispose() {
    socket.dispose();
  }
}
