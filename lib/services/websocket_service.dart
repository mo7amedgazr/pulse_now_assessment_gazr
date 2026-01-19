import 'dart:async';
import 'dart:convert';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../utils/constants.dart';
import '../utils/errors.dart';

/// Service to manage WebSocket connection for real-time market data.
class WebSocketService {
  WebSocketChannel? _channel;
  StreamController<Map<String, dynamic>>? _controller;

  /// Stream of parsed market data updates.
  Stream<Map<String, dynamic>>? get stream => _controller?.stream;

  /// Connect to WebSocket and broadcast incoming market data.
  void connect() {
    _controller = StreamController<Map<String, dynamic>>.broadcast();
    try {
      _channel = WebSocketChannel.connect(Uri.parse(AppConstants.wsUrl));
      _channel!.stream.listen(
        (message) {
          try {
            // Try to decode as JSON; ignore if not a Map or lacks 'symbol'
            final data = json.decode(message);
            if (data is Map<String, dynamic> && data.containsKey('symbol')) {
              _controller?.add(data);
            } else {
              // Not a market update (could be ping, ack, etc.), ignore silently
              // Optionally, print or log ignored messages for debugging:
              // debugPrint('Ignored WebSocket message: $message');
            }
          } catch (e) {
            // Ignore parse errors for non-JSON or malformed messages (ping/pong, etc.)
            // Optionally, print/log for debugging:
            // debugPrint('WebSocket parse error (ignored): $e');
          }
        },
        onError: (error) {
          _controller?.addError(WebSocketException('WebSocket error: $error'));
        },
        onDone: () {
          _controller?.close();
        },
        cancelOnError: true,
      );
    } catch (e) {
      _controller?.addError(WebSocketException('WebSocket connection failed: $e'));
    }
  }

  /// Disconnect from WebSocket and close the stream.
  void disconnect() {
    _channel?.sink.close();
    _controller?.close();
  }
}
