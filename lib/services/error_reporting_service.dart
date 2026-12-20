/// 🚨 WELTENBIBLIOTHEK - ERROR REPORTING SERVICE
/// Centralized error tracking and reporting
/// Features: Error logging, crash reports, user feedback, analytics
library;

import '../config/api_config.dart';
import 'update_service.dart';

import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Service for tracking and reporting app errors
class ErrorReportingService {
  static final ErrorReportingService _instance =
      ErrorReportingService._internal();
  factory ErrorReportingService() => _instance;
  ErrorReportingService._internal();

  // Error storage
  final List<ErrorReport> _errorHistory = [];
  static const int maxErrorHistory = 100;

  // Error reporting endpoint (Cloudflare Worker)
  String get _errorEndpoint => '${ApiConfig.workerUrl}/errors/report';

  bool _isInitialized = false;

  /// Initialize error reporting
  Future<void> initialize() async {
    if (_isInitialized) return;

    // The handlers live in ErrorBoundary and end in [reportError].
    _isInitialized = true;

    if (kDebugMode) {
      debugPrint('✅ ErrorReporting: Initialized');
    }
  }

  /// Report an error
  Future<void> reportError({
    required Object error,
    StackTrace? stackTrace,
    String? context,
    String? library,
    Map<String, dynamic>? additionalData,
    bool fatal = false,
  }) async {
    try {
      final errorReport = ErrorReport(
        error: error.toString(),
        library: library,
        stackTrace: stackTrace?.toString(),
        context: context,
        additionalData: additionalData,
        fatal: fatal,
        timestamp: DateTime.now(),
      );

      // Add to history
      _errorHistory.add(errorReport);
      if (_errorHistory.length > maxErrorHistory) {
        _errorHistory.removeAt(0);
      }

      // Log to console in debug mode
      if (kDebugMode) {
        debugPrint('🚨 ErrorReport: ${errorReport.error}');
        if (errorReport.stackTrace != null) {
          debugPrint('Stack: ${errorReport.stackTrace}');
        }
      }

      // Once per error and start of the app, and never a flood.
      if (kDebugMode || !worthSending(errorReport.error)) return;
      unawaited(_sendErrorToBackend(errorReport));
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ ErrorReporting: Failed to report error - $e');
      }
    }
  }

  final _sent = <String>{};

  /// False for a phone without internet and for an error that this start
  /// of the app has already sent.
  @visibleForTesting
  bool worthSending(String error) {
    if (error.trim().isEmpty || _offline.hasMatch(error)) return false;
    if (_sent.length >= 20) return false;
    final key = error.replaceAll(RegExp(r'\d+'), '#');
    return _sent.add(key.length > 120 ? key.substring(0, 120) : key);
  }

  static final _offline = RegExp(
      r'SocketException|Failed host lookup|Connection (closed|reset|refused)|'
      r'Network is unreachable|HandshakeException|TimeoutException');

  /// Send error to backend
  Future<void> _sendErrorToBackend(ErrorReport report) async {
    try {
      final response = await http
          .post(
            Uri.parse(_errorEndpoint),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(report.toJson()),
          )
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        if (kDebugMode) {
          debugPrint('✅ ErrorReporting: Error sent to backend');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ ErrorReporting: Failed to send error to backend - $e');
      }
    }
  }

  /// Report a custom message
  void reportMessage(
    String message, {
    String? context,
    Map<String, dynamic>? data,
  }) {
    reportError(
      error: message,
      context: context,
      additionalData: data,
      fatal: false,
    );
  }

  /// Report a warning
  void reportWarning(
    String warning, {
    String? context,
    Map<String, dynamic>? data,
  }) {
    if (kDebugMode) {
      debugPrint('⚠️ Warning: $warning');
    }

    reportError(
      error: 'WARNING: $warning',
      context: context,
      additionalData: data,
      fatal: false,
    );
  }

  /// Report network error
  void reportNetworkError(
    String endpoint,
    int? statusCode,
    String? message,
  ) {
    reportError(
      error: 'Network Error: $endpoint',
      context: 'HTTP Request',
      additionalData: {
        'endpoint': endpoint,
        'status_code': statusCode,
        'message': message,
      },
      fatal: false,
    );
  }

  /// Get error history
  List<ErrorReport> getErrorHistory({int? limit}) {
    if (limit == null) return List.from(_errorHistory);

    final startIndex =
        _errorHistory.length > limit ? _errorHistory.length - limit : 0;
    return _errorHistory.sublist(startIndex);
  }

  /// Clear error history
  void clearHistory() {
    _errorHistory.clear();

    if (kDebugMode) {
      debugPrint('🗑️ ErrorReporting: History cleared');
    }
  }

  /// Get error statistics
  Map<String, dynamic> getStatistics() {
    final totalErrors = _errorHistory.length;
    final fatalErrors = _errorHistory.where((e) => e.fatal).length;
    final recentErrors = _errorHistory
        .where((e) => e.timestamp
            .isAfter(DateTime.now().subtract(const Duration(hours: 24))))
        .length;

    return {
      'total_errors': totalErrors,
      'fatal_errors': fatalErrors,
      'recent_errors_24h': recentErrors,
      'non_fatal_errors': totalErrors - fatalErrors,
    };
  }

  /// Export error history as JSON
  String exportErrorHistory() {
    final data = _errorHistory.map((e) => e.toJson()).toList();
    return jsonEncode(data);
  }
}

/// Error report data class
class ErrorReport {
  final String error;
  final String? stackTrace;
  final String? context;
  final String? library;
  final Map<String, dynamic>? additionalData;
  final bool fatal;
  final DateTime timestamp;

  ErrorReport({
    required this.error,
    this.stackTrace,
    this.context,
    this.library,
    this.additionalData,
    required this.fatal,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() {
    return {
      'error': error,
      'stack_trace': stackTrace,
      'context': context,
      'library': library,
      'additional_data': additionalData,
      'fatal': fatal,
      'timestamp': timestamp.toIso8601String(),
      'platform': defaultTargetPlatform.name,
      'app_version': UpdateService.currentAppVersion,
      'build_stamp': UpdateService.buildStamp,
    };
  }

  factory ErrorReport.fromJson(Map<String, dynamic> json) {
    return ErrorReport(
      error: json['error'] as String,
      stackTrace: json['stack_trace'] as String?,
      context: json['context'] as String?,
      additionalData: json['additional_data'] as Map<String, dynamic>?,
      fatal: json['fatal'] as bool,
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }
}

/// Extension for easy error reporting
extension ErrorReportingExtension on Object {
  /// Report this object as an error
  void report({
    StackTrace? stackTrace,
    String? context,
    Map<String, dynamic>? data,
  }) {
    ErrorReportingService().reportError(
      error: this,
      stackTrace: stackTrace,
      context: context,
      additionalData: data,
    );
  }
}
