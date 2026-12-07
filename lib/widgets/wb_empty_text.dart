import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import '../services/server_status.dart';
import 'wb_offline_banner.dart';

/// Text for an empty list whose entries come from the internet. Without a
/// network "nothing here yet" would be wrong, so it says that instead. After
/// a reconnect it asks for a reload until the list has been loaded again. The
/// same goes for an outage of our servers.
class WBEmptyText extends StatefulWidget {
  const WBEmptyText(this.text, {super.key, this.style, this.textAlign})
      : _hint = false;

  /// Second line below a [WBEmptyText].
  const WBEmptyText.hint(this.text, {super.key, this.style, this.textAlign})
      : _hint = true;

  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;
  final bool _hint;

  @override
  State<WBEmptyText> createState() => _WBEmptyTextState();
}

class _WBEmptyTextState extends State<WBEmptyText> {
  bool _wasOffline = false;
  final bool _serverFailed = ServerStatus.failing;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
        valueListenable: WBOfflineBanner.offline,
        builder: (_, offline, __) {
          _wasOffline |= offline;
          return Text(
            _label(offline),
            style: widget.style,
            textAlign:
                widget.textAlign ?? (widget._hint ? TextAlign.center : null),
          );
        },
      );

  String _label(bool offline) {
    if (!_wasOffline) {
      if (!_serverFailed) return widget.text;
      return widget._hint
          ? 'Bitte lade die Seite in ein paar Minuten neu.'
          : 'Gerade nicht erreichbar';
    }
    if (offline) {
      return widget._hint
          ? 'Verbinde dich mit dem Internet und lade die Seite neu.'
          : 'Ohne Internet nicht verfügbar';
    }
    return widget._hint
        ? 'Danach erscheinen hier die Einträge.'
        : 'Wieder online. Bitte neu laden.';
  }
}
