import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../../core/network/api_error_feedback.dart';
import '../../data/quotation_repository.dart';
import '../../data/quotation.dart';

// Keep the selected calendar day in local time, including around midnight.
String day(Object value) {
  final iso = value is DateTime ? value.toIso8601String() : value as String;
  return iso.split('T').first;
}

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
  static const limit = 15;
  int page = 1, total = 0, revision = 0;
  Json stats = {};
  bool pendingSearch = false;
  Future<void> overview() async {
    stats = await repo.read('summary');
    await load();
  }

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
      if (pendingSearch && !disposed) {
        pendingSearch = false;
        search();
      } else {
        refresh();
      }
    }
  }

  Future<void> _loadOptions() async {
    if (options.isEmpty) {
      admin = await storage.read(key: 'auth_user_role') == 'ADMIN';
      options = await repo.read('options');
    }
  }

  Future<void> load() async {
    await _loadOptions();
    final result = await repo.list({...filters, 'page': page, 'limit': limit});
    rows = result.$1;
    total = result.$2;
    if (page > 1 && rows.isEmpty) {
      page = total == 0 ? 1 : (total / limit).ceil();
      await load();
    }
  }

  void search() {
    if (busy) {
      pendingSearch = true;
      return;
    }
    run(() async {
      page = 1;
      await load();
    });
  }

  void open(String id) => run(() async {
    late final Json quotation;
    await Future.wait<void>([
      repo.read(id).then<void>((value) {
        quotation = value;
      }),
      _loadOptions(),
    ]);
    detail = quotation;
  });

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
            'items': <Json>[],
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
  String? _missingInput() {
    bool blank(dynamic value) =>
        value == null || value.toString().trim().isEmpty;
    if (blank(draft['customerId'])) {
      return 'Select a customer to preview totals.';
    }
    if (items.isEmpty) return 'Add an item to preview totals.';
    if (blank(draft['discountValue'])) return 'Enter the quotation discount.';
    for (final (index, item) in items.indexed) {
      final missing = [
        if (blank(item['name'])) 'item name',
        if (blank(item['quantity'])) 'quantity',
        if (blank(item['unitPrice'])) 'unit price',
        if (blank(item['taxRate'])) 'GST rate',
        if (blank(item['discountValue'])) 'discount',
        if (blank(item['measurement'])) ...[
          if (['SQFT', 'SQM'].contains(item['unit']) &&
              (blank(item['width']) || blank(item['height'])))
            'width and height or manual measurement',
          if (['RFT', 'METER'].contains(item['unit']) &&
              blank(item['length']) &&
              blank(item['width']))
            'length, width or manual measurement',
        ],
      ];
      if (missing.isNotEmpty) {
        return 'Item ${index + 1} needs ${missing.join(', ')}.';
      }
    }
    return null;
  }

  void changed() {
    final version = ++revision;
    preview = null;
    previewError = _missingInput();
    timer?.cancel();
    refresh();
    if (previewError != null) return;
    timer = Timer(const Duration(milliseconds: 420), () async {
      try {
        final result = await repo.post('/preview', payload);
        if (version == revision) preview = result;
      } catch (e) {
        if (version == revision) previewError = message(e);
      }
      if (version == revision) refresh();
    });
  }

  Future<void> save() => run(() async {
    detail = editingId == null
        ? await repo.post('', payload)
        : await repo.edit(editingId!, payload);
    draft = {};
    timer?.cancel();
    revision++;
  });
  Future<void> act(String action, [String? factory]) => run(() async {
    final id = detail!['id'];
    if (action == 'delete') {
      await repo.delete(id);
      detail = null;
    } else {
      detail = await repo.post(
        '/$id/$action',
        factory == null ? null : {'factoryId': factory},
      );
    }
  });
}
