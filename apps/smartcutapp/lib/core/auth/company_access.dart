import 'package:flutter/foundation.dart';

import '../network/api_client.dart';

/// Refreshed by the router for each company navigation. The server checks every request.
class CompanyAccess extends ChangeNotifier {
  bool valid = false;
  String? conflict;
  bool canViewQuotes = false;
  Map<String, dynamic> _features = {};
  bool allows(String module) {
    if (module == 'mySubscription' ||
        module == 'my-subscription' ||
        module == 'dashboard') {
      return true;
    }
    if (!valid) return false;
    final key = switch (module) {
      'processTypes' => 'production',
      'materials' || 'hardwares' => 'inventory',
      'users' || 'settings' || 'companies' => 'core',
      _ => module,
    };
    return key == 'core' || _features[key] == true;
  }

  Future<void> refresh(ApiClient client) async {
    Map<String, dynamic> data = {};
    try {
      data = (await client.get('/api/company/access')).data['data'];
    } catch (_) {
      /* Fail closed until the next navigation. */
    }
    final next = Map<String, dynamic>.from(data['features'] ?? {});
    if (conflict != data['conflict'] ||
        valid != (data['valid'] == true) ||
        !mapEquals(_features, next)) {
      conflict = data['conflict'];
      valid = data['valid'] == true;
      _features = next;
      notifyListeners();
    }
  }
}

final companyAccess = CompanyAccess();
