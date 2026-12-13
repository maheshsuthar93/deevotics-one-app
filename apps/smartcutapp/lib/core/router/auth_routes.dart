part of 'route_config.dart';

@TypedGoRoute<LoginPageRoute>(path: '/login')
@immutable
class LoginPageRoute extends GoRouteData with $LoginPageRoute {
  const LoginPageRoute({this.mode});
  final String? mode;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return LoginPage(key: ValueKey(mode), platform: mode == 'platform');
  }
}
