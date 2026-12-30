import 'package:eduvia_mobile/core/theme/theme.dart';
import 'package:eduvia_mobile/features/progress/domain/entities/student_mastery_node.dart';
import 'package:eduvia_mobile/features/progress/presentation/widgets/mastery_node_detail_sheet.dart';
import 'package:eduvia_mobile/features/progress/presentation/widgets/mastery_path_graph.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('StudentMasteryNode.fromJson handles raw and enriched API shapes', () {
    final raw = StudentMasteryNode.fromJson({
      'id': 'mr-1',
      'curriculumNodeId': 'node-raw-1',
      'masteryLevel': 0.85,
      'assessmentCount': 3,
      'lastUpdatedAt': '2026-12-30T12:00:00.000Z',
    });
    expect(raw.nodeId, 'node-raw-1');
    expect(raw.scorePercent, 85);
    expect(raw.status, MasteryNodeStatus.mastered);
    expect(raw.displayUnit, 'General Strand');

    final enriched = StudentMasteryNode.fromJson({
      'nodeId': 'node-2',
      'topicName': 'Similar Triangles',
      'subjectName': 'Measurement & Trigonometry',
      'curriculumCode': 'MFM2P-MT1',
      'score': 62,
      'status': 'in_progress',
      'assessmentCount': 2,
      'teacherAssessedScore': 0.7,
      'systemCalculatedScore': 0.57,
    });
    expect(enriched.displayTitle, 'Similar Triangles');
    expect(enriched.displayUnit, 'Measurement & Trigonometry');
    expect(enriched.curriculumCode, 'MFM2P-MT1');
    expect(enriched.scorePercent, 62);
    expect(enriched.status, MasteryNodeStatus.inProgress);
  });

  testWidgets('MasteryPathGraph renders units, handles tap, and opens detail sheet', (
    tester,
  ) async {
    final node = const StudentMasteryNode(
      nodeId: 'node-1',
      topicName: 'Quadratic Relations',
      subjectName: 'Algebra',
      curriculumCode: 'MPM2D-A1',
      scorePercent: 90,
      status: MasteryNodeStatus.mastered,
      assessmentCount: 4,
    );
    MasteryPathItem? tapped;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightThemeMode,
        home: Scaffold(
          body: SingleChildScrollView(
            child: Builder(
              builder: (context) => MasteryPathGraph(
                items: [node.toPathItem()],
                onNodeTap: (item) {
                  tapped = item;
                  showMasteryNodeDetailSheet(
                    context: context,
                    node: node,
                    canOverride: true,
                    onSaveOverride: (_) async {},
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Algebra'), findsOneWidget);
    expect(find.text('100%'), findsOneWidget);
    expect(find.text('Quadratic Relations'), findsOneWidget);

    await tester.tap(find.byType(InkWell).first);
    await tester.pumpAndSettle();

    expect(tapped?.nodeId, 'node-1');
    expect(find.text('Mastered'), findsOneWidget);
    expect(find.text('Teacher Mastery Override'), findsOneWidget);
    expect(find.text('Save override'), findsOneWidget);
  });
}
