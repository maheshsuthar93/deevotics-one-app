import 'package:deevotics_one/core/auth/company_access.dart';

import '../../features/quotations/presentation/views/quotations_page.dart';

import 'package:deevotics_one/core/auth/role_access.dart';

import '../../features/dashboard/presentation/views/quotation_dashboard.dart';

import 'package:deevotics_one/core/router/dialog.dart';
import 'package:deevotics_one/features/customer_detail/customer_detail.dart';
import 'package:deevotics_one/features/features.dart';
import 'package:deevotics_one/features/materials/data/models/material_model.dart';
import 'package:deevotics_one/features/orders/data/models/order_model.dart';
import 'package:deevotics_one/features/warehouses/data/models/warehouse_model.dart';
import 'package:deevotics_one/shared/data/model/company_model.dart';
import 'package:deevotics_one/shared/data/model/user_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:go_router/go_router.dart';

import '../enums/enums.dart';
import '../core_injection.dart';
import '../network/api_client.dart';
import '../network/interceptors/auth_interceptor.dart';
import '../../features/subscription_management/presentation/widgets/super_admin_dashboard_panel.dart';
import '../../features/companies/presentation/views/platform_pages.dart';
import '../../features/subscription_management/presentation/views/platform_billing_page.dart';

part 'app_routes.dart';

part 'auth_routes.dart';

part 'route_config.g.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final router = GoRouter(
  initialLocation: "/login",
  debugLogDiagnostics: true,
  routes: [
    GoRoute(path: '/', redirect: (_, _) => '/dashboard'),
    GoRoute(path: '/platform', redirect: (_, _) => '/platform/dashboard'),
    ...$appRoutes,
  ],
  navigatorKey: _rootNavigatorKey,
  redirect: (_, state) async {
    final path = state.uri.path;
    if (path == '/login' || path == '/forgot-password') return null;
    final auth = sl<AuthInterceptor>();
    if (path == '/platform' || path.startsWith('/platform/')) {
      if (!auth.hasSession(true)) return '/login?mode=platform';
      try {
        final response = await sl<ApiClient>().get('/api/platform/auth/me');
        if (response.data['data']['role'] == 'SUPER_ADMIN') return null;
      } catch (_) {
        // Failed verification must never open a platform route.
      }
      return '/login?mode=platform';
    }
    if (!auth.hasSession(false)) return '/login';
    final role = userRoleFromApi(
      await const FlutterSecureStorage().read(key: 'auth_user_role'),
    );
    if (role == null) return '/login';
    if (path.startsWith('/subscription-dialog/')) {
      return role == UserRole.admin ? null : '/dashboard';
    }
    companyAccess.canViewQuotes = canAccessModule(role, 'quotations');
    await companyAccess.refresh(sl<ApiClient>());
    if (!companyAccess.allows(moduleForPath(path))) return '/dashboard';
    final segments = state.uri.pathSegments;
    final isWritePage = segments.any(
      (segment) =>
          segment.startsWith('create-') ||
          segment.startsWith('add-') ||
          segment.startsWith('upload-'),
    );
    final action = isWritePage ? 'create' : 'read';
    if (!canPerformModule(role, moduleForPath(path), action)) {
      return '/dashboard';
    }
    return null;
  },
);
