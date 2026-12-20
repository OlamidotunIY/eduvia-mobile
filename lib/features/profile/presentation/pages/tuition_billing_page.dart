import 'package:eduvia_mobile/core/common/widgets/eduvia_empty_state.dart';
import 'package:eduvia_mobile/features/profile/presentation/models/profile_section.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/profile_sub_page_scaffold.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/profile_sub_tab_bar.dart';
import 'package:flutter/material.dart';

/// Parent tuition subscriptions, payment methods, invoices & refund requests.
class TuitionBillingPage extends StatefulWidget {
  const TuitionBillingPage({super.key, this.embedded = false});

  final bool embedded;

  @override
  State<TuitionBillingPage> createState() => _TuitionBillingPageState();
}

class _TuitionBillingPageState extends State<TuitionBillingPage> {
  String _selectedTab = 'subscriptions';

  @override
  Widget build(BuildContext context) {
    final tabs = describeProfileSection(ProfileSectionId.parentBilling).subTabs;
    final emptyMeta = switch (_selectedTab) {
      'payment_methods' => (
          Icons.credit_card_outlined,
          'No saved payment methods',
          'Cards and AutoPay tuition preferences will appear here once connected.',
        ),
      'invoices' => (
          Icons.description_outlined,
          'No invoices or refunds',
          'Receipts, invoice PDFs, and enrollment refund requests will appear here.',
        ),
      _ => (
          Icons.autorenew_rounded,
          'No active tuition subscriptions',
          'Enrolled classes, renewal cadence, and pause/cancel controls will appear here.',
        ),
    };

    return ProfileSubPageScaffold(
      title: 'Tuition & billing',
      subtitle: 'Subscriptions, payment methods, invoices & refunds',
      embedded: widget.embedded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ProfileSubTabBar(
            tabs: tabs,
            selectedId: _selectedTab,
            onSelected: (id) => setState(() => _selectedTab = id),
          ),
          const SizedBox(height: 28),
          EduviaEmptyState(
            icon: emptyMeta.$1,
            title: emptyMeta.$2,
            description: emptyMeta.$3,
          ),
        ],
      ),
    );
  }
}
