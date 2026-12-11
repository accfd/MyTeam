import 'dart:async';
import 'dart:io' show HandshakeException, SocketException;
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Pelacak status konektivitas global berbasis hasil request HTTP aktual.
class NetworkStatus {
  NetworkStatus._();

  static final ValueNotifier<bool> isOffline = ValueNotifier<bool>(false);

  static void markOnline() {
    if (isOffline.value) {
      isOffline.value = false;
    }
  }

  static void markOffline() {
    if (!isOffline.value) {
      isOffline.value = true;
    }
  }

  static bool isNetworkException(Object error) {
    if (error is SocketException ||
        error is TimeoutException ||
        error is HandshakeException ||
        error is http.ClientException) {
      return true;
    }
    final msg = error.toString().toLowerCase();
    return msg.contains('socketexception') ||
        msg.contains('failed host lookup') ||
        msg.contains('network is unreachable') ||
        msg.contains('connection refused') ||
        msg.contains('connection timed out') ||
        msg.contains('timed out') ||
        msg.contains('clientexception');
  }
}
