import 'dart:io';
import 'dart:async';
import 'dart:convert';
import 'app_logger.dart';
class PrintInterceptor {
  static IOSink? _originalStdout;
  static _ControlledStdout? _controlledStdout;
  static bool _isInitialized = false;
  static void init() {
    if (_isInitialized) return;
    try {
      _originalStdout = stdout;
      _controlledStdout = _ControlledStdout(_originalStdout!);
      _redirectStdout();
      _isInitialized = true;
    } catch (e) {
    }
  }
  static void _redirectStdout() {
  }
  static void updateFlag() {
  }
  static void restore() {
    if (!_isInitialized) return;
    _isInitialized = false;
    _controlledStdout = null;
  }
}
class _ControlledStdout implements IOSink {
  final IOSink _original;
  _ControlledStdout(this._original);
  @override
  void add(List<int> data) {
    if (AppLogger.enableDebugLogging) {
      _original.add(data);
    }
  }
  @override
  void write(Object? object) {
    if (AppLogger.enableDebugLogging) {
      _original.write(object);
    }
  }
  @override
  void writeln([Object? object = '']) {
    if (AppLogger.enableDebugLogging) {
      _original.writeln(object);
    }
  }
  @override
  void writeAll(Iterable objects, [String separator = '']) {
    if (AppLogger.enableDebugLogging) {
      _original.writeAll(objects, separator);
    }
  }
  @override
  void writeCharCode(int charCode) {
    if (AppLogger.enableDebugLogging) {
      _original.writeCharCode(charCode);
    }
  }
  @override
  void addError(Object error, [StackTrace? stackTrace]) {
    if (AppLogger.enableDebugLogging) {
      _original.addError(error, stackTrace);
    }
  }
  @override
  Future<void> close() => _original.close();
  @override
  Future<void> flush() => _original.flush();
  @override
  Future<void> get done => _original.done;
  @override
  Encoding get encoding => _original.encoding;
  @override
  set encoding(Encoding encoding) => _original.encoding = encoding;
  @override
  Future<void> addStream(Stream<List<int>> stream) {
    if (AppLogger.enableDebugLogging) {
      return _original.addStream(stream);
    }
    return Future.value();
  }
}