import 'package:fpdart/fpdart.dart';

import 'package:shwe_tin/core/error/failures.dart';
import 'package:shwe_tin/features/prices/domain/entities/gold_price.dart';
import 'package:shwe_tin/features/prices/domain/entities/gold_price_history_entry.dart';

abstract interface class GoldPriceRepository {
  Future<Either<Failures, List<GoldPrice>>> getPrices();

  Future<Either<Failures, List<GoldPrice>>> refreshPrices();

  Future<Either<Failures, List<GoldPriceHistoryEntry>>> getPriceHistory();
}
