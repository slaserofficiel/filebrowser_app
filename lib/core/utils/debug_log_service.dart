import 'package:flutter/foundation.dart';

enum LogLevel { debug, info, warning, error }

class LogEntry {
  final String message;
  final LogLevel level;
  final DateTime timestamp;
  final String? source;

  LogEntry(this.message, this.level, {this.source})
      : timestamp = DateTime.now();

  String get formatted {
    final ms = timestamp.millisecondsSinceEpoch % 100000;
    final src = source != null ? '[$source] ' : '';
    return '${ms.toString().padLeft(5, '0')} $src$message';
  }
}

class DebugLogService {
  static final DebugLogService _instance = DebugLogService._();
  static DebugLogService get instance => _instance;

  DebugLogService._();

  final List<LogEntry> _entries = [];
  bool _enabled = true;

  List<LogEntry> get entries => List.unmodifiable(_entries);

  bool get isEnabled => _enabled;
  void setEnabled(bool value) => _enabled = value;

  void debug(String message, {String? source}) {
    if (!_enabled) return;
    _entries.add(LogEntry(message, LogLevel.debug, source: source));
    _trim();
    debugPrint('[DEBUG] ${source != null ? '[$source] ' : ''}$message');
  }

  void info(String message, {String? source}) {
    if (!_enabled) return;
    _entries.add(LogEntry(message, LogLevel.info, source: source));
    _trim();
    debugPrint('[INFO] ${source != null ? '[$source] ' : ''}$message');
  }

  void warning(String message, {String? source}) {
    if (!_enabled) return;
    _entries.add(LogEntry(message, LogLevel.warning, source: source));
    _trim();
    debugPrint('[WARN] ${source != null ? '[$source] ' : ''}$message');
  }

  void error(String message, {String? source}) {
    if (!_enabled) return;
    _entries.add(LogEntry(message, LogLevel.error, source: source));
    _trim();
    debugPrint('[ERROR] ${source != null ? '[$source] ' : ''}$message');
  }

  void clear() => _entries.clear();

  void _trim() {
    if (_entries.length > 500) {
      _entries.removeRange(0, _entries.length - 500);
    }
  }
}
