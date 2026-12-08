// Material, but texts draw symbols the calm way: see wb_text.dart.
// Every screen imports this file instead of package:flutter/material.dart.

export 'package:flutter/material.dart' 
    hide
        Text,
        SelectableText,
        CircularProgressIndicator,
        LinearProgressIndicator;

export 'wb_progress.dart';
export 'wb_text.dart';
