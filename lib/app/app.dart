import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'package:shwe_tin/app/home_shell.dart';
import 'package:shwe_tin/core/common/cubits/theme_cubit.dart';
import 'package:shwe_tin/core/localization/app_language.dart';
import 'package:shwe_tin/core/localization/language_cubit.dart';
import 'package:shwe_tin/core/theme/app_theme.dart';
import 'package:shwe_tin/features/designs/presentation/cubit/gold_design_cubit.dart';
import 'package:shwe_tin/features/prices/presentation/cubit/gold_price_cubit.dart';
import 'package:shwe_tin/features/shops/presentation/cubit/gold_shop_cubit.dart';
import 'package:shwe_tin/init_dependencies.dart';

class ShweTinApp extends StatelessWidget {
  const ShweTinApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<LanguageCubit>(
          create: (_) => serviceLocator<LanguageCubit>(),
        ),
        BlocProvider<ThemeCubit>(create: (_) => serviceLocator<ThemeCubit>()),
        BlocProvider<GoldPriceCubit>(
          create: (_) => serviceLocator<GoldPriceCubit>()..loadPrices(),
        ),
        BlocProvider<GoldShopCubit>(
          create: (_) => serviceLocator<GoldShopCubit>()..loadShops(),
        ),
        BlocProvider<GoldDesignCubit>(
          create: (_) => serviceLocator<GoldDesignCubit>()..loadDesigns(),
        ),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return BlocBuilder<LanguageCubit, AppLanguage>(
            builder: (context, language) {
              return MaterialApp(
                title: 'Shwe Tin',
                debugShowCheckedModeBanner: false,
                theme: AppTheme.light,
                darkTheme: AppTheme.dark,
                themeMode: themeMode,
                locale: language.locale,
                supportedLocales: const [Locale('en'), Locale('my')],
                localizationsDelegates: const [
                  GlobalMaterialLocalizations.delegate,
                  GlobalWidgetsLocalizations.delegate,
                  GlobalCupertinoLocalizations.delegate,
                ],
                home: const HomeShell(),
              );
            },
          );
        },
      ),
    );
  }
}
