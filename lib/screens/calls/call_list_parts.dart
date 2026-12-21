// Building blocks of the call list: week summary, filter chips, search,
// quiet time, people called often, the bar while choosing several calls.

import 'package:flutter/material.dart';

import '../../services/calls/call_api.dart';
import '../../services/calls/call_log_groups.dart';
import '../../services/calls/call_quiet.dart';
import 'call_screen.dart' show CallAvatar;
import 'call_sheets.dart';

/// A soft card all blocks of the page sit on.
BoxDecoration callCard({double radius = 20}) => BoxDecoration(
      color: CallInk.raised,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: CallInk.line),
    );

/// Three numbers side by side: calls, talking time, missed.
class CallSumsCard extends StatelessWidget {
  const CallSumsCard({super.key, required this.title, required this.sums});
  final String title;
  final CallSums sums;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
        decoration: callCard(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: const TextStyle(color: CallInk.text3, fontSize: 13)),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Number('${sums.count}', sums.count == 1 ? 'Anruf' : 'Anrufe'),
                _Number(talkTime(sums.seconds), 'gesprochen', wide: true),
                _Number('${sums.missed}', 'verpasst',
                    color: sums.missed > 0 ? CallInk.missed : CallInk.text),
              ],
            ),
          ],
        ),
      );
}

class _Number extends StatelessWidget {
  const _Number(this.value, this.label,
      {this.color = CallInk.text, this.wide = false});
  final String value;
  final String label;
  final Color color;
  final bool wide;

  @override
  Widget build(BuildContext context) => Expanded(
        flex: wide ? 3 : 2,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(value,
                    maxLines: 1,
                    style: TextStyle(
                        color: color,
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                        fontFeatures: const [FontFeature.tabularFigures()])),
              ),
            ),
            const SizedBox(height: 2),
            Text(label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: CallInk.text3, fontSize: 13)),
          ],
        ),
      );
}

/// Alle, Verpasst, Eingehend, Ausgehend, Video.
class CallFilterBar extends StatelessWidget {
  const CallFilterBar({super.key, required this.value, required this.onChange});
  final CallLogFilter value;
  final ValueChanged<CallLogFilter> onChange;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
        child: Row(
          children: [
            for (final f in CallLogFilter.values)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Semantics(
                  button: true,
                  selected: f == value,
                  child: Material(
                    color: f == value ? CallInk.gold : CallInk.raised,
                    shape: StadiumBorder(
                        side: BorderSide(
                            color: f == value ? CallInk.gold : CallInk.line)),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => onChange(f),
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 44),
                        alignment: Alignment.center,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(f.label,
                            style: TextStyle(
                                color:
                                    f == value ? CallInk.page : CallInk.text2,
                                fontSize: 14,
                                fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
}

/// Search by name.
class CallSearchField extends StatelessWidget {
  const CallSearchField(
      {super.key,
      required this.controller,
      required this.onChange,
      required this.onClose});
  final TextEditingController controller;
  final ValueChanged<String> onChange;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        child: TextField(
          controller: controller,
          autofocus: true,
          onChanged: onChange,
          textInputAction: TextInputAction.search,
          style: const TextStyle(color: CallInk.text, fontSize: 16),
          cursorColor: CallInk.gold,
          decoration: InputDecoration(
            hintText: 'Name suchen',
            hintStyle: const TextStyle(color: CallInk.text3),
            filled: true,
            fillColor: CallInk.raised,
            prefixIcon: const Icon(Icons.search_rounded, color: CallInk.text3),
            suffixIcon: IconButton(
              tooltip: 'Suche schließen',
              onPressed: onClose,
              icon: const Icon(Icons.close_rounded, color: CallInk.text3),
            ),
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none),
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: CallInk.gold)),
          ),
        ),
      );
}

/// Shows that quiet time is on, and ends it.
class CallQuietBanner extends StatelessWidget {
  const CallQuietBanner(
      {super.key, required this.until, required this.now, required this.onEnd});
  final DateTime until;
  final DateTime now;
  final VoidCallback onEnd;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        padding: const EdgeInsets.fromLTRB(16, 8, 6, 8),
        decoration: callCard(radius: 16),
        child: Row(
          children: [
            const Icon(Icons.bedtime_rounded, color: CallInk.gold, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text('Nicht stören bis ${quietUntil(until, now)}',
                  style: const TextStyle(color: CallInk.text, fontSize: 14)),
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: CallInk.gold),
              onPressed: onEnd,
              child: const Text('Beenden'),
            ),
          ],
        ),
      );
}

/// "18:30 Uhr", "morgen, 8:00 Uhr".
String quietUntil(DateTime until, DateTime now) {
  final hm = '${until.hour}:${until.minute.toString().padLeft(2, '0')} Uhr';
  final day = DateTime(until.year, until.month, until.day);
  return day == DateTime(now.year, now.month, now.day) ? hm : 'morgen, $hm';
}

/// How long to be left alone. Pops the end of the quiet time.
class QuietChoiceSheet extends StatelessWidget {
  const QuietChoiceSheet({super.key, required this.now});
  final DateTime now;

  @override
  Widget build(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 20, 20, 4),
            child: Text('Nicht stören',
                style: TextStyle(
                    color: CallInk.text,
                    fontSize: 20,
                    fontWeight: FontWeight.w600)),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Text(
              'Wer dich anruft, sieht vorher, dass du Ruhe möchtest. '
              'Andere Meldungen kommen erst danach.',
              style:
                  TextStyle(color: CallInk.text2, fontSize: 14, height: 1.45),
            ),
          ),
          for (final h in const [1, 4])
            SheetChoice(
              icon: Icons.bedtime_rounded,
              label: h == 1 ? 'Für eine Stunde' : 'Für $h Stunden',
              detail: 'bis ${quietUntil(now.add(Duration(hours: h)), now)}',
              onTap: () => Navigator.pop(context, now.add(Duration(hours: h))),
            ),
          SheetChoice(
            icon: Icons.bedtime_rounded,
            label: 'Bis zum Morgen',
            detail: 'bis ${quietUntil(nextMorning(now), now)}',
            onTap: () => Navigator.pop(context, nextMorning(now)),
          ),
          const SizedBox(height: 12),
        ],
      );
}

/// People I call with most, one tap to their page.
class FrequentPeople extends StatelessWidget {
  const FrequentPeople({super.key, required this.people, required this.onOpen});
  final List<CallMember> people;
  final ValueChanged<CallMember> onOpen;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 100,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: people.length,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (_, i) {
            final p = people[i];
            return Material(
              type: MaterialType.transparency,
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => onOpen(p),
                child: SizedBox(
                  width: 76,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Column(
                      children: [
                        CallAvatar(name: p.name, url: p.avatar, size: 56),
                        const SizedBox(height: 8),
                        Text(p.name.split(' ').first,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: CallInk.text2, fontSize: 13)),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      );
}

/// Bar at the bottom while several calls are being chosen.
class CallSelectionBar extends StatelessWidget {
  const CallSelectionBar({
    super.key,
    required this.count,
    required this.all,
    required this.onAll,
    required this.onDelete,
  });
  final int count;
  final bool all;
  final VoidCallback onAll;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) => Material(
        color: CallInk.sheet,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 16, 10),
            child: Row(
              children: [
                TextButton(
                  style: TextButton.styleFrom(foregroundColor: CallInk.gold),
                  onPressed: onAll,
                  child: Text(all ? 'Keine' : 'Alle auswählen'),
                ),
                const Spacer(),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: CallInk.missed,
                    foregroundColor: CallInk.page,
                    disabledBackgroundColor: CallInk.raised,
                    disabledForegroundColor: CallInk.text3,
                    minimumSize: const Size(0, 48),
                  ),
                  onPressed: count == 0 ? null : onDelete,
                  icon: const Icon(Icons.delete_outline_rounded, size: 20),
                  label: Text(count == 0 ? 'Entfernen' : '$count entfernen'),
                ),
              ],
            ),
          ),
        ),
      );
}
