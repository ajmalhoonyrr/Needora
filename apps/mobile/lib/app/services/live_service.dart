import 'dart:async';
import 'dart:convert';

import 'package:web_socket_channel/web_socket_channel.dart';

import 'api_client.dart';

/// One WebSocket to the backend while the user is signed in.
/// Screens listen to [events] and refetch when something about their record changes,
/// e.g. `job.updated`, `chat.message`, `notification.new`, `pro.location`.
class LiveService {
  LiveService(this._api);

  final ApiClient _api;
  final _controller = StreamController<Map<String, dynamic>>.broadcast();
  WebSocketChannel? _channel;
  Timer? _ping;
  Timer? _retry;
  bool _wanted = false;

  Stream<Map<String, dynamic>> get events => _controller.stream;

  /// Only events of the given types, e.g. `on('job.updated')`.
  Stream<Map<String, dynamic>> on(String type) => events.where((e) => e['type'] == type);

  void connect() {
    _wanted = true;
    if (_channel != null || !_api.hasToken) return;
    final url = '${ApiClient.baseUrl.replaceFirst('http', 'ws')}/api/v1/ws?token=${_api.token}';
    try {
      _channel = WebSocketChannel.connect(Uri.parse(url));
    } catch (_) {
      _scheduleRetry();
      return;
    }
    _ping = Timer.periodic(const Duration(seconds: 25), (_) => _channel?.sink.add('ping'));
    _channel!.stream.listen(
      (message) {
        if (message == 'pong') return;
        try {
          final event = jsonDecode(message as String) as Map<String, dynamic>;
          _controller.add(event);
        } catch (_) {}
      },
      onDone: _closed,
      onError: (_) => _closed(),
    );
  }

  void _closed() {
    _ping?.cancel();
    _channel = null;
    _scheduleRetry();
  }

  void _scheduleRetry() {
    if (!_wanted) return;
    _retry?.cancel();
    _retry = Timer(const Duration(seconds: 4), connect);
  }

  void disconnect() {
    _wanted = false;
    _retry?.cancel();
    _ping?.cancel();
    _channel?.sink.close();
    _channel = null;
  }
}
