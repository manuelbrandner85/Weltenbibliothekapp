import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../services/calls/call_ai_api.dart';
import '../../services/calls/call_controller.dart';
import '../../services/calls/call_extras.dart';
import '../../services/calls/in_app_ringing.dart';
import '../../services/storage_service.dart';
import '../../widgets/wb/wb_role_badge.dart';
import 'call_screen.dart';

/// The ringing screen inside the app.
class IncomingCallScreen extends StatefulWidget {
  const IncomingCallScreen({super.key, required this.call});
  final IncomingCall call;

  @override
  State<IncomingCallScreen> createState() => _IncomingCallScreenState();
}

class _IncomingCallScreenState extends State<IncomingCallScreen> {
  bool _done = false;

  @override
  void initState() {
    super.initState();
    InAppRinging.instance.addListener(_onRinging);
  }

  @override
  void dispose() {
    InAppRinging.instance.removeListener(_onRinging);
    super.dispose();
  }

  /// Answered on the phone's own screen, cancelled or over: close.
  void _onRinging() {
    if (_done) return;
    if (InAppRinging.instance.current?.callId != widget.call.callId) {
      _done = true;
      _leave();
    }
  }

  /// Takes this page away at once. Not with maybePop: that waits a moment,
  /// and when the call page opens in between it keeps this page below it,
  /// ringing for ever with buttons that do nothing.
  void _leave() {
    if (!mounted) return;
    final route = ModalRoute.of(context);
    if (route == null || !route.isActive) return;
    Navigator.of(context)
      ..popUntil((r) => r == route) // an open "Mit Nachricht" sheet
      ..pop();
  }

  void _close() {
    _done = true;
    InAppRinging.instance.dismiss(widget.call.callId);
    _leave();
  }

  Future<void> _accept() async {
    if (_done) return;
    final c = widget.call;
    HapticFeedback.mediumImpact();
    _close();
    unawaited(InAppRinging.stopPhoneRinging(c.callId));
    await CallController.instance.acceptHere(c.callId,
        video: c.video, peerName: c.callerName, peerAvatar: c.callerAvatar);
  }

  Future<void> _decline({String? reply}) async {
    if (_done) return;
    final c = widget.call;
    final messenger = ScaffoldMessenger.maybeOf(context);
    _close();
    unawaited(InAppRinging.stopPhoneRinging(c.callId));
    await CallController.instance.answerQuietly(c.callId, 'decline');
    if (reply == null) return;
    final storage = StorageService();
    final me = (storage.getMaterieProfile()?.username ??
            storage.getEnergieProfile()?.username ??
            '')
        .trim();
    final api = CallAiApi();
    final res = await deliverCallReply(
      callId: c.callId,
      peerId: c.callerId,
      peerName: c.callerName,
      myName: me.isEmpty ? 'Mitglied' : me,
      text: reply,
      push: api.reply,
      chat: PrivateRoomReplyChat(),
    );
    messenger?.showSnackBar(SnackBar(content: Text(res.message)));
  }

  Future<void> _declineWithMessage() async {
    final text = await showQuickReplySheet(context, widget.call.callerName);
    if (text == null || !mounted) return;
    await _decline(reply: text);
  }

  @override
  Widget build(BuildContext context) => IncomingCallView(
        call: widget.call,
        onAccept: _accept,
        onDecline: () => _decline(),
        onMessage: _declineWithMessage,
      );
}

/// The look of the ringing screen (pure, for previews).
class IncomingCallView extends StatelessWidget {
  const IncomingCallView({
    super.key,
    required this.call,
    this.onAccept,
    this.onDecline,
    this.onMessage,
  });
  final IncomingCall call;
  final VoidCallback? onAccept;
  final VoidCallback? onDecline;
  final VoidCallback? onMessage;

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Material(
          color: CallStageInk.night,
          child: Stack(
            fit: StackFit.expand,
            children: [
              CallBackdrop(avatar: call.callerAvatar),
              const IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: [0, 0.4, 1],
                      colors: [
                        Color(0xB30E0B16),
                        Color(0x730E0B16),
                        Color(0xF70E0B16),
                      ],
                    ),
                  ),
                ),
              ),
              SafeArea(
                child: Column(
                  children: [
                    const SizedBox(height: 28),
                    Text(
                      call.kind,
                      style: const TextStyle(
                          color: CallStageInk.gold,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0.2),
                    ),
                    Expanded(
                      child: LayoutBuilder(builder: (context, box) {
                        final size = (box.maxHeight * 0.32).clamp(120.0, 176.0);
                        return Center(
                          child: SingleChildScrollView(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                CallHalo(
                                  name: call.callerName,
                                  url: call.callerAvatar,
                                  size: size,
                                  pulse: true,
                                ),
                                const SizedBox(height: 24),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 28),
                                  child: Text(
                                    call.callerName,
                                    textAlign: TextAlign.center,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: CallStageInk.parchment,
                                      fontSize: 32,
                                      fontWeight: FontWeight.w500,
                                      height: 1.15,
                                      letterSpacing: -0.3,
                                    ),
                                  ),
                                ),
                                WbUserRoleBadge(
                                  identity: call.callerId.isEmpty
                                      ? null
                                      : call.callerId,
                                  size: WbRoleBadgeSize.labelled,
                                  padding: const EdgeInsets.only(top: 10),
                                ),
                                const SizedBox(height: 8),
                                const Text('ruft dich an',
                                    style: TextStyle(
                                        color: CallStageInk.muted,
                                        fontSize: 16)),
                              ],
                            ),
                          ),
                        );
                      }),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(32, 0, 32, 24),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _BigAnswer(
                            label: 'Ablehnen',
                            color: CallStageInk.end,
                            icon: Icons.call_end_rounded,
                            onTap: onDecline,
                          ),
                          _BigAnswer(
                            label: 'Annehmen',
                            color: CallStageInk.accept,
                            icon: call.video
                                ? Icons.videocam_rounded
                                : Icons.phone_rounded,
                            onTap: onAccept,
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: TextButton.icon(
                        onPressed: onMessage,
                        style: TextButton.styleFrom(
                          foregroundColor: CallStageInk.parchment,
                          backgroundColor: const Color(0x1FFFFFFF),
                          minimumSize: const Size(0, 48),
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          shape: const StadiumBorder(),
                        ),
                        icon: const Icon(Icons.chat_bubble_outline_rounded,
                            size: 18, color: CallStageInk.gold),
                        label: const Text('Mit Nachricht ablehnen',
                            style: TextStyle(fontSize: 15)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
}

class _BigAnswer extends StatelessWidget {
  const _BigAnswer({
    required this.label,
    required this.color,
    required this.icon,
    this.onTap,
  });
  final String label;
  final Color color;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: label,
        excludeSemantics: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Material(
              color: color,
              shape: const CircleBorder(),
              elevation: 0,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onTap,
                child: SizedBox(
                  width: 80,
                  height: 80,
                  child: Icon(icon, color: Colors.white, size: 34),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(label,
                style: const TextStyle(
                    color: CallStageInk.parchment, fontSize: 15)),
          ],
        ),
      );
}

/// Ready answers and an own text. Returns the text to send, or null.
Future<String?> showQuickReplySheet(BuildContext context, String callerName) =>
    showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF17121F),
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => QuickReplySheet(callerName: callerName),
    );

class QuickReplySheet extends StatefulWidget {
  const QuickReplySheet({super.key, required this.callerName, this.onPick});
  final String callerName;

  /// For previews; by default the sheet closes with the text.
  final ValueChanged<String>? onPick;

  @override
  State<QuickReplySheet> createState() => _QuickReplySheetState();
}

class _QuickReplySheetState extends State<QuickReplySheet> {
  final TextEditingController _own = TextEditingController();

  @override
  void initState() {
    super.initState();
    _own.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _own.dispose();
    super.dispose();
  }

  void _pick(String text) {
    final clean = cleanCallReply(text);
    if (clean == null) return;
    if (widget.onPick != null) {
      widget.onPick!(clean);
    } else {
      Navigator.of(context).pop(clean);
    }
  }

  @override
  Widget build(BuildContext context) {
    final first = widget.callerName.trim().split(RegExp(r'\s+')).first;
    final canSend = cleanCallReply(_own.text) != null;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(0, 12, 0, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0x40F4ECDD),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 4),
                child: Text('Ablehnen und $first schreiben',
                    style: const TextStyle(
                        color: CallStageInk.parchment,
                        fontSize: 20,
                        fontWeight: FontWeight.w500)),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(24, 0, 24, 12),
                child: Text('Die Nachricht kommt im privaten Chat an.',
                    style: TextStyle(color: CallStageInk.muted, fontSize: 14)),
              ),
              for (final r in callQuickReplies)
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                  leading: const Icon(Icons.chat_bubble_outline_rounded,
                      color: CallStageInk.gold, size: 20),
                  title: Text(r,
                      style: const TextStyle(
                          color: CallStageInk.parchment, fontSize: 16)),
                  onTap: () => _pick(r),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 16, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _own,
                        maxLength: callReplyMaxLength,
                        textInputAction: TextInputAction.send,
                        onSubmitted: _pick,
                        style: const TextStyle(color: CallStageInk.parchment),
                        cursorColor: CallStageInk.gold,
                        decoration: InputDecoration(
                          hintText: 'Eigene Nachricht',
                          hintStyle: const TextStyle(color: CallStageInk.faint),
                          counterText: '',
                          filled: true,
                          fillColor: const Color(0x14FFFFFF),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 14),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      tooltip: 'Senden',
                      onPressed: canSend ? () => _pick(_own.text) : null,
                      icon: Icon(Icons.send_rounded,
                          color:
                              canSend ? CallStageInk.gold : CallStageInk.faint),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
