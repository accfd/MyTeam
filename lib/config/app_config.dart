import 'package:flutter/foundation.dart' show kIsWeb;

class AppConfig {
  static const String _cloudUrl = 'https://my-team-chi-jade.vercel.app/api/v1';

  static const bool _useCloud = true;

  static const int _port = 8000;

  static const String _lanIp = '192.168.100.11';

  static const bool _useAdbReverse = true;

  static String get baseUrl {
    if (_useCloud) {
      return _cloudUrl;
    }
    if (kIsWeb) {
      return 'http://localhost:$_port/api/v1';
    }
    if (_useAdbReverse) {
      return 'http://127.0.0.1:$_port/api/v1';
    }
    return 'http://$_lanIp:$_port/api/v1';
  }
}
