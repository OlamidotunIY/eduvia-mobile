import 'package:eduvia_mobile/core/common/widgets/eduvia_header.dart';
import 'package:eduvia_mobile/features/marketplace/presentation/pages/my_applications_page.dart';
import 'package:flutter/material.dart';

/// Teacher applications tracker section backed directly by `GET /marketplace/my-applications`.
class TeacherApplicationsSectionPage extends StatelessWidget {
  const TeacherApplicationsSectionPage({super.key, this.embedded = false});

  final bool embedded;

  @override
  Widget build(BuildContext context) {
    if (embedded) {
      return const MyApplicationsPage(embedded: true);
    }

    return const Scaffold(
      body: Column(
        children: [
          EduviaHeader(
            title: 'My applications',
            subtitle: 'Review submitted academy teaching requests',
            showBackButton: true,
          ),
          Expanded(child: MyApplicationsPage(embedded: true)),
        ],
      ),
    );
  }
}
