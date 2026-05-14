import 'package:go_router/go_router.dart';

class PushNavigation {
  static GoRouter? router;

  static void goToQuoteTracking(String quoteId) {
    final r = router;
    if (r == null) {
      return;
    }
    r.go('/quotes/tracking?id=${Uri.encodeComponent(quoteId)}');
  }
}
