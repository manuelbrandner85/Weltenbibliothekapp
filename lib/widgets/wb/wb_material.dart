// Material, but texts draw symbols the calm way: see wb_text.dart.
// Every screen imports this file instead of package:flutter/material.dart.

export 'package:flutter/material.dart'
    hide
        Icon,
        Text,
        SelectableText,
        CircularProgressIndicator,
        LinearProgressIndicator,
        Switch,
        SwitchListTile;

export 'wb_icon.dart' show Icon, wbIconArt;
export 'wb_progress.dart';
export 'wb_switch.dart';
export 'wb_text.dart';
