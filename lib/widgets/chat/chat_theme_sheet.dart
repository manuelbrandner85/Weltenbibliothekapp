// Appearance of the live chat: photo behind the messages, text size,
// darkness and moving light. Saved on this phone, separately per world.

import 'package:flutter/material.dart';

import '../../services/chat/chat_theme_service.dart';
import '../wb/wb_remote_picture.dart';
import 'chat_world_style.dart';

class ChatThemeSheet extends StatefulWidget {
  const ChatThemeSheet({super.key, required this.style, this.service});

  final ChatWorldStyle style;
  final ChatThemeService? service;

  static Future<void> show(BuildContext context, ChatWorldStyle style) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: style.pageTone,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => FractionallySizedBox(
        heightFactor: 0.8,
        child: ChatThemeSheet(style: style),
      ),
    );
  }

  @override
  State<ChatThemeSheet> createState() => _ChatThemeSheetState();
}

class _ChatThemeSheetState extends State<ChatThemeSheet> {
  ChatThemeService get _svc => widget.service ?? ChatThemeService.instance;
  ChatPersonalTheme get _t => _svc.of(widget.style.key);

  void _set(ChatPersonalTheme t) {
    _svc.save(widget.style.key, t);
    setState(() {});
  }

  static const _sizeLabels = <double, String>{
    0.9: 'Klein',
    1.0: 'Normal',
    1.15: 'Groß',
    1.3: 'Sehr groß',
  };

  @override
  Widget build(BuildContext context) {
    final s = widget.style;
    final t = _t;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
      children: [
        Center(
          child: Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
                color: Colors.white24, borderRadius: BorderRadius.circular(2)),
          ),
        ),
        const SizedBox(height: 14),
        const Text('Aussehen des Chats',
            style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text('Design dieser Welt: ${s.designName}. Nur auf diesem Handy.',
            style: const TextStyle(color: Colors.white70, fontSize: 14)),
        const SizedBox(height: 18),
        _label('Hintergrund'),
        SizedBox(
          height: 118,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: ChatPersonalTheme.backdrops.length,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (_, i) {
              final b = ChatPersonalTheme.backdrops[i];
              final selected = b.key == t.backdrop;
              return Semantics(
                button: true,
                selected: selected,
                label: 'Hintergrund ${b.label}',
                child: GestureDetector(
                  onTap: () => _set(t.copyWith(backdrop: b.key)),
                  child: Column(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 104,
                        height: 82,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: selected ? s.accent : Colors.white24,
                            width: selected ? 3 : 1,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(11),
                          child: WBRemotePicture(
                            b.asset ?? s.roomAsset,
                            width: 104,
                            height: 82,
                            fit: BoxFit.cover,
                            fallback: ColoredBox(color: s.otherBubble),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      SizedBox(
                        width: 104,
                        child: Text(b.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: selected ? Colors.white : Colors.white70,
                                fontSize: 13,
                                fontWeight: selected
                                    ? FontWeight.w700
                                    : FontWeight.w400)),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 18),
        _label('Schriftgröße'),
        Wrap(
          spacing: 8,
          children: [
            for (final v in ChatPersonalTheme.textScales)
              ChoiceChip(
                label: Text(_sizeLabels[v] ?? '$v',
                    style: TextStyle(
                        color: Colors.white, fontSize: 14 * v)),
                selected: t.textScale == v,
                selectedColor: s.accent.withValues(alpha: 0.35),
                backgroundColor: Colors.white.withValues(alpha: 0.06),
                side: BorderSide(color: s.accent.withValues(alpha: 0.5)),
                onSelected: (_) => _set(t.copyWith(textScale: v)),
              ),
          ],
        ),
        const SizedBox(height: 18),
        _label('Helligkeit des Fotos'),
        Row(children: [
          const Icon(Icons.wb_sunny_rounded, color: Colors.white70),
          Expanded(
            child: Slider(
              value: t.dim,
              min: 0.5,
              max: 0.9,
              divisions: 8,
              activeColor: s.accent,
              label: t.dim <= 0.6
                  ? 'hell'
                  : (t.dim >= 0.8 ? 'dunkel' : 'mittel'),
              semanticFormatterCallback: (v) =>
                  v <= 0.6 ? 'hell' : (v >= 0.8 ? 'dunkel' : 'mittel'),
              onChanged: (v) => _set(t.copyWith(dim: v)),
            ),
          ),
          const Icon(Icons.dark_mode_rounded, color: Colors.white70),
        ]),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          activeThumbColor: s.accent,
          title: const Text('Licht im Raum bewegt sich',
              style: TextStyle(color: Colors.white, fontSize: 16)),
          subtitle: const Text('Aus, wenn dein Handy weniger Bewegung wünscht.',
              style: TextStyle(color: Colors.white70, fontSize: 13)),
          value: t.motion,
          onChanged: (v) => _set(t.copyWith(motion: v)),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          activeThumbColor: s.accent,
          title: const Text('Kompakt',
              style: TextStyle(color: Colors.white, fontSize: 16)),
          subtitle: const Text('Weniger Abstand zwischen Nachrichten.',
              style: TextStyle(color: Colors.white70, fontSize: 13)),
          value: t.compact,
          onChanged: (v) => _set(t.copyWith(compact: v)),
        ),
        const SizedBox(height: 8),
        TextButton.icon(
          onPressed: () => _set(const ChatPersonalTheme()),
          icon: const Icon(Icons.restart_alt_rounded),
          label: const Text('Zurücksetzen'),
          style: TextButton.styleFrom(foregroundColor: s.nameColor),
        ),
      ],
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text,
            style: TextStyle(
                color: widget.style.nameColor,
                fontSize: 15,
                fontWeight: FontWeight.w700)),
      );
}
