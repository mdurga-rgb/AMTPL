import 'dart:collection';
class RateLimiter {
  static final Map<String, Queue<DateTime>> _requestHistory = {};
  static const int defaultMaxRequests = 5;
  static const int defaultWindowSeconds = 60;
  static bool checkRateLimit(
    String key, {
    int maxRequests = defaultMaxRequests,
    int windowSeconds = defaultWindowSeconds,
  }) {
    final now = DateTime.now();
    final windowStart = now.subtract(Duration(seconds: windowSeconds));
    final history = _requestHistory.putIfAbsent(key, () => Queue<DateTime>());
    while (history.isNotEmpty && history.first.isBefore(windowStart)) {
      history.removeFirst();
    }
    if (history.length >= maxRequests) {
      return false;
    }
    history.add(now);
    if (history.length > maxRequests * 2) {
      while (history.length > maxRequests) {
        history.removeFirst();
      }
    }
    return true;
  }
  static int getRemainingRequests(
    String key, {
    int maxRequests = defaultMaxRequests,
    int windowSeconds = defaultWindowSeconds,
  }) {
    final now = DateTime.now();
    final windowStart = now.subtract(Duration(seconds: windowSeconds));
    final history = _requestHistory[key];
    if (history == null) {
      return maxRequests;
    }
    while (history.isNotEmpty && history.first.isBefore(windowStart)) {
      history.removeFirst();
    }
    return maxRequests - history.length;
  }
  static int getRetryAfter(
    String key, {
    int windowSeconds = defaultWindowSeconds,
  }) {
    final history = _requestHistory[key];
    if (history == null || history.isEmpty) {
      return 0;
    }
    final now = DateTime.now();
    final windowStart = now.subtract(Duration(seconds: windowSeconds));
    while (history.isNotEmpty && history.first.isBefore(windowStart)) {
      history.removeFirst();
    }
    if (history.isEmpty) {
      return 0;
    }
    final oldestRequest = history.first;
    final expiresAt = oldestRequest.add(Duration(seconds: windowSeconds));
    final retryAfter = expiresAt.difference(now).inSeconds;
    return retryAfter > 0 ? retryAfter : 0;
  }
  static void clearKey(String key) {
    _requestHistory.remove(key);
  }
  static void clearAll() {
    _requestHistory.clear();
  }
  static Map<String, dynamic> getStatus(
    String key, {
    int maxRequests = defaultMaxRequests,
    int windowSeconds = defaultWindowSeconds,
  }) {
    final remaining = getRemainingRequests(
      key,
      maxRequests: maxRequests,
      windowSeconds: windowSeconds,
    );
    final retryAfter = getRetryAfter(key, windowSeconds: windowSeconds);
    return {
      'key': key,
      'remaining': remaining,
      'maxRequests': maxRequests,
      'windowSeconds': windowSeconds,
      'retryAfter': retryAfter,
      'isAllowed': remaining > 0,
    };
  }
}