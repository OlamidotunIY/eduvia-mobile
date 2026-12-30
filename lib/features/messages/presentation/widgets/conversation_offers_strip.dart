/// Purpose:
///   Compact strip mounted inside Mobile `MessagesChatRoomPane` showing any
///   custom enrollment/tuition offers for the active conversation.
library;

import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/features/messages/data/datasources/messages_remote_data_source.dart';
import 'package:eduvia_mobile/features/messages/presentation/widgets/custom_offer_card.dart';
import 'package:flutter/material.dart';

class ConversationOffersStrip extends StatefulWidget {
  const ConversationOffersStrip({
    super.key,
    required this.conversationId,
    required this.currentUserId,
  });

  final String conversationId;
  final String currentUserId;

  @override
  State<ConversationOffersStrip> createState() =>
      _ConversationOffersStripState();
}

class _ConversationOffersStripState extends State<ConversationOffersStrip> {
  final _remote = sl<MessagesRemoteDataSource>();
  List<CustomOfferItem> _offers = const [];
  String? _busyId;
  String? _loadedForId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _ensureLoaded();
  }

  @override
  void didUpdateWidget(covariant ConversationOffersStrip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.conversationId != widget.conversationId) {
      _ensureLoaded();
    }
  }

  Future<void> _ensureLoaded() async {
    if (widget.conversationId.isEmpty || _loadedForId == widget.conversationId) {
      return;
    }
    _loadedForId = widget.conversationId;
    await _reload();
  }

  Future<void> _reload() async {
    try {
      final list = await _remote.listCustomOffers(
        conversationId: widget.conversationId,
      );
      if (!mounted) return;
      setState(() => _offers = list);
    } on Object {
      // Quietly omit strip if caller has no offers or endpoint is unreachable.
    }
  }

  Future<void> _respond(String offerId, bool accept) async {
    setState(() => _busyId = offerId);
    try {
      if (accept) {
        await _remote.acceptCustomOffer(offerId);
      } else {
        await _remote.declineCustomOffer(offerId);
      }
      await _reload();
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_offers.isEmpty) return const SizedBox.shrink();
    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 200),
      child: ListView.separated(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
        itemCount: _offers.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (ctx, i) {
          final offer = _offers[i];
          return CustomOfferCard(
            offer: offer,
            isParentRecipient: offer.parentUserId == widget.currentUserId,
            busy: _busyId == offer.id,
            onAccept: () => _respond(offer.id, true),
            onDecline: () => _respond(offer.id, false),
          );
        },
      ),
    );
  }
}
