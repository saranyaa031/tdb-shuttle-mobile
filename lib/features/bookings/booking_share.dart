import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/theme/app_tokens.dart';
import '../../l10n/generated/app_localizations.dart';

Future<void> shareBookingPageLink(String message) {
  return SharePlus.instance.share(ShareParams(text: message));
}

Future<void> copyBookingPageLink(String link) {
  return Clipboard.setData(ClipboardData(text: link));
}

class BookingPageShareActions extends StatelessWidget {
  const BookingPageShareActions({
    super.key,
    required this.link,
    required this.shareMessage,
  });

  final String link;
  final String shareMessage;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SelectableText(
          link,
          key: const Key('bookingPageLink'),
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            Semantics(
              button: true,
              label: l10n.semanticsShareBookingPage,
              child: FilledButton.tonalIcon(
                key: const Key('shareBookingPage'),
                onPressed: () => shareBookingPageLink(shareMessage),
                style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
                icon: const Icon(Icons.share_outlined, size: AppIconSize.md),
                label: Text(l10n.shareBookingPage),
              ),
            ),
            Semantics(
              button: true,
              label: l10n.semanticsCopyBookingPageLink,
              child: OutlinedButton.icon(
                key: const Key('copyBookingPageLink'),
                onPressed: () async {
                  await copyBookingPageLink(link);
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
