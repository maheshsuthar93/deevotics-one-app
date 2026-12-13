import 'package:deevotics_one/core/core.dart';
import 'package:deevotics_one/core/core_injection.dart';
import 'package:deevotics_one/features/companies/presentation/viewmodels/companies_view_model.dart';
import 'package:deevotics_one/shared/data/model/company_model.dart';
import 'package:deevotics_one/shared/shared.dart' hide CompanyModel;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class CompaniesPage extends BaseStatefulScreen {
  const CompaniesPage({super.key});

  @override
  BaseState<CompaniesPage> createState() => _CompaniesPageState();
}

class _CompaniesPageState extends BaseState<CompaniesPage> {
  final _viewModel = sl<CompaniesViewModel>();
  final _searchController = TextEditingController();
  String _searchQuery = '';
  String _statusFilter = 'All Status';
  @override
  void initState() {
    super.initState();
    _viewModel.fetchCompanies();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget buildResponsive(BuildContext context, ScreenType _) {
    return ChangeNotifierProvider.value(
      value: _viewModel,
      child: Consumer<CompaniesViewModel>(
        builder: (context, vm, _) {
          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(child: _buildDesktopLayout(vm)),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildDesktopLayout(CompaniesViewModel vm) => Padding(
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RecordListToolbar(
          title: 'Companies',
          subtitle:
              'Manage companies across your ${AppBrand.product} workspace.',
          description: 'Open a company to manage users and view factories.',
          action: ButtonWidget.primary(
            label: 'Add Company',
            icon: Icons.add,
            iconPosition: IconPosition.left,
            onPressed: _addCompany,
          ),
          searchController: _searchController,
          searchHint: 'Search by company, owner or email...',
          onSearchChanged: (value) =>
              setState(() => _searchQuery = value.trim()),
          statusOptions: const ['All Status', 'Active', 'Inactive'],
          selectedStatus: _statusFilter,
          onStatusChanged: (status) => setState(() => _statusFilter = status),
          onClear: _clearFilters,
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: DataTableWidget(
            rowsPerPage: 8,
            showCheckboxColumn: false,
            showEmptyRows: false,
            sortAscending: true,
            columns: [
              const DataColumn(label: TableHeader(label: 'COMPANY')),
              const DataColumn(label: TableHeader(label: 'OWNER')),
              const DataColumn(label: TableHeader(label: 'OWNER CONTACT')),
              const DataColumn(label: TableHeader(label: 'CREATED')),
              const DataColumn(label: TableHeader(label: 'STATUS')),
              const DataColumn(label: TableHeader(label: 'ACTION')),
            ],
            dataSource: CompanyDataSource(
              context: context,
              companies: _filteredCompanies(vm.companies),
              onView: _showDetails,
              onEdit: _editCompany,
            ),
          ),
        ),
      ],
    ),
  );

  List<CompanyModel> _filteredCompanies(List<CompanyModel> companies) {
    final query = _searchQuery.toLowerCase();
    return companies.where((company) {
      final matchesSearch =
          query.isEmpty ||
          [
            company.name,
            company.serviceType,
            company.ownerName,
            company.ownerEmail,
            company.ownerPhone,
          ].any((value) => value?.toLowerCase().contains(query) == true);
      final matchesStatus =
          _statusFilter == 'All Status' ||
          (_statusFilter == 'Active' && company.isActive) ||
          (_statusFilter == 'Inactive' && !company.isActive);
      return matchesSearch && matchesStatus;
    }).toList();
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _statusFilter = 'All Status';
    });
  }

  Future<void> _addCompany() async {
    final saved = await const CompanyFormPageRoute(null).push<bool>(context);
    if (saved == true) await _viewModel.fetchCompanies();
  }

  Future<void> _editCompany(CompanyModel company) async {
    final saved = await CompanyFormPageRoute(company).push<bool>(context);
    if (saved == true) await _viewModel.fetchCompanies();
  }

  void _showDetails(CompanyModel company) {
    PlatformCompanyDetailsRoute(companyId: company.id).go(context);
  }
}

class CompanyDataSource extends DataTableSource {
  CompanyDataSource({
    required this.companies,
    required this.onView,
    required this.onEdit,

    required this.context,
  });

  final List<CompanyModel> companies;
  final ValueChanged<CompanyModel> onView;
  final ValueChanged<CompanyModel> onEdit;

  final BuildContext context;

  @override
  DataRow? getRow(int index) {
    if (index >= companies.length) return null;
    final company = companies[index];
    return DataRow.byIndex(
      index: index,
      cells: [
        DataCell(
          _stackedValue(
            company.name,
            company.serviceType,
            260,
            showAvatar: true,
          ),
        ),
        DataCell(_stackedValue(company.ownerName, company.ownerEmail, 220)),
        DataCell(_lineValue(_valueOrDash(company.ownerPhone), 180)),
        DataCell(TableValue(label: company.createdAt.toDdMMMyyyy())),
        DataCell(
          TableStatusValue(
            label: company.isActive ? 'Active' : 'Inactive',
            color: AppColors.statusColor(
              company.isActive ? 'Active' : 'Inactive',
            ),
          ),
        ),
        DataCell(
          Row(
            children: [
              IconButton(
                tooltip: 'View company',
                icon: Icon(
                  Icons.open_in_new_outlined,
                  color: AppColors.textSecondary,
                ),
                onPressed: () => onView(company),
              ),
              IconButton(
                tooltip: 'Edit company',
                icon: Icon(Icons.edit, color: AppColors.textSecondary),
                onPressed: () => onEdit(company),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _valueOrDash(String? value) {
    final trimmed = value?.trim();
    return trimmed?.isNotEmpty == true ? trimmed! : '—';
  }

  Widget _stackedValue(
    String? title,
    String? subtitle,
    double width, {
    bool showAvatar = false,
  }) {
    final titleText = _valueOrDash(title);
    final subtitleText = subtitle?.trim() ?? '';
    final initial = titleText == '—' ? '?' : titleText[0].toUpperCase();
    final tooltipText = [
      titleText,
      if (subtitleText.isNotEmpty) subtitleText,
    ].join('\n');
    return Tooltip(
      message: tooltipText,
      child: SizedBox(
        width: width,
        child: Row(
          children: [
            if (showAvatar) ...[
              CircleAvatar(
                radius: 17,
                backgroundColor: AppColors.primaryColor.withValues(alpha: .10),
                child: Text(
                  initial,
                  style: AppTextStyle.labelSmall.bold.copyWith(
                    color: AppColors.primaryColor,
                  ),
                ),
              ),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    titleText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyle.labelSmall
                        .responsive(context)
                        .semiBold
                        .copyWith(color: AppColors.textPrimary),
                  ),
                  if (subtitleText.isNotEmpty)
                    Text(
                      subtitleText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyle.labelSmall
                          .responsive(context)
                          .regular
                          .copyWith(color: AppColors.textSecondary),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _lineValue(String value, double width) => Tooltip(
    message: value,
    child: SizedBox(
      width: width,
      child: Text(
        value,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTextStyle.labelSmall
            .responsive(context)
            .regular
            .copyWith(color: AppColors.textPrimary),
      ),
    ),
  );

  @override
  bool get isRowCountApproximate => false;

  @override
  int get rowCount => companies.length;

  @override
  int get selectedRowCount => 0;
}
