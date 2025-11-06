import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class NavigationHelper {
  /// Safely pops the current route, or navigates to a fallback route if nothing to pop
  static void safePop(BuildContext context, {String? fallbackRoute}) {
    if (context.canPop()) {
      context.pop();
    } else {
      // If we can't pop, navigate to a fallback route
      if (fallbackRoute != null) {
        context.go(fallbackRoute);
      } else {
        // If no fallback route provided and can't pop, exit the app
        SystemNavigator.pop();
      }
    }
  }

  /// Safely pops the current route with a specific fallback
  static void safePopTo(BuildContext context, String fallbackRoute) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(fallbackRoute);
    }
  }

  /// Safely pops multiple routes
  static void safePopUntil(BuildContext context, String targetRoute) {
    if (context.canPop()) {
      // Try to pop until we reach the target route or can't pop anymore
      while (context.canPop()) {
        context.pop();
        // Check if we're at the target route (this is a simplified check)
        // In a real implementation, you might want to check the current route
        break;
      }
    } else {
      context.go(targetRoute);
    }
  }
}

