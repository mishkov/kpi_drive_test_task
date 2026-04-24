import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../data/board_api_client.dart';
import '../repositories/board_repository_impl.dart';
import '../ui/board/bloc/board_bloc.dart';
import '../ui/board/pages/board_page.dart';
import 'theme/app_theme.dart';

class KpiDriveApp extends StatelessWidget {
  const KpiDriveApp({super.key});

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider(
      create: (_) => BoardRepositoryImpl(apiClient: const BoardApiClient()),
      child: Builder(
        builder: (context) {
          return BlocProvider(
            create: (_) =>
                BoardBloc(repository: context.read<BoardRepositoryImpl>())
                  ..add(const BoardRequested()),
            child: MaterialApp(
              title: 'Канбан-доска KPI Drive',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.build(),
              locale: const Locale('ru'),
              supportedLocales: const [Locale('ru')],
              localizationsDelegates: const [
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              home: const BoardPage(),
            ),
          );
        },
      ),
    );
  }
}
