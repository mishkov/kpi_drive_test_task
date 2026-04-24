import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/board_api_client.dart';
import '../repositories/board_repository_impl.dart';
import 'theme/app_theme.dart';
import '../ui/board/bloc/board_bloc.dart';
import '../ui/board/pages/board_page.dart';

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
              title: 'KPI Drive Kanban Test Task',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.build(),
              home: const BoardPage(),
            ),
          );
        },
      ),
    );
  }
}
