import 'package:cloud_firestore/cloud_firestore.dart';

class ConnectivityService {
  static bool _isOnline = true;
  static bool get isOnline => _isOnline;

  // Check Firebase connectivity
  static Future<bool> checkFirebaseConnectivity() async {
    try {
      await FirebaseFirestore.instance
          .collection('_connectivity_test')
          .limit(1)
          .get();
      _isOnline = true;
      return true;
    } catch (e) {
      _isOnline = false;
      return false;
    }
  }

  // Retry operation with exponential backoff
  static Future<T?> retryOperation<T>(
    Future<T> Function() operation, {
    int maxRetries = 3,
    Duration initialDelay = const Duration(seconds: 1),
  }) async {
    int retries = 0;
    Duration delay = initialDelay;

    while (retries < maxRetries) {
      try {
        return await operation();
      } catch (e) {
        retries++;
        if (retries >= maxRetries) {
          print('Operation failed after $maxRetries retries: $e');
          return null;
        }
        
        print('Retry $retries/$maxRetries after ${delay.inSeconds}s...');
        await Future.delayed(delay);
        delay = Duration(seconds: delay.inSeconds * 2);
      }
    }
    return null;
  }
}
