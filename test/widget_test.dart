import 'package:flutter_test/flutter_test.dart';

import 'package:flutter/material.dart';

import 'package:kpi_drive_test_task/models/task_item.dart';
import 'package:kpi_drive_test_task/ui/board/widgets/task_card.dart';

void main() {
  testWidgets('renders task card content', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: TaskCard(
            task: TaskItem(
              id: 42,
              historyId: 420,
              parentId: 7,
              parentName: 'Продажи',
              name: 'Подготовить демонстрацию',
              order: 3,
            ),
          ),
        ),
      ),
    );

    expect(find.text('Подготовить демонстрацию'), findsOneWidget);
  });
}
