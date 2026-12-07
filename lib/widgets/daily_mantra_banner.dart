// The mantra of the day.

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:flutter/services.dart';

import '../services/daily_mantra_service.dart';
import '../utils/wb_toast.dart';
import 'wb/wb_panel.dart';

class DailyMantraBanner extends StatefulWidget {
  const DailyMantraBanner({super.key});

  @override
  State<DailyMantraBanner> createState() => _DailyMantraBannerState();
}

class _DailyMantraBannerState extends State<DailyMantraBanner> {
  Mantra? _mantra;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final m = await DailyMantraService.instance.today();
    if (mounted) setState(() => _mantra = m);
  }

  @override
  Widget build(BuildContext context) {
    final m = _mantra;
    if (m == null || m.text.isEmpty) return const SizedBox.shrink();

    final source =
        [m.author, m.tradition].where((s) => s != null && s.isNotEmpty);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: WBPanel(
        world: WBWorld.energie,
        padding: const EdgeInsets.fromLTRB(18, 14, 8, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Mantra des Tages',
                    style: TextStyle(color: Colors.white60, fontSize: 14),
                  ),
                ),
                IconButton(
                  tooltip: 'Mantra kopieren',
                  icon: Icon(
                    Icons.copy_rounded,
                    color: context.wb.palette(WBWorld.energie).primary,
                    size: 20,
                  ),
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: m.text));
                    WBToast.success(context, 'Mantra kopiert');
                  },
                ),
              ],
            ),
            Text(
              m.text,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                height: 1.45,
              ),
            ),
            if (source.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                source.join(', '),
                style: const TextStyle(color: Colors.white60, fontSize: 14),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
