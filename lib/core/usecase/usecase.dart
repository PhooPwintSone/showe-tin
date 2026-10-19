import 'package:fpdart/fpdart.dart';

import 'package:shwe_tin/core/error/failures.dart';

abstract interface class Usecase<SuccessType, Param> {
  Future<Either<Failures, SuccessType>> call(Param param);
}

class NoParam {
  const NoParam();
}
