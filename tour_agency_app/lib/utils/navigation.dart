import 'package:flutter/material.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void handleUnauthorized() {
  navigatorKey.currentState
      ?.pushNamedAndRemoveUntil('/login', (route) => false);
}
