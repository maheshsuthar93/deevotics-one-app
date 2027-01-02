import 'package:deevotics_one/features/create_package/presentation/viewmodels/package_view_model.dart';

import '../../data/shipment_workflow.dart';

import 'package:deevotics_one/core/core.dart' hide MaterialType;
import 'package:deevotics_one/core/core_injection.dart';
import 'package:deevotics_one/shared/shared.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models/shipment_package_model.dart';
import '../viewmodels/shipment_detail_view_model.dart';

class ShipmentDetailPage extends BaseStatefulScreen {
  const ShipmentDetailPage({super.key, required this.shipmentId});

  final String shipmentId;

  @override
  BaseState<ShipmentDetailPage> createState() => _ShipmentDetailPageState();
}

class _ShipmentDetailPageState extends BaseState<ShipmentDetailPage> {
  late ShipmentDetailViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = sl<ShipmentDetailViewModel>();
    _viewModel.shipmentId = widget.shipmentId;
  }

  @override
  Widget buildResponsive(BuildContext context, ScreenType screenType) {
    return ChangeNotifierProvider(
      create: (_) => _viewModel..fetchShipmentDetail(),

      child: Consumer<ShipmentDetailViewModel>(
        builder: (context, viewModel, child) {
          if (viewModel.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (viewModel.error != null || viewModel.shipment == null) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(viewModel.error ?? 'Shipment unavailable'),
                  TextButton(
                    onPressed: viewModel.fetchShipmentDetail,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }
          return Scaffold(
            backgroundColor: AppColors.backgroundColor,
            body: SingleChildScrollView(
              primary: true,
              child: _buildContent(viewModel),
            ),
          );
        },
      ),
    );
  }

  String? _filter;
  final _workflow = ShipmentWorkflow(sl<ApiClient>());
  bool _busy = false;
  bool get _pending => _viewModel.shipment?.status == ShipmentStatus.pending;

  Widget _buildContent(ShipmentDetailViewModel vm) {
    final shipment = vm.shipment!;
    final packages = vm.shipmentPackages;
    final loaded = packages.where((p) => p.status == 'LOADED').length;
    final next = switch (shipment.status) {
      ShipmentStatus.pending => WorkflowAction.dispatch,
      ShipmentStatus.dispatched => WorkflowAction.transit,
      ShipmentStatus.inTransit => WorkflowAction.deliver,
      _ => null,
    };
    final blocker =
        shipment.dispatchBlocker ??
        (packages.isEmpty
            ? 'Create or assign a package.'
            : loaded != packages.length
            ? 'Load all packages before dispatch.'
            : null);
    final order = shipment.order;
    return LayoutBuilder(
      builder: (context, bounds) {
        final wide = bounds.maxWidth >= 980;
        final details = _deliveryPanel(wide);
        final list = _packages(packages, loaded);
        return AbsorbPointer(
          absorbing: _busy,
          child: Padding(
            padding: EdgeInsets.all(bounds.maxWidth < 500 ? 12 : 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 16,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 4,
                        children: [
                          Wrap(
                            spacing: 12,
                            runSpacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                shipment.shipmentNo,
                                style: Theme.of(context).textTheme.headlineSmall
                                    ?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primaryNavy,
                                    ),
                              ),
                              _badge(shipment.status.label),
                            ],
                          ),
                          Text(
                            [
                              order.customer.name,
                              ?order.orderCode,
                              ?order.project?.name,
                            ].join('  ·  '),
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: vm.fetchShipmentDetail,
                      tooltip: 'Refresh',
                      icon: const Icon(Icons.refresh),
                    ),
                    if (_pending)
                      PopupMenuButton<WorkflowAction>(
                        tooltip: 'Shipment options',
                        onSelected: (action) => _perform(action),
                        itemBuilder: (_) => [
                          const PopupMenuItem(
                            value: WorkflowAction.cancel,
                            child: Text(
                              'Cancel Shipment',
                              style: TextStyle(color: AppColors.errorColor),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
                if (_busy) const LinearProgressIndicator(minHeight: 2),
                if (shipment.status != ShipmentStatus.cancelled &&
                    shipment.status != ShipmentStatus.unknown)
                  _panel(
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 14,
                      children: [
                        _tracker(shipment.status),
                        if (next != null) ...[
                          const Divider(
                            height: 1,
                            color: AppColors.borderColor,
                          ),
                          _adaptiveRow(
                            Row(
                              children: [
                                Icon(
                                  _pending && blocker != null
                                      ? Icons.info_outline
                                      : Icons.check_circle_outline,
                                  size: 18,
                                  color: _pending && blocker != null
                                      ? AppColors.textSecondary
                                      : AppColors.accentTeal,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(switch (shipment.status) {
                                    ShipmentStatus.pending =>
                                      blocker ??
                                          'All $loaded packages loaded. Ready to dispatch.',
                                    ShipmentStatus.dispatched =>
                                      'Confirm when the vehicle is on its way.',
                                    _ => 'Confirm delivery after the customer receives the order.',
                                  }),
                                ),
                              ],
                            ),
                            FilledButton(
                              onPressed: _pending && blocker != null
                                  ? null
                                  : () => _perform(next),
                              child: Text(next.label),
                            ),
                            540,
                          ),
                        ],
                      ],
                    ),
                  ),
                if (wide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: list),
                      const SizedBox(width: 16),
                      SizedBox(width: 300, child: details),
                    ],
                  )
                else ...[
                  details,
                  list,
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _panel(Widget child) => BorderedPanel(
    margin: EdgeInsets.zero,
    child: Material(
      type: MaterialType.transparency,
      child: Padding(padding: const EdgeInsets.all(16), child: child),
    ),
  );

  Widget _adaptiveRow(Widget left, Widget right, double threshold) =>
      LayoutBuilder(
        builder: (context, size) =>
            size.maxWidth <
                threshold * MediaQuery.textScalerOf(context).scale(1)
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 10,
                children: [left, right],
              )
            : Row(
                children: [
                  Expanded(child: left),
                  const SizedBox(width: 12),
                  right,
                ],
              ),
      );

  Widget _tracker(ShipmentStatus status) {
    const stages = [
      ShipmentStatus.pending,
      ShipmentStatus.dispatched,
      ShipmentStatus.inTransit,
      ShipmentStatus.delivered,
    ];
    final current = stages.indexOf(status);
    return LayoutBuilder(
      builder: (context, size) {
        final small =
            size.maxWidth < 430 * MediaQuery.textScalerOf(context).scale(1);
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (i, stage) in stages.indexed)
              Expanded(
                child: Column(
                  spacing: 6,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Divider(
                            thickness: 2,
                            color: i == 0
                                ? Colors.transparent
                                : i <= current
                                ? AppColors.accentTeal
                                : AppColors.borderColor,
                          ),
                        ),
                        CircleAvatar(
                          radius: 13,
                          backgroundColor: i < current || current == 3
                              ? AppColors.accentTeal
                              : i == current
                              ? AppColors.primaryColor
                              : AppColors.lightNeutral,
                          child: i < current || current == 3
                              ? const Icon(
                                  Icons.check,
                                  size: 16,
                                  color: Colors.white,
                                )
                              : Text(
                                  '${i + 1}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: i == current
                                        ? Colors.white
                                        : AppColors.textSecondary,
                                  ),
                                ),
                        ),
                        Expanded(
                          child: Divider(
                            thickness: 2,
                            color: i == 3
                                ? Colors.transparent
                                : i < current
                                ? AppColors.accentTeal
                                : AppColors.borderColor,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      small
                          ? const ['Pending', 'Sent', 'Transit', 'Delivered'][i]
                          : stage.label,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: small ? 11 : 13,
                        fontWeight: i == current
                            ? FontWeight.bold
                            : FontWeight.normal,
                        color: i == current
                            ? AppColors.primaryNavy
                            : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _deliveryPanel(bool wide) {
    final s = _viewModel.shipment!;
    final heading = Text(
      'Delivery details',
      style: Theme.of(context).textTheme.titleMedium,
    );
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        _field(
          Icons.location_on_outlined,
          'Delivery address',
          _deliveryAddressLabel,
        ),
        _field(Icons.person_outline, 'Driver', s.driver?.name ?? 'Unassigned'),
        if (s.driver != null) ...[
          _field(Icons.phone_outlined, 'Phone', s.driver!.phone),
          _field(
            Icons.local_shipping_outlined,
            'Vehicle',
            s.driver!.vehicleNumber,
          ),
        ],
        if (s.deliveryInstructions?.trim().isNotEmpty == true)
          _field(Icons.notes, 'Instructions', s.deliveryInstructions!),
        if (s.dispatchDate != null)
          _field(Icons.schedule, 'Dispatched', s.dispatchDate!.toDdMMMyyyy()),
        if (s.deliveryDate != null)
          _field(
            Icons.event_available,
            'Delivered',
            s.deliveryDate!.toDdMMMyyyy(),
          ),
      ],
    );
    return wide
        ? _panel(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 16,
              children: [heading, body],
            ),
          )
        : BorderedPanel(
            margin: EdgeInsets.zero,
            child: Material(
              type: MaterialType.transparency,
              child: ExpansionTile(
                key: PageStorageKey(widget.shipmentId),
                title: heading,
                subtitle: Text(s.driver?.name ?? 'Driver unassigned'),
                childrenPadding: const EdgeInsets.all(16),
                children: [body],
              ),
            ),
          );
  }

  Widget _field(IconData icon, String label, String value) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, size: 18, color: AppColors.textSecondary),
      const SizedBox(width: 10),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 3,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
            SelectionArea(child: Text(value.isEmpty ? '—' : value)),
          ],
        ),
      ),
    ],
  );

  Widget _packages(List<ShipmentPackageModel> packages, int loaded) {
    final filtered = packages.where(
      (p) => _filter == null || p.status == _filter,
    );
    final total = packages.length;
    return _panel(
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          _adaptiveRow(
            Text('Packages', style: Theme.of(context).textTheme.titleLarge),
            _pending
                ? Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      FilledButton.icon(
                        onPressed: () => _edit(),
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Create Package'),
                      ),
                      TextButton(
                        onPressed: _assign,
                        child: const Text('Assign Existing'),
                      ),
                    ],
                  )
                : const SizedBox.shrink(),
            520,
          ),
          if (total == 0)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Column(
                spacing: 10,
                children: [
                  const Icon(
                    Icons.inventory_2_outlined,
                    size: 32,
                    color: AppColors.textSecondary,
                  ),
                  Text(
                    _pending
                        ? 'Create a package or assign one from this order.'
                        : 'No packages assigned.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          else ...[
            Text(
              '$loaded of $total loaded',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            LinearProgressIndicator(
              value: loaded / total,
              color: AppColors.accentTeal,
              backgroundColor: AppColors.lightNeutral,
              minHeight: 6,
              borderRadius: BorderRadius.circular(6),
            ),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                for (final status in [null, 'PACKING', 'PACKED', 'LOADED'])
                  ChoiceChip(
                    showCheckmark: false,
                    selected: _filter == status,
                    onSelected: (_) => setState(() => _filter = status),
                    label: Text(
                      '${_label(status)} (${status == null ? total : packages.where((p) => p.status == status).length})',
                    ),
                  ),
              ],
            ),
            if (filtered.isEmpty)
              TextButton(
                onPressed: () => setState(() => _filter = null),
                child: const Text('No matches · Show all packages'),
              ),
            for (final pkg in filtered) ...[
              const Divider(height: 1, color: AppColors.borderColor),
              _packageRow(pkg),
            ],
          ],
        ],
      ),
    );
  }

  String _label(String? status) => switch (status) {
    null => 'All',
    'PACKING' => 'Packing',
    'PACKED' => 'Packed',
    'LOADED' => 'Loaded',
    _ => status,
  };

  Widget _badge(String label) {
    final color = switch (label) {
      'Loaded' || 'Delivered' => const Color(0xFF087360),
      'Packing' || 'Pending' => const Color(0xFF945402),
      'Cancelled' => AppColors.errorColor,
      _ => AppColors.primaryColor,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(22),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _packageRow(ShipmentPackageModel pkg) {
    final pieces = pkg.itemsCount ?? 0, hardware = pkg.hardwareCount ?? 0;
    final empty = pieces + hardware == 0;
    final draft = pkg.status == 'PACKING';
    final next = switch (pkg.status) {
      'PACKING' when !empty => WorkflowAction.pack,
      'PACKED' => WorkflowAction.load,
      _ => null,
    };
    return _adaptiveRow(
      InkWell(
        onTap: () => _details(pkg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  pkg.packageCode,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                _badge(_label(pkg.status ?? 'Unknown')),
              ],
            ),
            Text(
              empty
                  ? 'Empty draft'
                  : pieces > 0
                  ? '$pieces physical ${pieces == 1 ? "piece" : "pieces"}'
                  : '$hardware hardware ${hardware == 1 ? "line" : "lines"}',
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
      Wrap(
        spacing: 4,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          TextButton(
            onPressed: () => _details(pkg),
            child: const Text('View contents'),
          ),
          if (_pending) ...[
            if (draft)
              TextButton(
                onPressed: () => _edit(pkg),
                child: const Text('Edit'),
              ),
            if (next != null)
              OutlinedButton(
                onPressed: () => _perform(next, pkg),
                child: Text(next.label),
              ),
            PopupMenuButton<WorkflowAction>(
              tooltip: 'Options for ${pkg.packageCode}',
              onSelected: (action) => _perform(action, pkg),
              itemBuilder: (_) => [
                const PopupMenuItem(
                  value: WorkflowAction.remove,
                  child: Text('Remove from Shipment'),
                ),
                if (empty && draft)
                  const PopupMenuItem(
                    value: WorkflowAction.delete,
                    child: Text(
                      'Delete Draft',
                      style: TextStyle(color: AppColors.errorColor),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
      680,
    );
  }

  void _feedback(String message) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));

  Future<void> _edit([ShipmentPackageModel? pkg]) async {
    final result = await CreatePackagePageRoute(widget.shipmentId, {
      'shipmentId': widget.shipmentId,
      'orderId': _viewModel.shipment!.orderId,
      if (pkg != null) 'packageId': pkg.id,
    }).push<String>(context);
    if (!mounted) return;
    if (result != null) {
      _filter = null;
      _feedback(result);
    }
    await _viewModel.fetchShipmentDetail();
  }

  Future<void> _guard(Future<void> Function() operation) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await operation();
    } catch (e) {
      if (mounted) {
        showApiErrorFeedback(e.toString().replaceFirst('Exception: ', ''));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _details(ShipmentPackageModel pkg) => _guard(() async {
    final vm = sl<PackageViewModel>();
    await vm.fetchPackage(pkg.id);
    final data = vm.package;
    final error = vm.error;
    vm.dispose();
    if (!mounted) return;
    if (data == null) throw Exception(error ?? 'Package unavailable');
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${pkg.packageCode} · ${data.status}'),
        scrollable: true,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            if (data.items.isEmpty && data.packageHardware.isEmpty)
              const Text('This draft is empty.'),
            for (final item in data.items) _pieceInfo(item['piece']),
            for (final line in data.packageHardware)
              Text(
                "${line['hardware']['name']} × ${line['quantity']} · ${line['warehouse']['name']}",
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  });

  Widget _pieceInfo(Map piece) => Text(
    "${piece['pieceCode']} · ${piece['part']?['orderItem']?['name'] ?? ''}\n${piece['width']} × ${piece['height']} × ${piece['thickness']}",
  );

  Future<T?> _choose<T extends Object>(String title, Map<T, String> options) =>
      showDialog<T>(
        context: context,
        builder: (ctx) => SimpleDialog(
          title: Text(title),
          children: [
            for (final entry in options.entries)
              SimpleDialogOption(
                onPressed: () => Navigator.pop(ctx, entry.key),
                child: Text(entry.value),
              ),
            SimpleDialogOption(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
          ],
        ),
      );

  Future<void> _assign() async {
    ShipmentPackageModel? selected;
    await _guard(() async {
      final options = await _workflow.unassigned(_viewModel.shipment!.orderId);
      if (!mounted) return;
      if (options.isEmpty) {
        _feedback('No unassigned packages for this order.');
        return;
      }
      selected = await _choose<ShipmentPackageModel>('Assign a package', {
        for (final pkg in options) pkg: '${pkg.packageCode} · ${pkg.status}',
      });
    });
    if (mounted && selected != null) {
      await _perform(WorkflowAction.assign, selected);
    }
  }

  Future<void> _perform(
    WorkflowAction action, [
    ShipmentPackageModel? pkg,
  ]) => _guard(() async {
    final shipment = _viewModel.shipment!;
    String? warehouse;
    String message = pkg?.packageCode ?? shipment.shipmentNo;
    if (action == WorkflowAction.load) {
      final vm = sl<PackageViewModel>();
      await vm.fetchWarehouses();
      final options = {
        for (final w in vm.warehouses)
          if (w.status == WarehouseStatus.active &&
              (shipment.factoryId == null || w.factoryId == shipment.factoryId))
            w.id: w.name,
      };
      final error = vm.error;
      vm.dispose();
      if (!mounted) return;
      if (options.isEmpty) {
        throw Exception(error ?? 'No active warehouse for this factory.');
      }
      warehouse = await _choose('Loading warehouse', options);
      if (warehouse == null || !mounted) return;
      message += ' · ${options[warehouse]}';
    }
    message += switch (action) {
      WorkflowAction.pack =>
        (pkg?.hardwareCount ?? 0) > 0
            ? '\nPacking deducts inventory and locks the contents.'
            : '\nPacking locks the contents.',
      WorkflowAction.dispatch =>
        '\nDispatch ${_viewModel.shipmentPackages.length} packages and mark the order shipped.',
      WorkflowAction.deliver =>
        '\nConfirm receipt and mark the order delivered.',
      WorkflowAction.remove => '\nThe package will remain on this order.',
      WorkflowAction.cancel =>
        '\nCancellation is final. This will not reverse inventory movements.',
      _ => '',
    };
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${action.label}?'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Go back'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(action.label),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await _workflow.apply(
        action,
        shipment.id,
        packageId: pkg?.id,
        warehouseId: warehouse,
      );
      if (mounted) {
        _filter = null;
        _feedback(
          pkg == null ? 'Shipment updated' : '${pkg.packageCode} updated',
        );
      }
    } finally {
      if (mounted) await _viewModel.fetchShipmentDetail();
    }
  });
  String get _deliveryAddressLabel => [
    _viewModel.shipment?.deliveryAddress,
    _viewModel.shipment?.deliveryAddress2,
    _viewModel.shipment?.deliveryCity,
    _viewModel.shipment?.deliveryState,
    _viewModel.shipment?.deliveryPostalCode,
    _viewModel.shipment?.deliveryCountry,
  ].whereType<String>().where((part) => part.trim().isNotEmpty).join(', ');
}
