import 'package:deevotics_one/shared/data/model/company_model.dart';
import 'package:flutter/foundation.dart';

import '../../domain/usecases/get_companies.dart';
import '../../domain/usecases/update_company.dart';

class BrandingSettingsViewModel extends ChangeNotifier {
  BrandingSettingsViewModel(this._getCompanies, this._updateCompany);
  final GetCompanies _getCompanies;
  final UpdateCompany _updateCompany;
  CompanyModel? company;
  String? error;
  bool busy = false;
  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  Future<void> load() async {
    if (busy) return;
    busy = true;
    error = null;
    notifyListeners();
    final result = await _getCompanies();
    if (_disposed) return;
    result.match((failure) => error = failure.message, (companies) {
      // The tenant endpoint returns only the authenticated company.
      if (companies.length != 1) {
        error = 'Unable to identify your company.';
        return;
      }
      company = companies.single;
    });
    busy = false;
    notifyListeners();
  }

  Future<bool> save(Map<String, String?> branding) async {
    if (busy || company == null) return false;
    busy = true;
    error = null;
    notifyListeners();
    final result = await _updateCompany(companyId: company!.id, data: branding);
    if (_disposed) return false;
    result.match((failure) => error = failure.message, (response) {
      if (!response.success) error = response.message;
    });
    busy = false;
    notifyListeners();
    return error == null;
  }
}
