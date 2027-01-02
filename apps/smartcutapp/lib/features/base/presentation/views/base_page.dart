import 'package:deevotics_one/core/auth/company_access.dart';
import 'package:deevotics_one/gen/assets.gen.dart';
import 'package:dio/dio.dart';

import 'package:deevotics_one/core/auth/role_access.dart';
import 'package:deevotics_one/core/core.dart';
import 'package:deevotics_one/core/core_injection.dart';
import 'package:deevotics_one/core/network/interceptors/auth_interceptor.dart';
import 'package:deevotics_one/shared/shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_side_menu/flutter_side_menu.dart';

class BasePage extends BaseStatefulScreen {
  const BasePage({super.key, required this.child, this.platform = false});
  final bool platform;

  final Widget child;

  @override
  BaseState<BasePage> createState() => _BasePageState();
}

class _BasePageState extends BaseState<BasePage> {
  bool _canPop = false;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget buildResponsive(BuildContext context, ScreenType screenType) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      key: _scaffoldKey,
      drawer: screenType == ScreenType.mobile
          ? DrawerWidget(isMobileDrawer: true, platform: widget.platform)
          : null,
      body: Row(
        children: [
          if (screenType != ScreenType.mobile)
            DrawerWidget(isMobileDrawer: false, platform: widget.platform),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ListenableBuilder(
                  listenable: router.routerDelegate,
                  builder: (context, _) =>
                      _pageHeader(context, router.state.uri.path, screenType),
                ),
                Expanded(
                  child: NotificationListener<NavigationNotification>(
                    onNotification: (_) {
                      // The route delegate changes before the nested navigator
                      // finishes applying its new page stack.
                      final canPop = router.canPop();
                      if (_canPop != canPop) setState(() => _canPop = canPop);
                      return false;
                    },
                    child: widget.child,
                  ),
                ),
                if (screenType != ScreenType.mobile) ...[
                  const SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.only(left: 16),
                    child: Text(
                      AppBrand.copyright,
                      style: AppTextStyle.labelSmall.copyWith(
                        color: AppColors.primaryColor.withValues(alpha: 0.5),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _pageHeader(BuildContext context, String path, ScreenType screenType) {
    final dialogParentPath = _dialogParentPath(path);
    final headerPath = dialogParentPath ?? path;
    final title = _titleForPath(headerPath);
    final parentPath = _parentPath(headerPath);
    final showBack = dialogParentPath != null
        ? parentPath != null
        : _canPop || parentPath != null;
    final isMobile = screenType == ScreenType.mobile;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 8 : 16, vertical: 6),
      decoration: const BoxDecoration(
        color: AppColors.surfaceColor,
        border: Border(bottom: BorderSide(color: AppColors.borderColor)),
      ),
      child: Row(
        children: [
          if (showBack) ...[
            IconButton(
              tooltip: 'Back',
              onPressed: () {
                final canPop = router.canPop();
                if (_isOrderOptimizationsPath(headerPath) && canPop) {
                  router.pop();
                } else if (_isOrderOptimizationsPath(headerPath)) {
                  const OptimizationWorkspacePageRoute().go(context);
                } else if (canPop) {
                  router.pop();
                } else if (parentPath != null) {
                  router.go(parentPath);
                }
              },
              icon: const Icon(Icons.arrow_back_rounded),
              color: AppColors.primaryColor,
            ),
            const SizedBox(width: 8),
          ] else if (isMobile) ...[
            IconButton(
              tooltip: 'Open navigation menu',
              onPressed: () => _scaffoldKey.currentState?.openDrawer(),
              icon: const Icon(Icons.menu_rounded),
              style: IconButton.styleFrom(
                foregroundColor: AppColors.primaryColor,
                backgroundColor: AppColors.primaryColor.withValues(alpha: .08),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSize.borderRadius),
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyle.titleXSmall.copyWith(
                color: AppColors.primaryColor,
              ),
            ),
          ),
          const SizedBox(width: 12),
          _notificationIcon(),
          const SizedBox(width: 12),
          AccountInfoWidget(compact: true, platform: widget.platform),
        ],
      ),
    );
  }

  Widget _notificationIcon() {
    return Semantics(
      label: 'Notifications',
      child: SizedBox(
        width: 32,
        height: 36,
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            Icon(
              Icons.notifications_none_rounded,
              size: 30,
              color: AppColors.primaryColor,
            ),
            Positioned(
              top: 3,
              right: 3,
              child: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: const Color(0xFFE53935),
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.surfaceColor, width: 1.5),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String? _dialogParentPath(String path) {
    final segments = Uri.parse(path).pathSegments;
    if (segments.isEmpty) return null;

    const dialogRoutes = {
      'create-order',
      'create-shipment',
      'add-item',
      'upload-items',
      'add-part',
      'create-customer',
      'create-project',
      'add-project',
      'add-inventories',
      'add-user',
      'add-warehouse',
      'add-factory',
      'add-company',
    };
    const routesWithTrailingPathParameter = {
      'add-item',
      'upload-items',
      'add-part',
    };

    final routeSegmentIndex = segments.length - 1;
    final lastSegment = segments[routeSegmentIndex];
    if (dialogRoutes.contains(lastSegment)) return _parentPath(path);

    if (segments.length >= 2) {
      final parentSegment = segments[segments.length - 2];
      if (routesWithTrailingPathParameter.contains(parentSegment)) {
        return _parentPath(path);
      }
    }

    return null;
  }

  String? _parentPath(String path) {
    final segments = Uri.parse(path).pathSegments;
    if (segments.length <= 1) return null;
    if (segments.first == 'platform' && segments.length == 2) return null;
    if (_isOrderOptimizationsPath(path)) return '/optimization-workspace';

    const parameterizedRoutes = {
      'quotation-detail',
      'order-detail',
      'add-item',
      'upload-items',
      'item-detail',
      'add-part',
      'part-detail',
      'optimizations',
      'layout-view',
      'customer-detail',
      'project-detail',
      'shipment-detail',
      'inventories-detail',
      'warehouse-detail',
    };

    final removeCount =
        parameterizedRoutes.contains(segments[segments.length - 2]) ? 2 : 1;
    final parentSegments = segments.take(segments.length - removeCount);
    return parentSegments.isEmpty ? '/' : '/${parentSegments.join('/')}';
  }

  bool _isOrderOptimizationsPath(String path) {
    final segments = Uri.parse(path).pathSegments;
    return segments.length == 2 && segments.first == 'optimizations';
  }

  String _titleForPath(String path) {
    final segments = Uri.parse(path).pathSegments;
    if (segments.isEmpty) return 'Dashboard';
    if (segments.first == 'platform') {
      if (segments.length == 3 &&
          segments[1] == 'companies' &&
          segments.last != 'add-company') {
        return 'Company Details';
      }
      return const {
            'dashboard': 'Dashboard',
            'companies': 'Companies',
            'users': 'Company Users',
            'factories': 'Company Factories',
            'subscription-plans': 'Subscription Plans',
            'subscriptions': 'Company Subscriptions',
            'invoices': 'Invoices',
            'payments': 'Payments',
            'settings': 'Settings',
            'add-company': 'Company',
            'add-user': 'Company User',
          }[segments.last] ??
          'Platform';
    }

    if (segments.last == 'create-package') {
      final extra = router.state.extra;
      return extra is Map && extra['packageId'] != null
          ? 'Edit Package'
          : 'New Package';
    }

    const nestedTitles = <String, String>{
      'quotation-detail': 'Quotation Details',
      'order-detail': 'Order Details',
      'create-quotation': 'New Quotation',
      'edit-quotation': 'Edit Quotation',
      'create-order': 'New Order',
      'add-item': 'Add Item',
      'upload-items': 'Upload Items',
      'item-detail': 'Item Details',
      'add-part': 'Add Part',
      'part-detail': 'Part Details',
      'optimizations': 'Order Optimizations',
      'layout-view': 'Sheet Viewer',
      'customer-detail': 'Customer Details',
      'create-customer': 'New Customer',
      'create-project': 'New Project',
      'add-project': 'Add Project',
      'project-detail': 'Project Details',
      'create-shipment': 'New Shipment',
      'shipment-detail': 'Shipment Details',
      'add-inventories': 'New Inventory',
      'inventories-detail': 'Inventory Details',
      'add-user': 'New User',
      'add-warehouse': 'New Warehouse',
      'warehouse-detail': 'Warehouse Details',
      'add-factory': 'New Factory',
      'add-company': 'New Company',
      'boards': 'Boards',
    };
    for (final segment in segments.reversed) {
      final title = nestedTitles[segment];
      if (title != null) return title;
    }

    return switch (segments.first) {
      'quotations' => 'Quotations',
      'orders' => 'Orders',
      'customers' => 'Customers',
      'projects' => 'Projects',
      'shipments' => 'Shipments',
      'inventories' => 'Inventory',
      'inventory-transactions' => 'Stock history',
      'sheets' => 'Physical sheets',
      'optimization-workspace' => 'Optimizations',
      'materials' => 'Materials',
      'hardwares' => 'Hardware',
      'users' => 'Users',
      'ware-houses' => 'Warehouses',
      'factories' => 'Factories',
      'machines' => 'Machines',
      'companies' => 'Companies',
      'process-types' => 'Process types',
      'settings' => 'Settings',
      'subscription-management' => 'Subscriptions',
      'subscription-plans' => 'Subscription Plans',
      'company-subscriptions' => 'Company Subscriptions',
      'my-subscription' => 'My Subscription',
      _ => 'Dashboard',
    };
  }
}

class DrawerWidget extends StatefulWidget {
  const DrawerWidget({
    super.key,
    this.isMobileDrawer = false,
    this.platform = false,
  });
  final bool platform;

  final bool isMobileDrawer;

  @override
  State<DrawerWidget> createState() => _DrawerWidgetState();
}

class _DrawerWidgetState extends State<DrawerWidget> {
  final _controller = SideMenuController();
  UserRole? _role;
  @override
  void initState() {
    super.initState();
    router.routeInformationProvider.addListener(_onRouteChanged);
    if (!widget.platform) {
      _loadRole();
      companyAccess.addListener(_accessChanged);
    }
  }

  @override
  void dispose() {
    router.routeInformationProvider.removeListener(_onRouteChanged);
    companyAccess.removeListener(_accessChanged);
    super.dispose();
  }

  void _onRouteChanged() {
    if (!mounted) return;
    setState(() {});
  }

  void _accessChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _loadRole() async {
    final storage = sl<FlutterSecureStorage>();
    final value = await storage.read(key: 'auth_user_role');
    final role = userRoleFromApi(value);
    if (!mounted) return;
    setState(() => _role = role);
  }

  bool _canAccess(String module) {
    final role = _role;
    if (role == null || !companyAccess.allows(module)) return false;
    if (module == 'my-subscription') return role == UserRole.admin;
    return canAccessModule(
      role,
      module == 'materials' || module == 'hardwares' ? 'inventory' : module,
    );
  }

  String get _currentRouteSegment {
    final segments = router.routeInformationProvider.value.uri.pathSegments;
    if (widget.platform && segments.length > 1) return segments[1];
    return segments.isEmpty ? '' : segments.first;
  }

  List<_DrawerGroup> _platformGroups() {
    _DrawerLink link(String path, String label, IconData icon) => _DrawerLink(
      path,
      label,
      icon,
      () => router.go('/platform/$path'),
      routeKey: path,
    );
    return [
      _DrawerGroup('Platform', [
        link('dashboard', 'Dashboard', Icons.home),
        link('companies', 'Companies', Icons.business),
      ]),
      _DrawerGroup('Subscription', [
        link('subscription-plans', 'Subscription Plans', Icons.sell_outlined),
        link(
          'subscriptions',
          'Company Subscriptions',
          Icons.card_membership_outlined,
        ),
        link('payments', 'Payments', Icons.payments_outlined),
        link('invoices', 'Invoices', Icons.receipt_long_outlined),
      ]),
      _DrawerGroup('Account', [link('settings', 'Settings', Icons.settings)]),
    ];
  }

  List<_DrawerGroup> _navigationGroups() => widget.platform
      ? _platformGroups()
      : [
              _DrawerGroup('Workspace', [
                _DrawerLink(
                  'dashboard',
                  'Dashboard',
                  Icons.home,
                  () => DashboardPageRoute().go(context),
                  routeKey: 'dashboard',
                ),
                _DrawerLink(
                  'quotations',
                  'Quotations',
                  Icons.request_quote_outlined,
                  () => QuotationsRoute().go(context),
                  routeKey: 'quotations',
                ),
                _DrawerLink(
                  'orders',
                  'Orders',
                  Icons.receipt_long_outlined,
                  () => OrdersPageRoute().go(context),
                  routeKey: 'orders',
                ),
                _DrawerLink(
                  'customers',
                  'Customers',
                  Icons.people,
                  () => CustomersPageRoute().go(context),
                  routeKey: 'customers',
                ),
                _DrawerLink(
                  'projects',
                  'Projects',
                  Icons.work,
                  () => ProjectsPageRoute().go(context),
                  routeKey: 'projects',
                ),
              ]),
              _DrawerGroup('Production', [
                _DrawerLink(
                  'processTypes',
                  'Process Types',
                  Icons.account_tree_outlined,
                  () => ProcessTypesPageRoute().go(context),
                  routeKey: 'process-types',
                ),
                _DrawerLink(
                  'inventory',
                  'Inventory',
                  Icons.inventory,
                  () => InventoriesPageRoute().go(context),
                  routeKey: 'inventories',
                ),
                _DrawerLink(
                  'inventory',
                  'Stock history',
                  Icons.history,
                  () => InventoryTransactionsPageRoute().go(context),
                  routeKey: 'inventory-transactions',
                ),
                _DrawerLink(
                  'inventory',
                  'Physical sheets',
                  Icons.crop_square,
                  () => PhysicalSheetsPageRoute().go(context),
                  routeKey: 'sheets',
                ),
                _DrawerLink(
                  'production',
                  'Optimizations',
                  Icons.view_quilt_outlined,
                  () => const OptimizationWorkspacePageRoute().go(context),
                  routeKey: 'optimization-workspace',
                ),
                _DrawerLink(
                  'production',
                  'Shop Floor',
                  Icons.qr_code_scanner,
                  () => const ShopFloorPageRoute().go(context),
                  routeKey: 'shop-floor',
                ),
                _DrawerLink(
                  'materials',
                  'Materials',
                  Icons.layers_outlined,
                  () => MaterialsPageRoute().go(context),
                  routeKey: 'materials',
                ),
                _DrawerLink(
                  'hardwares',
                  'Hardware',
                  Icons.hardware_outlined,
                  () => HardwaresPageRoute().go(context),
                  routeKey: 'hardwares',
                ),
              ]),
              _DrawerGroup('Logistics', [
                _DrawerLink(
                  'warehouses',
                  'Drivers',
                  Icons.badge_outlined,
                  () => DriversPageRoute().go(context),
                  routeKey: 'drivers',
                ),
                _DrawerLink(
                  'shipments',
                  'Shipments',
                  Icons.local_shipping,
                  () => ShipmentsPageRoute().go(context),
                  routeKey: 'shipments',
                ),
                _DrawerLink(
                  'warehouses',
                  'Warehouse',
                  Icons.warehouse,
                  () => WarehousesPageRoute().go(context),
                  routeKey: 'ware-houses',
                ),
              ]),
              _DrawerGroup('Administration', [
                _DrawerLink(
                  'users',
                  'Users',
                  Icons.people,
                  () => UsersPageRoute().go(context),
                  routeKey: 'users',
                ),
                _DrawerLink(
                  'factories',
                  'Factories',
                  Icons.precision_manufacturing_outlined,
                  () => FactoriesPageRoute().go(context),
                  routeKey: 'factories',
                ),
                _DrawerLink(
                  'factories',
                  'Machines',
                  Icons.settings_input_component_outlined,
                  () => const MachinesPageRoute().go(context),
                  routeKey: 'machines',
                ),
                _DrawerLink(
                  'settings',
                  'Settings',
                  Icons.settings,
                  () => SettingsPageRoute().go(context),
                  routeKey: 'settings',
                ),
              ]),
              _DrawerGroup('Account', [
                _DrawerLink(
                  'my-subscription',
                  'My Subscription',
                  Icons.receipt_long_outlined,
                  () => const MySubscriptionPageRoute().go(context),
                  routeKey: 'my-subscription',
                ),
              ]),
            ]
            .map(
              (group) => group.withLinks(
                group.links.where((link) => _canAccess(link.module)).toList(),
              ),
            )
            .where((group) => group.links.isNotEmpty)
            .toList();

  List<SideMenuItemData> _menuItems(bool isOpen) {
    final items = <SideMenuItemData>[];
    for (final group in _navigationGroups()) {
      if (items.isNotEmpty) {
        items.add(
          SideMenuItemDataDivider(
            divider: Divider(
              height: 1,
              thickness: 1,
              color: Colors.white.withValues(alpha: 0.14),
            ),
            padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 16, 10),
          ),
        );
      }
      if (isOpen) {
        items.add(
          SideMenuItemDataTitle(
            title: group.title.toUpperCase(),
            titleStyle: AppTextStyle.labelSmall
                .responsive(context)
                .bold
                .copyWith(
                  color: Colors.white.withValues(alpha: 0.55),
                  letterSpacing: 1.1,
                ),
            padding: const EdgeInsetsDirectional.fromSTEB(18, 8, 12, 8),
          ),
        );
      }
      for (final link in group.links) {
        items.add(
          SideMenuItemDataTile(
            isSelected: link.routeKey == _currentRouteSegment,
            onTap: () {
              link.onTap();
              if (widget.isMobileDrawer) Scaffold.of(context).closeDrawer();
            },
            title: link.title,
            icon: Icon(link.icon, size: 18),
            selectedIcon: Icon(link.icon, size: 18),
            hasSelectedLine: false,
            itemHeight: 44,
            margin: const EdgeInsetsDirectional.symmetric(
              horizontal: 8,
              vertical: 2,
            ),
            borderRadius: BorderRadius.circular(AppSize.borderRadius),
            tooltip: link.title,
          ),
        );
      }
    }
    return items;
  }

  Widget _header(bool isOpen) {
    if (!isOpen && !widget.isMobileDrawer) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _brandMark(),
            const SizedBox(height: 6),
            _collapseButton(isOpen: false),
          ],
        ),
      );
    }

    return Container(
      margin: const EdgeInsetsDirectional.fromSTEB(8, 12, 8, 14),
      padding: const EdgeInsetsDirectional.fromSTEB(8, 10, 6, 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: .1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _brandMark(),
              const Spacer(),
              if (isOpen && !widget.isMobileDrawer)
                _collapseButton(isOpen: true),
            ],
          ),
          const SizedBox(height: 10),
          _brandName(),
          const SizedBox(height: 4),
          _brandTagline(),
        ],
      ),
    );
  }

  Widget _brandMark() => Assets.images.smallLogo.image(
    width: 38,
    height: 38,
    semanticLabel: AppBrand.product,
  );

  Widget _brandName() => Text(
    AppBrand.product,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: AppTextStyle.labelMedium
        .responsive(context)
        .bold
        .copyWith(color: AppColors.white, letterSpacing: .1),
  );

  Widget _brandTagline() => Text(
    AppBrand.tagline,
    maxLines: 2,
    overflow: TextOverflow.ellipsis,
    style: AppTextStyle.labelSmall
        .responsive(context)
        .regular
        .copyWith(color: AppColors.white.withValues(alpha: 0.7), height: 1.3),
  );

  Widget _collapseButton({required bool isOpen}) => IconButton(
    tooltip: isOpen ? 'Collapse navigation' : 'Expand navigation',
    onPressed: _controller.toggle,
    constraints: const BoxConstraints.tightFor(width: 36, height: 36),
    padding: EdgeInsets.zero,
    style: IconButton.styleFrom(
      foregroundColor: Colors.white,
      backgroundColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSize.borderRadius),
      ),
    ),
    icon: Icon(
      isOpen ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
      size: 20,
    ),
  );

  Widget _footer(bool isOpen) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Divider(
        height: 1,
        color: Colors.white.withValues(alpha: 0.14),
        indent: 16,
        endIndent: 16,
      ),
      Container(
        height: 48,
        margin: const EdgeInsetsDirectional.fromSTEB(8, 8, 8, 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppSize.borderRadius),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(AppSize.borderRadius),
            hoverColor: scaffoldBackgroundColor,
            onTap: _logout,
            child: Row(
              children: [
                SizedBox(
                  width: 56 - 16,
                  child: const Icon(
                    Icons.logout,
                    size: 18,
                    color: Colors.white70,
                  ),
                ),
                if (isOpen)
                  Text(
                    'Logout',
                    style: AppTextStyle.labelSmall
                        .responsive(context)
                        .regular
                        .copyWith(color: Colors.white.withValues(alpha: 0.75)),
                  ),
              ],
            ),
          ),
        ),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final mobileWidth = (MediaQuery.sizeOf(context).width - 56)
        .clamp(220.0, 304.0)
        .toDouble();
    return SideMenu(
      controller: _controller,
      mode: SideMenuMode.open,
      minWidth: 56,
      maxWidth: widget.isMobileDrawer ? mobileWidth : 200,
      hasResizer: false,
      hasResizerToggle: false,
      backgroundColor: canvasColor,
      builder: (data) => SideMenuData(
        header: _header(data.isOpen),
        items: _menuItems(data.isOpen),
        footer: _footer(data.isOpen),
        defaultTileData: SideMenuItemTileDefaults(
          titleStyle: AppTextStyle.labelSmall
              .responsive(context)
              .regular
              .copyWith(color: Colors.white.withValues(alpha: 0.75)),
          selectedTitleStyle: AppTextStyle.labelSmall
              .responsive(context)
              .bold
              .copyWith(color: Colors.white),
          borderRadius: BorderRadius.circular(AppSize.borderRadius),
          hoverColor: scaffoldBackgroundColor,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSize.borderRadius),
          ),
          selectedDecoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(AppSize.borderRadius),
            border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
          ),
        ),
      ),
    );
  }

  Future<void> _logout() async {
    final platform = widget.platform;
    try {
      if (platform) await sl<ApiClient>().post('/api/platform/auth/logout');
    } on DioException {
      // The shared feedback interceptor reports network failures.
    } finally {
      await sl<AuthInterceptor>().clearToken(platform: platform);
      if (mounted) router.go(platform ? '/login?mode=platform' : '/login');
    }
  }
}

class _DrawerGroup {
  const _DrawerGroup(this.title, this.links);

  final String title;
  final List<_DrawerLink> links;

  _DrawerGroup withLinks(List<_DrawerLink> visibleLinks) =>
      _DrawerGroup(title, visibleLinks);
}

class _DrawerLink {
  const _DrawerLink(
    this.module,
    this.title,
    this.icon,
    this.onTap, {
    this.routeKey,
  });

  final String module;
  final String title;
  final IconData icon;
  final VoidCallback onTap;
  final String? routeKey;
}

const canvasColor = AppColors.primaryNavy;
final scaffoldBackgroundColor = AppColors.secondaryColor.withValues(alpha: 0.2);
const white = Colors.white;
final actionColor = AppColors.secondaryColor.withValues(alpha: 0.6);
final divider = Divider(color: white.withValues(alpha: 0.3), height: 1);
