import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import '../router/app_router.dart';
import 'app_logger.dart';
class NavigationHelper {
  static void safePop(BuildContext context, {String? fallbackRoute}) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(fallbackRoute ?? '/dashboard');
    }
  }
  static void safePopTo(BuildContext context, String fallbackRoute) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(fallbackRoute);
    }
  }
  static void safePopUntil(BuildContext context, String targetRoute) {
    if (context.canPop()) {
      while (context.canPop()) {
        context.pop();
        break;
      }
    } else {
      context.go(targetRoute);
    }
  }
  static void safeGo(
    String route, {
    BuildContext? context,
    bool Function()? isMounted,
  }) {
    if (context != null && (isMounted == null || isMounted())) {
      try {
        context.go(route);
        return;
      } catch (e) {
        AppLogger.d(
          '⚠️ [NAVIGATION] Failed to navigate with provided context, trying fallback: $e',
        );
      }
    }
    Future.delayed(const Duration(milliseconds: 50), () {
      _navigateWithRouter(route);
    });
  }
  static void safePush(
    String route, {
    BuildContext? context,
    bool Function()? isMounted,
  }) {
    if (context != null && (isMounted == null || isMounted())) {
      try {
        context.push(route);
        return;
      } catch (e) {
        AppLogger.d(
          '⚠️ [NAVIGATION] Failed to push with provided context, trying fallback: $e',
        );
      }
    }
    Future.delayed(const Duration(milliseconds: 50), () {
      _pushWithRouter(route);
    });
  }
  static void _navigateWithRouter(String route, {int retryCount = 0}) {
    try {
      final router = AppRouter.router;
      final navigatorKey = router.routerDelegate.navigatorKey;
      final routerContext = navigatorKey.currentContext;
      if (routerContext != null) {
        routerContext.go(route);
        AppLogger.d(
          '✅ [NAVIGATION] Successfully navigated to $route using router context',
        );
      } else {
        if (retryCount < 3) {
          AppLogger.d(
            '⚠️ [NAVIGATION] Router context not available, retrying... (attempt ${retryCount + 1}/3)',
          );
          Future.delayed(Duration(milliseconds: 100 * (retryCount + 1)), () {
            _navigateWithRouter(route, retryCount: retryCount + 1);
          });
        } else {
          AppLogger.d(
            '❌ [NAVIGATION] Failed to navigate to $route after ${retryCount + 1} attempts - no valid context available',
          );
        }
      }
    } catch (e) {
      if (retryCount < 3) {
        AppLogger.d(
          '⚠️ [NAVIGATION] Error navigating, retrying... (attempt ${retryCount + 1}/3): $e',
        );
        Future.delayed(Duration(milliseconds: 100 * (retryCount + 1)), () {
          _navigateWithRouter(route, retryCount: retryCount + 1);
        });
      } else {
        AppLogger.d(
          '❌ [NAVIGATION] Failed to navigate to $route after ${retryCount + 1} attempts: $e',
        );
      }
    }
  }
  static void _pushWithRouter(String route, {int retryCount = 0}) {
    try {
      final router = AppRouter.router;
      final navigatorKey = router.routerDelegate.navigatorKey;
      final routerContext = navigatorKey.currentContext;
      if (routerContext != null) {
        routerContext.push(route);
        AppLogger.d(
          '✅ [NAVIGATION] Successfully pushed to $route using router context',
        );
      } else {
        if (retryCount < 3) {
          AppLogger.d(
            '⚠️ [NAVIGATION] Router context not available for push, retrying... (attempt ${retryCount + 1}/3)',
          );
          Future.delayed(Duration(milliseconds: 100 * (retryCount + 1)), () {
            _pushWithRouter(route, retryCount: retryCount + 1);
          });
        } else {
          AppLogger.d(
            '❌ [NAVIGATION] Failed to push to $route after ${retryCount + 1} attempts - no valid context available',
          );
        }
      }
    } catch (e) {
      if (retryCount < 3) {
        AppLogger.d(
          '⚠️ [NAVIGATION] Error pushing, retrying... (attempt ${retryCount + 1}/3): $e',
        );
        Future.delayed(Duration(milliseconds: 100 * (retryCount + 1)), () {
          _pushWithRouter(route, retryCount: retryCount + 1);
        });
      } else {
        AppLogger.d(
          '❌ [NAVIGATION] Failed to push to $route after ${retryCount + 1} attempts: $e',
        );
      }
    }
  }
}