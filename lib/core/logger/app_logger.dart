import 'package:logger/logger.dart';

final class AppLogger {
  AppLogger._();

  static final AppLogger _instance = AppLogger._();

  Logger? _logger;

  static void init({Level logLevel = Level.debug}) {
    instance._logger = Logger(
      printer: PrettyPrinter(
        methodCount: 2,
        errorMethodCount: 8,
        lineLength: 120,
        colors: true,
        printEmojis: true,
        dateTimeFormat: DateTimeFormat.dateAndTime,
      ),
      level: logLevel,
      filter: DevelopmentFilter(),
    );
  }

  static AppLogger get instance => _instance;

  static Logger get _log {
    if (instance._logger == null) {
      init();
    }
    return instance._logger!;
  }

  static void debug(dynamic message, [Object? error, StackTrace? stackTrace]) {
    _log.d(message, error: error, stackTrace: stackTrace);
  }

  static void info(dynamic message, [Object? error, StackTrace? stackTrace]) {
    _log.i(message, error: error, stackTrace: stackTrace);
  }

  static void warning(dynamic message, [Object? error, StackTrace? stackTrace]) {
    _log.w(message, error: error, stackTrace: stackTrace);
  }

  static void error(dynamic message, [Object? error, StackTrace? stackTrace]) {
    _log.e(message, error: error, stackTrace: stackTrace);
  }

  static void fatal(dynamic message, [Object? error, StackTrace? stackTrace]) {
    _log.f(message, error: error, stackTrace: stackTrace);
  }

  static void trace(dynamic message, [Object? error, StackTrace? stackTrace]) {
    _log.t(message, error: error, stackTrace: stackTrace);
  }
}
