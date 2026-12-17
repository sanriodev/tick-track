// ignore_for_file: use_build_context_synchronously

import 'package:ticktrack/backend/service/backend_service.dart';
import 'package:ticktrack/l10n/l10n.dart';
import 'package:ticktrack/models/group/group_api_model.dart';
import 'package:ticktrack/state/group_context.dart';
import 'package:ticktrack/state/pending_join_store.dart';
import 'package:ticktrack/util/haptics.dart';
import 'package:ticktrack/util/helpers.dart';
import 'package:blvckleg_dart_core/service/auth_backend_service.dart';
import 'package:flutter/material.dart';
import 'package:phosphor_icons/phosphor_icons.dart';

class JoinGroupScreen extends StatefulWidget {
  final String joinCode;

  const JoinGroupScreen({super.key, required this.joinCode});

  @override
  State<JoinGroupScreen> createState() => _JoinGroupScreenState();
}

class _JoinGroupScreenState extends State<JoinGroupScreen> {
  bool _isJoining = false;

  String get _normalizedCode => normalizeJoinCode(widget.joinCode);

  bool get _isLoggedIn => AuthBackend().loggedInUser?.user != null;

  @override
  void initState() {
    super.initState();
    if (!_isLoggedIn) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _rememberAndLogin());
    }
  }

  Future<void> _rememberAndLogin() async {
    await PendingJoinStore().remember(_normalizedCode);
    await navigateToRoute(context, 'login');
  }

  Future<void> _join() async {
    setState(() => _isJoining = true);
    try {
      final Group group = await Backend().joinGroup(_normalizedCode);
      await PendingJoinStore().clear();
      await GroupContext().refresh();
      await GroupContext().setActiveGroup(group);
      Haptics.tap();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.inviteJoined(group.name))),
      );
      await navigateToRoute(context, 'home');
    } catch (e) {
      setState(() => _isJoining = false);
      await showBackendError(context, e, context.l10n.groupJoinFailed);
    }
  }

  Future<void> _decline() async {
    await PendingJoinStore().clear();
    await navigateAfterAuth(context);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    if (!_isLoggedIn) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(PhosphorIconsRegular.userPlus,
                  size: 64, color: theme.primaryColor),
              const SizedBox(height: 24),
              Text(
                context.l10n.inviteJoinTitle,
                textAlign: TextAlign.center,
                style: theme.primaryTextTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                context.l10n.inviteJoinMessage,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),
              SelectableText(
                _normalizedCode,
                textAlign: TextAlign.center,
                style: theme.primaryTextTheme.titleMedium?.copyWith(
                  letterSpacing: 6,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: _isJoining || _normalizedCode.isEmpty ? null : _join,
                icon: _isJoining
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(PhosphorIconsRegular.userPlus),
                label: Text(context.l10n.inviteJoinButton),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: _isJoining ? null : _decline,
                child: Text(context.l10n.inviteJoinDecline),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
