import 'package:fpdart/fpdart.dart';

import 'package:shwe_tin/core/error/failures.dart';
import 'package:shwe_tin/core/usecase/usecase.dart';
import 'package:shwe_tin/features/prices/domain/entities/gold_price.dart';
import 'package:shwe_tin/features/prices/domain/entities/gold_price_history_entry.dart';
import 'package:shwe_tin/features/prices/domain/repositories/gold_price_repository.dart';

class GetGoldPrices implements Usecase<List<GoldPrice>, NoParam> {
  const GetGoldPrices(this._repository);

  final GoldPriceRepository _repository;

  @override
  Future<Either<Failures, List<GoldPrice>>> call(NoParam param) {
    return _repository.getPrices();
  }
}

class RefreshGoldPrices implements Usecase<List<GoldPrice>, NoParam> {
  const RefreshGoldPrices(this._repository);

  final GoldPriceRepository _repository;

  @override
  Future<Either<Failures, List<GoldPrice>>> call(NoParam param) {
    return _repository.refreshPrices();
  }
}

class GetGoldPriceHistory
    implements Usecase<List<GoldPriceHistoryEntry>, NoParam> {
  const GetGoldPriceHistory(this._repository);

  final GoldPriceRepository _repository;

  @override
  Future<Either<Failures, List<GoldPriceHistoryEntry>>> call(NoParam param) {
    return _repository.getPriceHistory();
  }
}
