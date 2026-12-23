import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../../api/models.dart';
import '../../core/routing/booking_link.dart';
import '../../core/theme/app_tokens.dart';
import '../../l10n/generated/app_localizations.dart';

Future<void> shareBookingLink({
  required Booking booking,
  required String message,
}) {
  return SharePlus.instance.share(
    ShareParams(text: message, subject: booking.id),
  );
}

Future<void> copyBookingLink(String link) {
  return Clipboard.setData(ClipboardData(text: link));
}

class BookingShareActions extends StatelessWidget {
  const BookingShareActions({
    super.key,
    required this.booking,
    required this.shareMessage,
  });

  final Booking booking;
  final String shareMessage;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final link = bookingDeepLink(phone: booking.phone, bookingId: booking.id);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SelectableText(
          link,
          key: Key('bookingLink-${booking.id}'),
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            Semantics(
              button: true,
              label: l10n.semanticsShareBooking(booking.id),
              child: FilledButton.tonalIcon(
                key: Key('shareBooking-${booking.id}'),
                onPressed: () =>
                    shareBookingLink(booking: booking, message: shareMessage),
                style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
                icon: const Icon(Icons.share_outlined, size: AppIconSize.md),
                label: Text(l10n.shareBooking),
              ),
            ),
            Semantics(
              button: true,
              label: l10n.semanticsCopyBookingLink(booking.id),
              child: OutlinedButton.icon(
                key: Key('copyBookingLink-${booking.id}'),
                onPressed: () async {
                  await copyBookingLink(link);
                  if (!context.mounted) {
                    return;
                  }
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(l10n.bookingLinkCopied)),
                  );
                },
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(48, 48),
                ),
                icon: const Icon(Icons.link, size: AppIconSize.md),
                label: Text(l10n.copyBookingLink),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
