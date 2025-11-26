import 'package:felicitup_web_app/app/bloc/app_bloc.dart';
import 'package:felicitup_web_app/core/router/router.dart';
import 'package:felicitup_web_app/data/repositories/repositories.dart';
import 'package:felicitup_web_app/data/resources/resources.dart';
import 'package:felicitup_web_app/gen/l10n.dart';
import 'package:flutter/material.dart';
import 'package:felicitup_web_app/injection/injection_container.dart'
    as injection;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../core/constants/app_constants.dart';
import '../core/theme/theme.dart';

class FelicitupWebApp extends StatelessWidget {
  const FelicitupWebApp({super.key});

  @override
  Widget build(BuildContext context) {
    final appBloc = injection.di<AppBloc>();

    final router = CustomRouter().router;

    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<FelicitupRepository>(
          create: (_) => injection.di<FelicitupFirebaseResource>(),
        ),
      ],
      child: BlocProvider(
        create: (_) => appBloc,
        child: MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: MediaQuery.of(
              context,
            ).textScaler.clamp(minScaleFactor: 0.9, maxScaleFactor: 1),
          ),
          child: MaterialApp.router(
            title: AppConstants.appTitle,
            locale: Locale('ES_es'),
            localizationsDelegates: const [
              IntlTrans.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: IntlTrans.delegate.supportedLocales,
            theme: AppTheme().getTheme(),
            routerConfig: router,
          ),
        ),
      ),
    );
  }
}
