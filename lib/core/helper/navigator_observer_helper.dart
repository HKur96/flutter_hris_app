import 'package:flutter/material.dart';

class NavigatorObserverHelper extends NavigatorObserver {
  String? currentRoute;

  @override
  void didPush(Route route, Route? previousRoute) {
    super.didPush(route, previousRoute);

    currentRoute = route.settings.name;
    debugPrint('Current route: $currentRoute');
  }

  @override
  void didPop(Route route, Route? previousRoute) {
    super.didPop(route, previousRoute);

    currentRoute = previousRoute?.settings.name;
    debugPrint('Current route: $currentRoute');
  }

  @override
  void didReplace({
    Route? newRoute,
    Route? oldRoute,
  }) {
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);

    currentRoute = newRoute?.settings.name;
    debugPrint('Current route: $currentRoute');
  }
}