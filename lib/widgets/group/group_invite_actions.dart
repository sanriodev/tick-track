import 'package:ticktrack/l10n/l10n.dart';
import 'package:ticktrack/models/group/group_api_model.dart';
import 'package:ticktrack/state/pending_join_store.dart';
import 'package:ticktrack/util/haptics.dart';
import 'package:ticktrack/ui/sheet_text.dart';
import 'package:flutter/material.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

class GroupInviteActions extends StatelessWidget {
  final Group group;

  const GroupInviteActions({super.key, required this.group});

  Future<void> _shareLink(BuildContext context) async {
    final RenderBox? box = context.findRenderObject() as RenderBox?;
    final Rect? origin =
        box != null ? box.localToGlobal(Offset.zero) & box.size : null;
    await SharePlus.instance.share(ShareParams(
      text: context.l10n.inviteShareText(
        group.name,
        inviteLinkFor(group.joinCode),
        group.joinCode,
      ),
      subject: context.l10n.inviteShareSubject(group.name),
      sharePositionOrigin: origin,
    ));
    Haptics.tap();
  }

  Future<void> _showQrCode(BuildContext context) async {
    await showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        titleTextStyle: SheetText.of(context).heading,
        contentTextStyle: SheetText.of(context).body,
        title: Text(context.l10n.inviteQrTitle(group.name)),
        content: SizedBox(
          width: 240,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: QrImageView(
                  data: inviteLinkFor(group.joinCode),
                  size: 216,
                  backgroundColor: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              Text(context.l10n.inviteQrHint, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              SelectableText(
                group.joinCode,
                style: const TextStyle(
                  letterSpacing: 4,
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(context.l10n.close),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Builder(
            builder: (BuildContext buttonContext) => OutlinedButton.icon(
              onPressed: () => _shareLink(buttonContext),
              icon: const Icon(PhosphorIconsRegular.shareNetwork, size: 18),
              label: Text(context.l10n.inviteShareLink),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _showQrCode(context),
            icon: const Icon(PhosphorIconsRegular.qrCode, size: 18),
            label: Text(context.l10n.inviteShowQr),
          ),
        ),
      ],
    );
  }
}
