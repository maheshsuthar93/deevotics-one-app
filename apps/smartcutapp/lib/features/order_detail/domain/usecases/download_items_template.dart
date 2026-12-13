import 'dart:typed_data';

import 'package:deevotics_one/core/core.dart';
import 'package:fpdart/fpdart.dart';

import '../repositories/order_detail_repository.dart';

class DownloadItemsTemplate {
  const DownloadItemsTemplate(this.repository);

  final OrderDetailRepository repository;

  Future<Either<Failure, Uint8List>> call() =>
      repository.downloadItemsTemplate();
}
