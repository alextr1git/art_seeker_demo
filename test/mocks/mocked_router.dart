// Test router that captures the last pushed route
import 'package:art_seeker/src/navigation/router.dart';
import 'package:auto_route/auto_route.dart';

class TestRouter extends AppRouter {
  PageRouteInfo<dynamic>? lastRoute;
  @override
  Future<T?> push<T extends Object?>(
    PageRouteInfo<dynamic> route, {
    void Function(NavigationFailure p1)? onFailure,
  }) async {
    lastRoute = route;
    return null;
  }
}