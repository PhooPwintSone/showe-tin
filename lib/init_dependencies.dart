import 'package:get_it/get_it.dart';
import 'package:hive/hive.dart';

import 'package:shwe_tin/core/common/cubits/theme_cubit.dart';
import 'package:shwe_tin/core/localization/language_cubit.dart';
import 'package:shwe_tin/features/designs/data/datasources/gold_design_local_datasource.dart';
import 'package:shwe_tin/features/designs/data/datasources/gold_design_local_datasource_impl.dart';
import 'package:shwe_tin/features/designs/data/models/gold_design_model.dart';
import 'package:shwe_tin/features/designs/data/repositories/gold_design_repository_impl.dart';
import 'package:shwe_tin/features/designs/domain/repositories/gold_design_repository.dart';
import 'package:shwe_tin/features/designs/domain/usecases/gold_design_usecases.dart';
import 'package:shwe_tin/features/designs/presentation/cubit/gold_design_cubit.dart';
import 'package:shwe_tin/features/prices/data/datasources/gold_price_history_local_datasource.dart';
import 'package:shwe_tin/features/prices/data/datasources/gold_price_history_local_datasource_impl.dart';
import 'package:shwe_tin/features/prices/data/datasources/gold_price_local_datasource.dart';
import 'package:shwe_tin/features/prices/data/datasources/gold_price_local_datasource_impl.dart';
import 'package:shwe_tin/features/prices/data/models/gold_price_history_entry_model.dart';
import 'package:shwe_tin/features/prices/data/models/gold_price_model.dart';
import 'package:shwe_tin/features/prices/data/repositories/gold_price_repository_impl.dart';
import 'package:shwe_tin/features/prices/domain/repositories/gold_price_repository.dart';
import 'package:shwe_tin/features/prices/domain/usecases/gold_price_usecases.dart';
import 'package:shwe_tin/features/prices/presentation/cubit/gold_price_cubit.dart';
import 'package:shwe_tin/features/shops/data/datasources/gold_shop_local_datasource.dart';
import 'package:shwe_tin/features/shops/data/datasources/gold_shop_local_datasource_impl.dart';
import 'package:shwe_tin/features/shops/data/models/gold_shop_model.dart';
import 'package:shwe_tin/features/shops/data/repositories/gold_shop_repository_impl.dart';
import 'package:shwe_tin/features/shops/domain/repositories/gold_shop_repository.dart';
import 'package:shwe_tin/features/shops/domain/usecases/get_gold_shops.dart';
import 'package:shwe_tin/features/shops/presentation/cubit/gold_shop_cubit.dart';

final GetIt serviceLocator = GetIt.instance;

Future<void> initDependencies({
  required Box<GoldPriceModel> pricesBox,
  required Box<GoldShopModel> shopsBox,
  required Box<GoldDesignModel> designsBox,
  required Box<GoldPriceHistoryEntryModel> historyBox,
  Box<dynamic>? settingsBox,
}) async {
  serviceLocator
    ..registerSingleton<Box<GoldPriceModel>>(pricesBox)
    ..registerSingleton<Box<GoldShopModel>>(shopsBox)
    ..registerSingleton<Box<GoldDesignModel>>(designsBox)
    ..registerSingleton<Box<GoldPriceHistoryEntryModel>>(historyBox)
    // Prices.
    ..registerFactory<GoldPriceLocalDatasource>(
      () => GoldPriceLocalDatasourceImpl(serviceLocator()),
    )
    ..registerFactory<GoldPriceHistoryLocalDatasource>(
      () => GoldPriceHistoryLocalDatasourceImpl(serviceLocator()),
    )
    ..registerFactory<GoldPriceRepository>(
      () => GoldPriceRepositoryImpl(serviceLocator(), serviceLocator()),
    )
    ..registerFactory<GetGoldPrices>(() => GetGoldPrices(serviceLocator()))
    ..registerFactory<RefreshGoldPrices>(
      () => RefreshGoldPrices(serviceLocator()),
    )
    ..registerFactory<GetGoldPriceHistory>(
      () => GetGoldPriceHistory(serviceLocator()),
    )
    ..registerLazySingleton<GoldPriceCubit>(
      () =>
          GoldPriceCubit(serviceLocator(), serviceLocator(), serviceLocator()),
    )
    // Shops.
    ..registerFactory<GoldShopLocalDatasource>(
      () => GoldShopLocalDatasourceImpl(serviceLocator()),
    )
    ..registerFactory<GoldShopRepository>(
      () => GoldShopRepositoryImpl(serviceLocator()),
    )
    ..registerFactory<GetGoldShops>(() => GetGoldShops(serviceLocator()))
    ..registerLazySingleton<GoldShopCubit>(
      () => GoldShopCubit(serviceLocator()),
    )
    // Designs.
    ..registerFactory<GoldDesignLocalDatasource>(
      () => GoldDesignLocalDatasourceImpl(serviceLocator()),
    )
    ..registerFactory<GoldDesignRepository>(
      () => GoldDesignRepositoryImpl(serviceLocator()),
    )
    ..registerFactory<GetGoldDesigns>(() => GetGoldDesigns(serviceLocator()))
    ..registerFactory<ToggleFavorite>(() => ToggleFavorite(serviceLocator()))
    ..registerLazySingleton<GoldDesignCubit>(
      () => GoldDesignCubit(serviceLocator(), serviceLocator()),
    )
    // App-wide UI state.
    ..registerLazySingleton<ThemeCubit>(ThemeCubit.new)
    ..registerLazySingleton<LanguageCubit>(() => LanguageCubit(settingsBox));
}
