import 'package:deevotics_one/features/create_package/presentation/viewmodels/package_view_model.dart';

import '../../data/shipment_workflow.dart';

import 'package:deevotics_one/core/core.dart';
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
  bool _isCompactLayout = false;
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
          _isCompactLayout =
              screenType == ScreenType.mobile ||
              screenType == ScreenType.tablet;

          return Scaffold(
            backgroundColor: AppColors.backgroundColor,
            body: SingleChildScrollView(
              primary: true,
              child: switch (screenType) {
                ScreenType.mobile => _buildContent(viewModel),
                ScreenType.tablet => _buildContent(viewModel),
                ScreenType.desktop => _buildContent(viewModel),
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildContent(ShipmentDetailViewModel viewModel) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 5),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            spacing: 10,
            children: [
              if (_isCompactLayout) ...[
                _shipmentInfo(),
                _deliveryInfo(),
              ] else
                IntrinsicHeight(
                  child: Row(
                    spacing: 16,
                    children: [
                      Expanded(child: _shipmentInfo()),
                      Expanded(child: _deliveryInfo()),
                    ],
                  ),
                ),
              Divider(color: Colors.grey.withAlpha(100)),
              _workflowPanel(),
            ],
          ),
        ],
      ),
    );
  }

  final _workflow = ShipmentWorkflow(sl<ApiClient>());
  bool _busy = false;
  bool get _pending => _viewModel.shipment?.status == ShipmentStatus.pending;

  Widget _workflowPanel() {
    final shipment = _viewModel.shipment!;
    final packages = _viewModel.shipmentPackages;
    int count(String status) =>
        packages.where((p) => p.status == status).length;
    final loaded = count('LOADED');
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
    return AbsorbPointer(
      absorbing: _busy,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Packages (${packages.length})',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              if (_pending) ...[
                FilledButton.icon(
                  onPressed: () => _edit(),
                  icon: const Icon(Icons.add),
                  label: const Text('Create Package'),
                ),
                OutlinedButton(
                  onPressed: _assign,
                  child: const Text('Assign Existing'),
                ),
              ],
              IconButton(
                onPressed: _viewModel.fetchShipmentDetail,
                tooltip: 'Refresh',
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          Text(
            "${count('PACKING')} packing   •   ${count('PACKED')} packed   •   $loaded of ${packages.length} loaded",
          ),
          LinearProgressIndicator(
            value: _busy
                ? null
                : packages.isEmpty
                ? 0
                : loaded / packages.length,
          ),
          for (final pkg in packages) _packageCard(pkg),
          if (_pending && blocker != null) Text(blocker),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: 12,
            runSpacing: 8,
            children: [
              if (_pending)
                TextButton(
                  onPressed: () => _perform(WorkflowAction.cancel),
                  child: const Text('Cancel Shipment'),
                ),
              if (next != null)
                FilledButton(
                  onPressed: _pending && blocker != null
                      ? null
                      : () => _perform(next),
                  child: Text(next.label),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _packageCard(ShipmentPackageModel pkg) {
    final pieces = pkg.itemsCount ?? 0, hardware = pkg.hardwareCount ?? 0;
    final empty = pieces + hardware == 0;
    return BorderedPanel(
      color: AppColors.surfaceColor,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Icon(Icons.inventory_2_outlined),
                Text(
                  pkg.packageCode,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                _packageStatus(pkg.status ?? 'Unknown'),
                Text(
                  empty
                      ? 'Empty draft'
                      : pieces > 0
                      ? '$pieces pieces'
                      : '$hardware hardware lines',
                ),
              ],
            ),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                TextButton(
                  onPressed: () => _details(pkg),
                  child: const Text('View contents'),
                ),
                if (_pending) ...[
                  if (pkg.status == 'PACKING') ...[
                    TextButton(
                      onPressed: () => _edit(pkg),
                      child: const Text('Edit'),
                    ),
                    if (empty)
                      TextButton(
                        onPressed: () => _perform(WorkflowAction.delete, pkg),
                        child: const Text('Delete Draft'),
                      )
                    else
                      FilledButton(
                        onPressed: () => _perform(WorkflowAction.pack, pkg),
                        child: const Text('Mark as Packed'),
                      ),
                  ],
                  if (pkg.status == 'PACKED')
                    FilledButton(
                      onPressed: () => _perform(WorkflowAction.load, pkg),
                      child: const Text('Mark as Loaded'),
                    ),
                  TextButton(
                    onPressed: () => _perform(WorkflowAction.remove, pkg),
                    child: const Text('Remove from Shipment'),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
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
    if (result != null) _feedback(result);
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
        _feedback(
          pkg == null ? 'Shipment updated' : '${pkg.packageCode} updated',
        );
      }
    } finally {
      if (mounted) await _viewModel.fetchShipmentDetail();
    }
  });
  Widget _packageStatus(String status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primaryColor.withAlpha(24),
        borderRadius: BorderRadius.circular(AppSize.borderRadius),
      ),
      child: Text(
        status.replaceAll('_', ' '),
        style: TextStyle(fontSize: 10, color: AppColors.primaryColor),
      ),
    );
  }

  Widget _shipmentInfo() {
    final shipment = _viewModel.shipment;
    return _infoCard(
      title: 'Shipment Information',
      details: [
        _detail('Shipment ID', shipment?.id),
        _detail('Shipment No', shipment?.shipmentNo),
        _detail('Customer', shipment?.order.customer.name),
        _detail('Order', shipment?.order.orderCode),
        _detail('Project Name', shipment?.order.project?.name),
        _detail('No of Packages', '${_viewModel.shipmentPackages.length}'),
        _detail('Status', shipment?.status.label),
        _detail('Dispatch Date', _formatDate(shipment?.dispatchDate)),
        _detail('Delivery Date', _formatDate(shipment?.deliveryDate)),
      ],
    );
  }

  Widget _deliveryInfo() {
    final shipment = _viewModel.shipment;
    return _infoCard(
      title: 'Delivery Information',
      details: [
        _detail('Address', _deliveryAddressLabel, maxLines: 2),
        _detail('Driver Name', shipment?.driver?.name),
        _detail('Driver Phone', shipment?.driver?.phone),
        _detail('Vehicle Number', shipment?.driver?.vehicleNumber),
        _detail(
          'Delivery Instructions',
          shipment?.deliveryInstructions,
          maxLines: 3,
        ),
      ],
    );
  }

  Widget _infoCard({required String title, required List<Widget> details}) =>
      BorderedPanel(
        color: AppColors.surfaceColor,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTextStyle.labelLarge
                    .responsive(context)
                    .bold
                    .copyWith(color: AppColors.textPrimary),
              ),
              const SizedBox(height: 12),
              ...details,
            ],
          ),
        ),
      );

  Widget _detail(String label, String? value, {int maxLines = 2}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: ItemSectionWidget(
      label: label,
      value: value?.trim().isNotEmpty == true ? value! : '—',
      maxLines: maxLines,
    ),
  );

  String _formatDate(DateTime? date) => date == null ? '—' : date.toDdMMMyyyy();

  String get _deliveryAddressLabel => [
    _viewModel.shipment?.deliveryAddress,
    _viewModel.shipment?.deliveryAddress2,
    _viewModel.shipment?.deliveryCity,
    _viewModel.shipment?.deliveryState,
    _viewModel.shipment?.deliveryPostalCode,
    _viewModel.shipment?.deliveryCountry,
  ].whereType<String>().where((part) => part.trim().isNotEmpty).join(', ');
}
