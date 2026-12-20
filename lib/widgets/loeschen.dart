import 'package:flutter/material.dart';

import 'wb/wb_box_decoration.dart';

/// Asks before something is deleted for good. True only for "Löschen".
Future<bool> fragLoeschen(BuildContext context,
        {required String titel,
        required String text,
        String ja = 'Löschen'}) async =>
    await showDialog<bool>(
      context: context,
      builder: (ctx) => WBAlertDialog(
        title: Text(titel),
        content: Text(text),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Abbrechen'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style:
                TextButton.styleFrom(foregroundColor: const Color(0xFFE88B7D)),
            child: Text(ja),
          ),
        ],
      ),
    ) ??
    false;

/// Says that something is gone and offers to bring it back.
void zeigeRueckgaengig(
    ScaffoldMessengerState messenger, String text, VoidCallback zurueck) {
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(text),
      duration: const Duration(seconds: 6),
      action: SnackBarAction(label: 'Rückgängig', onPressed: zurueck),
    ));
}
