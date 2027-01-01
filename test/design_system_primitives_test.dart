import 'package:eduvia_mobile/core/common/widgets/eduvia_data_table/eduvia_data_table.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_data_table/eduvia_data_table_column.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_data_view_toggle.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_page_header_row.dart';
import 'package:eduvia_mobile/core/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Design system primitives render cleanly with semantics at 360x780', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    addTearDown(handle.dispose);

    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    var viewMode = EduviaDataViewMode.table;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightThemeMode,
        home: Scaffold(
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(12),
              child: StatefulBuilder(
                builder: (context, setState) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    EduviaPageHeaderRow(
                      leading: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text('Classrooms'),
                          Text('Active classes and schedules'),
                        ],
                      ),
                      trailing: EduviaDataViewToggle(
                        mode: viewMode,
                        onChanged: (next) => setState(() => viewMode = next),
                      ),
                    ),
                    const SizedBox(height: 12),
                    EduviaDataTable<String>(
                      items: const ['Grade 10 Math', 'Physics Lab'],
                      columns: [
                        EduviaDataTableColumn<String>(
                          id: 'name',
                          label: 'Classroom',
                          minWidth: 160,
                          cellBuilder: (ctx, item) => Text(item),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Classrooms'), findsOneWidget);
    expect(find.text('Grade 10 Math'), findsOneWidget);

    await tester.tap(find.byTooltip('Card view'));
    await tester.pump();
    expect(viewMode, EduviaDataViewMode.card);
  });
}
