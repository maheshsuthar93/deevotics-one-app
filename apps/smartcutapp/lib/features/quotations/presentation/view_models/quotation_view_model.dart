import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../../core/network/api_error_feedback.dart';
import '../../data/quotation_repository.dart';
import '../../data/quotation.dart';

String day(dynamic v) => v == null ? '—' : v.toString().split('T').first;
String message(Object e) {
  if (e is DioException && e.response?.data is Map) {
    return e.response?.data['message'] ?? 'Request failed';
  }
  return 'Unable to complete the quotation request. Please retry.';
}

class QuotationViewModel extends ChangeNotifier {
  QuotationViewModel(this.repo, this.storage);
  final QuotationRepository repo;
  final FlutterSecureStorage storage;
  bool admin = false, busy = false, disposed = false;
  Json options = {}, filters = {}, draft = {};
  Json? detail, preview;
  List<Quotation> rows = [];
  int page = 1, pages = 1, revision = 0;
  String? editingId, previewError, error;
  Timer? timer;
  bool get editing => draft.isNotEmpty;
  List get items => draft['items'];
  List<Json> choices(String key, [String? customer]) =>
      ((options[key] ?? []) as List)
          .cast<Json>()
          .where((v) => customer == null || v['customerId'] == customer)
          .toList();
  void refresh() {
    if (!disposed) notifyListeners();
  }

  @override
  void dispose() {
    disposed = true;
    timer?.cancel();
    super.dispose();
  }

  Future<void> run(Future<void> Function() task) async {
    if (busy) return;
    busy = true;
    error = null;
    refresh();
    try {
      await task();
    } catch (e) {
      error = message(e);
      showApiErrorFeedback(error!);
    } finally {
      busy = false;
      refresh();
    }
  }

  Future<void> load() async {
    if (options.isEmpty) {
      admin = await storage.read(key: 'auth_user_role') == 'ADMIN';
      options = await repo.read('options');
    }
    final result = await repo.list({...filters, 'page': page, 'limit': 15});
    rows = result.$1;
    pages = result.$2;
    if (page > 1 && rows.isEmpty) {
      page--;
      await load();
    }
  }

  void search() => run(() async {
    page = 1;
    await load();
  });
  void open(String id) => run(() async {
    detail = await repo.read(id);
  });
  void back() {
    if (editing) {
      draft = {};
      timer?.cancel();
      revision++;
      refresh();
    } else {
      detail = null;
      run(load);
    }
  }

  Json line() => {
    'unit': 'PCS',
    'quantity': '1',
    'discountType': 'NONE',
    'discountValue': '0',
    'taxRate': '0',
  };
  void edit([Json? source]) {
    editingId = source?['id'];
    draft = source == null
        ? {
            'quotationDate': day(DateTime.now()),
            'items': [line()],
            'discountType': 'NONE',
            'discountValue': '0',
            'interstate': false,
          }
        : jsonDecode(jsonEncode(source));
    if (source != null) {
      draft['quotationDate'] = day(source['quotationDate']);
      if (source['validUntil'] != null) {
        draft['validUntil'] = day(source['validUntil']);
      }
      for (final i in items) {
        if (i['manual'] != true) i.remove('measurement');
      }
    }
    changed();
  }

  Json get payload => {
    for (final k in [
      'customerId',
      'projectId',
      'quotationDate',
      'validUntil',
      'discountType',
      'discountValue',
      'notes',
      'termsAndConditions',
      'interstate',
    ])
      k: draft[k],
    'items': [
      for (final i in items)
        {
          for (final k in [
            'name',
            'description',
            'unit',
            'quantity',
            'width',
            'height',
            'depth',
            'length',
            'measurement',
            'discountType',
            'discountValue',
            'taxRate',
            'unitPrice',
          ])
            k: i[k],
        },
    ],
  };
  void changed() {
    final version = ++revision;
    preview = null;
    previewError = null;
    timer?.cancel();
    refresh();
    timer = Timer(const Duration(milliseconds: 420), () async {
      if (draft['customerId'] == null || items.isEmpty) return;
      try {
        final result = await repo.post('/preview', payload);
        if (version == revision) preview = result;
      } catch (e) {
        if (version == revision) previewError = message(e);
      }
      if (version == revision) refresh();
    });
  }

  void save() => run(() async {
    detail = editingId == null
        ? await repo.post('', payload)
        : await repo.edit(editingId!, payload);
    back();
  });
  Future<void> act(String action, [String? factory]) => run(() async {
    final id = detail!['id'];
    if (action == 'delete') {
      await repo.delete(id);
      detail = null;
      await load();
    } else {
      detail = await repo.post(
        '/$id/$action',
        factory == null ? null : {'factoryId': factory},
      );
    }
  });
}
