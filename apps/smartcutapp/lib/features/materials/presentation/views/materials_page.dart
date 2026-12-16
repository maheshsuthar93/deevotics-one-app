import 'dart:async';
import 'dart:math' as math;

import 'package:deevotics_one/core/core.dart';
import 'package:deevotics_one/core/core_injection.dart';
import 'package:deevotics_one/core/auth/role_access.dart';
import 'package:deevotics_one/features/materials/data/models/material_model.dart';
import 'package:deevotics_one/features/materials/presentation/viewmodels/materials_view_model.dart';
import 'package:deevotics_one/shared/shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:provider/provider.dart';

import 'material_display.dart';
import 'material_details_dialog.dart';

class MaterialsPage extends BaseStatefulScreen {
  const MaterialsPage({super.key});

  @override
  BaseState<MaterialsPage> createState() => _MaterialsPageState();
}

class _MaterialsPageState extends BaseState<MaterialsPage> {
  final _viewModel = sl<MaterialsViewModel>();
  final _searchController = TextEditingController();
  Timer? _searchTimer;
  bool _canManageMaterials = false;

  @override
  void initState() {
    super.initState();
    _loadPermissions();
  }

  @override
  void dispose() {
    _searchTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadPermissions() async {
    final roleValue = await sl<FlutterSecureStorage>().read(
      key: 'auth_user_role',
    );
    final role = userRoleFromApi(roleValue);
    if (!mounted) return;
    setState(() {
      _canManageMaterials =
          role != null &&
          canPerformModule(role, 'inventory', 'create') &&
          canPerformModule(role, 'inventory', 'update') &&
          canPerformModule(role, 'inventory', 'delete');
    });
  }

  @override
  Widget buildResponsive(BuildContext context, ScreenType screenType) {
    return ChangeNotifierProvider(
      // Keep page boundaries stable when switching between cards and the table.
      create: (_) => _viewModel
        ..setPageSize(screenType == ScreenType.desktop ? 8 : 5)
        ..fetchMaterials(),
      child: Consumer<MaterialsViewModel>(
        builder: (context, vm, child) {
          if (vm.isLoading && vm.materials.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (vm.error != null && vm.materials.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(vm.error!),
                  const SizedBox(height: 12),
                  ButtonWidget.primary(
                    label: 'Retry',
                    onPressed: () => vm.fetchMaterials(page: vm.currentPage),
                  ),
                ],
              ),
            );
          }
          return _buildContent(vm, screenType);
        },
      ),
    );
  }

  Widget _buildContent(MaterialsViewModel vm, ScreenType screenType) {
    final isSmall = screenType != ScreenType.desktop;
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  LayoutBuilder(
                    builder: (_, constraints) =>
                        _toolbar(vm, isSmall, constraints.maxWidth < 560),
                  ),
                  const SizedBox(height: 16),
                  if (vm.error != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        vm.error!,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  if (vm.isLoading) const LinearProgressIndicator(minHeight: 2),
                  _materialsTable(vm),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _toolbar(MaterialsViewModel vm, bool small, bool compact) {
    void clear() {
      _searchController.clear();
      _searchTimer?.cancel();
      vm.fetchMaterials(page: 1, search: '');
    }

    final count = vm.search.isEmpty
        ? '${vm.totalCount} material${vm.totalCount == 1 ? '' : 's'}'
        : '${vm.totalCount} matching ${vm.totalCount == 1 ? 'material' : 'materials'}';
    final action = _canManageMaterials
        ? ButtonWidget.primary(
            onPressed: () => _showMaterialForm(vm),
            label: small ? 'Add' : 'Create Material',
            icon: Icons.add,
            iconPosition: IconPosition.left,
          )
        : const SizedBox.shrink();
    if (compact) {
      return Column(
        children: [
          Row(
            children: [
              Expanded(
                child: SubHeader(title: 'Materials', subtitle: count),
              ),
              action,
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextFormFieldWidget(
                  controller: _searchController,
                  hasLabel: false,
                  hintText: 'Search materials',
                  prefixIcon: const Icon(Icons.search, size: 18),
                  onChanged: _onSearchChanged,
                ),
              ),
              IconButton(
                tooltip: 'Clear search',
                onPressed: clear,
                icon: const Icon(Icons.clear),
              ),
            ],
          ),
        ],
      );
    }
    return RecordListToolbar(
      title: 'Materials',
      subtitle: count,
      description: 'Select a material to view its specifications and default sheet size.',
      action: action,
      searchController: _searchController,
      searchHint: 'Search name, code, brand, color or finish',
      onSearchChanged: _onSearchChanged,
      statusOptions: const [],
      selectedStatus: '',
      onStatusChanged: (_) {},
      onClear: clear,
    );
  }

  void _onSearchChanged(String value) {
    _searchTimer?.cancel();
    _searchTimer = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      _viewModel.fetchMaterials(page: 1, search: value.trim());
    });
  }

  Widget _materialsTable(MaterialsViewModel vm) {
    if (vm.materials.isEmpty && !vm.isLoading) {
      return EmptyStateWidget(
        title: vm.search.isEmpty
            ? 'No materials added yet'
            : 'No materials match your search',
        description: vm.search.isEmpty
            ? 'Materials you add for this company will be listed here.'
            : 'Try a different search term or clear your search.',
        icon: vm.search.isEmpty
            ? Icons.layers_outlined
            : Icons.search_off_outlined,
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 940 ||
            MediaQuery.textScalerOf(context).scale(12) > 15) {
          return _materialCards(vm);
        }
        return DataTableWidget(
          key: ValueKey((vm.search, vm.pageSize)),
          initialFirstRowIndex: (vm.currentPage - 1) * vm.pageSize,
          rowsPerPage: vm.pageSize,
          showEmptyRows: false,
          sortAscending: true,
          columns: const [
            DataColumn(label: TableHeader(label: 'MATERIAL')),
            DataColumn(label: TableHeader(label: 'TYPE / THICKNESS')),
            DataColumn(label: TableHeader(label: 'BRAND / DESIGN')),
            DataColumn(label: TableHeader(label: 'COLOR / FINISH')),
            DataColumn(label: TableHeader(label: 'DEFAULT SIZE / UNIT')),
            DataColumn(label: TableHeader(label: 'STATUS')),
            DataColumn(label: TableHeader(label: 'ACTIONS')),
          ],
          dataSource: _MaterialsDataSource(
            materials: vm.materials,
            totalCount: vm.totalCount,
            currentPage: vm.currentPage,
            pageSize: vm.pageSize,
            isLoading: vm.isLoading,
            buildRow: (material) => _materialRow(vm, material),
          ),
          onPageChanged: (firstRowIndex) {
            final page = firstRowIndex ~/ vm.pageSize + 1;
            if (page != vm.currentPage && page <= vm.totalPages) {
              vm.fetchMaterials(page: page);
            }
          },
        );
      },
    );
  }

  Widget _status(MaterialModel m) => SizedBox(
    width: 78,
    child: TableStatusValue(
      label: m.statusLabel,
      color: AppColors.statusColor(m.statusLabel.toLowerCase()),
    ),
  );

  Widget _actions(MaterialsViewModel vm, MaterialModel m) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      IconButton(
        tooltip: 'View material details',
        onPressed: () => _showDetails(vm, m),
        icon: const Icon(Icons.visibility_outlined, size: 20),
      ),
      if (_canManageMaterials) ...[
        IconButton(
          tooltip: 'Edit material',
          onPressed: () => _showMaterialForm(vm, material: m),
          icon: const Icon(Icons.edit_outlined, size: 20),
        ),
        IconButton(
          tooltip: 'Delete material',
          onPressed: () => _confirmDelete(vm, m),
          icon: const Icon(Icons.delete_outline, size: 20),
        ),
      ],
    ],
  );

  DataRow _materialRow(MaterialsViewModel vm, MaterialModel m) {
    final a = m.appearance;
    DataCell pair(
      String? primary,
      String? secondary, {
      double width = 128,
      bool name = false,
    }) => DataCell(
      ConstrainedBox(
        constraints: BoxConstraints(maxWidth: width),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              primary ?? '—',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyle.labelMedium.medium.copyWith(
                color: name ? AppColors.primaryColor : AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              secondary ?? '—',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyle.labelSmall.regular.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
    return DataRow(
      onSelectChanged: (_) => _showDetails(vm, m),
      cells: [
        pair(m.name, m.code, width: 200, name: true),
        pair(m.typeLabel, m.thicknessLabel),
        pair(a.brand, m.designCode),
        pair(a.color, a.finish),
        pair(m.sizeLabel, m.unitLabel, width: 146),
        DataCell(_status(m)),
        DataCell(_actions(vm, m)),
      ],
    );
  }

  Widget _materialCards(MaterialsViewModel vm) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final m in vm.materials)
        BorderedPanel(
          margin: const EdgeInsets.only(bottom: 12),
          clipBehavior: Clip.antiAlias,
          child: Material(
            color: AppColors.surfaceColor,
            child: InkWell(
              onTap: () => _showDetails(vm, m),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 10, 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            m.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyle.bodySmall.bold,
                          ),
                        ),
                        const SizedBox(width: 8),
                        _status(m),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      [
                        m.typeLabel,
                        if (m.thickness != null) m.thicknessLabel,
                        if (m.defaultWidth != null || m.defaultHeight != null)
                          m.sizeLabel,
                        m.unitLabel,
                      ].join(' · '),
                      style: AppTextStyle.bodyXSmall.medium,
                    ),
                    if (m.attributeLabels.isNotEmpty || m.designCode != null)
                      Text(
                        [...m.attributeLabels, ?m.designCode].join(' · '),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyle.bodyXSmall.regular.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            m.code,
                            style: AppTextStyle.labelMedium.medium.copyWith(
                              color: AppColors.primaryColor,
                            ),
                          ),
                        ),
                        _actions(vm, m),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      if (vm.totalPages > 1)
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              tooltip: 'Previous page',
              icon: const Icon(Icons.chevron_left),
              onPressed: vm.currentPage > 1 && !vm.isLoading
                  ? () => vm.fetchMaterials(page: vm.currentPage - 1)
                  : null,
            ),
            Text('Page ${vm.currentPage} of ${vm.totalPages}'),
            IconButton(
              tooltip: 'Next page',
              icon: const Icon(Icons.chevron_right),
              onPressed: vm.currentPage < vm.totalPages && !vm.isLoading
                  ? () => vm.fetchMaterials(page: vm.currentPage + 1)
                  : null,
            ),
          ],
        ),
    ],
  );

  Future<void> _showDetails(
    MaterialsViewModel vm,
    MaterialModel material,
  ) async {
    final edit = await showDialog<bool>(
      context: context,
      builder: (_) => MaterialDetailsDialog(
        material: material,
        canEdit: _canManageMaterials,
      ),
    );
    if (edit == true && mounted && _canManageMaterials) {
      await _showMaterialForm(vm, material: material);
    }
  }

  Future<void> _showMaterialForm(
    MaterialsViewModel vm, {
    MaterialModel? material,
  }) async {
    final saved = await MaterialFormPageRoute(material).push<bool>(context);
    if (saved == true && mounted) {
      await vm.fetchMaterials(page: vm.currentPage);
      if (!mounted) return;
      showApiSuccessFeedback(
        material == null ? 'Material created.' : 'Material updated.',
      );
    }
  }

  Future<void> _confirmDelete(
    MaterialsViewModel vm,
    MaterialModel material,
  ) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete material?'),
        content: Text(
          'Delete ${material.name} (${material.code})? Materials already used by parts or inventory may not be deletable.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (shouldDelete != true) return;
    final error = await vm.removeMaterial(material.id);
    if (!mounted) return;
    if (error != null) {
      showApiErrorFeedback(error);
    } else {
      showApiSuccessFeedback('Material deleted.');
    }
  }
}

class _MaterialsDataSource extends DataTableSource {
  _MaterialsDataSource({
    required this.materials,
    required this.totalCount,
    required this.currentPage,
    required this.pageSize,
    required this.isLoading,
    required this.buildRow,
  });

  final List<MaterialModel> materials;
  final int totalCount;
  final int currentPage;
  final int pageSize;
  final bool isLoading;
  final DataRow Function(MaterialModel material) buildRow;

  @override
  DataRow? getRow(int index) {
    if (isLoading) return null;
    final pageStartIndex = (currentPage - 1) * pageSize;
    final materialIndex = index - pageStartIndex;
    if (materialIndex < 0 || materialIndex >= materials.length) return null;
    final row = buildRow(materials[materialIndex]);
    return DataRow.byIndex(
      index: index,
      onSelectChanged: row.onSelectChanged,
      cells: row.cells,
    );
  }

  @override
  bool get isRowCountApproximate => false;

  @override
  int get rowCount => totalCount;

  @override
  int get selectedRowCount => 0;
}

class MaterialFormPage extends StatefulWidget {
  const MaterialFormPage({super.key, this.material});

  final MaterialModel? material;

  @override
  State<MaterialFormPage> createState() => _MaterialFormPageState();
}

class _MaterialFormPageState extends State<MaterialFormPage> {
  final _viewModel = sl<MaterialsViewModel>();
  final _formKey = GlobalKey<FormState>();
  late final Map<String, TextEditingController> _attributes;
  late final Map<String, String?> _selected;
  bool _loadingOptions = true;
  String? _optionsError;
  bool _nameEdited = false;
  late final TextEditingController _nameController;
  late final TextEditingController _thicknessController;
  late String _type;
  late String _grain;
  late String _unit;
  late bool _isActive;
  bool _isSaving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final material = widget.material;
    _selected = {
      'brand': material?.brand,
      'color': material?.color,
      'finish': material?.finish,
    };
    _attributes = {
      'designCode': TextEditingController(
        text: material?.designCode?.toString() ?? '',
      ),
      'specification': TextEditingController(
        text: material?.specification?.toString() ?? '',
      ),
      'defaultWidth': TextEditingController(
        text: material?.defaultWidth?.toString() ?? '',
      ),
      'defaultHeight': TextEditingController(
        text: material?.defaultHeight?.toString() ?? '',
      ),
    };
    _nameController = TextEditingController(text: material?.name ?? '');
    _thicknessController = TextEditingController(
      text: material?.thickness?.toString() ?? '',
    );
    _type = material?.type ?? materialTypes.first.$1;
    _grain = material?.grainDirection ?? 'NONE';
    _unit = material?.unit ?? materialUnits.first.$1;
    _isActive = material?.isActive ?? true;
    _loadOptions();
  }

  Future<void> _loadOptions() async {
    final error = await _viewModel.loadMetadata();
    if (!mounted) return;
    setState(() {
      _loadingOptions = false;
      _optionsError = error;
      if (error == null) {
        _nameEdited =
            widget.material != null && _nameController.text != _suggestedName();
        _suggestName();
      }
    });
  }

  String _suggestedName() {
    final thickness = double.tryParse(_thicknessController.text.trim());
    final parts = [
      _viewModel.metadata['brand']?[_selected['brand']],
      _labelFor(materialTypes, _type),
      if (thickness != null && thickness.isFinite && thickness > 0)
        '${thickness.toString().replaceFirst(RegExp(r'\.0$'), '')} mm',
      _viewModel.metadata['color']?[_selected['color']],
      _viewModel.metadata['finish']?[_selected['finish']],
      _attributes['designCode']!.text.trim(),
    ];
    return parts.whereType<String>().where((s) => s.isNotEmpty).join(' ');
  }

  void _suggestName() {
    if (_nameEdited) return;
    final name = _suggestedName();
    if (_nameController.text != name) _nameController.text = name;
  }

  Widget _optionField(String key, String label) {
    final options = _viewModel.metadata[key]!;
    void select(String? value) {
      _selected[key] = value;
      _suggestName();
    }

    return AutoCompleteWidget<String>(
      labelText: label,
      hintText: 'Select ${label.toLowerCase()} (optional)',
      options: options.keys.toList(),
      initialValue: options[_selected[key]],
      displayStringForOption: (key) => options[key]!,
      onSelected: select,
      onChanged: (text) => select(
        options.entries
            .where((e) => e.value.toLowerCase() == text.trim().toLowerCase())
            .firstOrNull
            ?.key,
      ),
      validator: (text) {
        if ((text ?? '').trim().isEmpty && _selected[key] == null) return null;
        if (options[_selected[key]]?.toLowerCase() ==
            text?.trim().toLowerCase()) {
          return null;
        }
        return 'Select a listed ${label.toLowerCase()} or clear the field.';
      },
    );
  }

  @override
  void dispose() {
    for (final c in _attributes.values) {
      c.dispose();
    }
    _nameController.dispose();
    _thicknessController.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenType = ResponsiveHelper.getScreenType(context);
    final isSmallScreen = screenType != ScreenType.desktop;
    final screenSize = MediaQuery.sizeOf(context);
    final keyboardInset = MediaQuery.viewInsetsOf(context).vertical;
    final availableHeight = (screenSize.height - keyboardInset - 32).clamp(
      320.0,
      screenSize.height,
    );
    final dialogHeight = math.min(
      ResponsiveHelper.determineDialogHeight(screenType),
      availableHeight,
    );

    return Scaffold(
      backgroundColor: AppColors.transparent,
      body: Center(
        child: Container(
          width: isSmallScreen ? double.maxFinite : AppSize.dialogWidth,
          height: dialogHeight,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppSize.borderRadius),
            color: AppColors.surface,
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                DialogHeaderWidget(
                  title: widget.material == null
                      ? 'Create Material'
                      : 'Update Material',
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: _loadingOptions
                      ? const Center(child: CircularProgressIndicator())
                      : _optionsError != null
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(_optionsError!),
                              ButtonWidget.secondary(
                                label: 'Retry',
                                onPressed: () {
                                  setState(() => _loadingOptions = true);
                                  _loadOptions();
                                },
                              ),
                            ],
                          ),
                        )
                      : Form(
                          key: _formKey,
                          child: Column(
                            children: [
                              Expanded(
                                child: SingleChildScrollView(
                                  padding: const EdgeInsets.only(right: 4),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      if (widget.material != null) ...[
                                        Text('Code: ${widget.material!.code}'),
                                        const SizedBox(height: 12),
                                      ],
                                      _twoFields(_nameField(), _typeField()),
                                      const SizedBox(height: 16),
                                      _twoFields(
                                        _thicknessField(),
                                        _unitField(),
                                      ),
                                      const SizedBox(height: 16),
                                      _twoFields(
                                        _optionField('brand', 'Brand'),
                                        _optionField('color', 'Color'),
                                      ),
                                      const SizedBox(height: 16),
                                      _twoFields(
                                        _optionField('finish', 'Finish'),
                                        _attributeField(
                                          'designCode',
                                          'Design code',
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        "Can't find a brand, color or finish? Contact Deevotics support.",
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                      const SizedBox(height: 16),
                                      _twoFields(
                                        _attributeField(
                                          'defaultWidth',
                                          'Default sheet width (mm)',
                                          numeric: true,
                                        ),
                                        _attributeField(
                                          'defaultHeight',
                                          'Default sheet height (mm)',
                                          numeric: true,
                                        ),
                                      ),
                                      const SizedBox(height: 16),
                                      _twoFields(
                                        _dropdownField(
                                          label: 'Default grain direction',
                                          value: _grain,
                                          options: const [
                                            ('NONE', 'None'),
                                            ('LENGTH', 'Length'),
                                            ('WIDTH', 'Width'),
                                          ],
                                          onChanged: (value) =>
                                              setState(() => _grain = value),
                                        ),
                                        _statusField(),
                                      ),
                                      const SizedBox(height: 16),
                                      _attributeField(
                                        'specification',
                                        'Specification',
                                      ),
                                      const SizedBox(height: 14),
                                      if (_error != null)
                                        Align(
                                          alignment: Alignment.centerLeft,
                                          child: Text(
                                            _error!,
                                            style: const TextStyle(
                                              color: Colors.red,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  ButtonWidget.secondary(
                                    label: 'Cancel',
                                    onPressed: _isSaving
                                        ? null
                                        : () => Navigator.pop(context),
                                  ),
                                  const SizedBox(width: 10),
                                  ButtonWidget.primary(
                                    label: _isSaving
                                        ? 'Saving...'
                                        : widget.material == null
                                        ? 'Create'
                                        : 'Save changes',
                                    onPressed: _isSaving ? null : _submit,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _twoFields(Widget first, Widget second) => LayoutBuilder(
    builder: (context, constraints) => constraints.maxWidth < 480
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [first, const SizedBox(height: 16), second],
          )
        : Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: first),
              const SizedBox(width: 16),
              Expanded(child: second),
            ],
          ),
  );

  Widget _attributeField(String key, String label, {bool numeric = false}) =>
      TextFormFieldWidget(
        controller: _attributes[key]!,
        onChanged: key == 'designCode' ? (_) => _suggestName() : null,
        labelText: label,
        hintText: 'Enter ${label.toLowerCase()} (optional)',
        keyboardType: numeric
            ? const TextInputType.numberWithOptions(decimal: true)
            : TextInputType.text,
        validator: (value) {
          if (!numeric || value == null || value.trim().isEmpty) {
            return null;
          }
          final size = double.tryParse(value);
          return size != null && size.isFinite && size > 0
              ? null
              : 'Enter a positive size in mm';
        },
      );

  Widget _nameField() => TextFormFieldWidget(
    controller: _nameController,
    onChanged: (text) =>
        _nameEdited = text.trim().isNotEmpty && text != _suggestedName(),
    labelText: 'Name',
    hintText: 'Enter material name',
    isRequired: true,
    validator: (value) {
      final name = value?.trim() ?? '';
      if (name.length < 2) return 'Enter at least 2 characters.';
      if (name.length > 100) return 'Name cannot exceed 100 characters.';
      return null;
    },
  );

  Widget _typeField() => _dropdownField(
    label: 'Material type',
    value: _type,
    options: materialTypes,
    onChanged: (value) => setState(() {
      _type = value;
      _suggestName();
    }),
  );

  Widget _thicknessField() => TextFormFieldWidget(
    controller: _thicknessController,
    onChanged: (_) => _suggestName(),
    labelText: 'Thickness (mm)',
    isRequired: _unit != 'KG',
    hintText: _unit == 'KG'
        ? 'Enter thickness in mm (optional)'
        : 'Enter thickness in mm',
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    validator: (value) {
      final text = value?.trim() ?? '';
      if (text.isEmpty) return _unit == 'KG' ? null : 'Thickness is required';
      final number = double.tryParse(text);
      if (number == null || !number.isFinite || number <= 0) {
        return 'Enter a positive thickness in mm.';
      }
      return null;
    },
  );

  Widget _unitField() => _dropdownField(
    label: 'Unit',
    value: _unit,
    options: materialUnits,
    onChanged: (value) => setState(() => _unit = value),
  );

  Widget _statusField() => AutoCompleteWidget<CustomerStatus>(
    labelText: 'Status',
    hintText: 'Select status',
    options: CustomerStatus.values,
    initialValue: _isActive ? 'Active' : 'Inactive',
    displayStringForOption: (status) =>
        status == CustomerStatus.active ? 'Active' : 'Inactive',
    isRequired: true,
    validator: (value) => value == 'Active' || value == 'Inactive'
        ? null
        : 'Select a valid status',
    onSelected: (status) =>
        setState(() => _isActive = status == CustomerStatus.active),
  );

  Widget _dropdownField({
    required String label,
    required String value,
    required List<(String, String)> options,
    required ValueChanged<String> onChanged,
  }) => AutoCompleteWidget<String>(
    labelText: label,
    hintText: 'Select ${label.toLowerCase()}',
    options: options.map((option) => option.$1).toList(),
    displayStringForOption: (option) => _labelFor(options, option),
    initialValue: _labelFor(options, value),
    isRequired: true,
    validator: (enteredValue) =>
        options.any(
          (option) =>
              option.$2.toLowerCase() == enteredValue?.trim().toLowerCase() ||
              option.$1.toLowerCase() == enteredValue?.trim().toLowerCase(),
        )
        ? null
        : 'Select a valid ${label.toLowerCase()}.',
    onChanged: (text) {
      final query = text.trim().toLowerCase();
      final match = options
          .where(
            (option) =>
                option.$2.toLowerCase() == query ||
                option.$1.toLowerCase() == query,
          )
          .firstOrNull;
      if (match != null && match.$1 != value) onChanged(match.$1);
    },
    onSelected: onChanged,
  );

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isSaving = true;
      _error = null;
    });
    final thicknessText = _thicknessController.text.trim();
    final data = <String, dynamic>{
      'name': _nameController.text.trim(),
      ..._selected,
      for (final field in _attributes.entries)
        field.key: field.key.startsWith('default')
            ? double.tryParse(field.value.text.trim())
            : field.value.text.trim().isEmpty
            ? null
            : field.value.text.trim(),
      'type': _type,
      'unit': _unit,
      'grainDirection': _grain,
      'isActive': _isActive,
      if (thicknessText.isNotEmpty)
        'thickness': double.parse(thicknessText)
      else if (widget.material != null)
        'thickness': null,
    };
    final error = await _viewModel.saveMaterial(
      materialId: widget.material?.id,
      data: data,
    );
    if (!mounted) return;
    if (error == null) {
      Navigator.pop(context, true);
      return;
    }
    setState(() {
      _isSaving = false;
      _error = error;
    });
  }
}

String _labelFor(List<(String, String)> options, String value) =>
    _labelForValue(options, value);

String _labelForValue(List<(String, String)> options, String value) {
  for (final option in options) {
    if (option.$1 == value) return option.$2;
  }
  return value;
}
