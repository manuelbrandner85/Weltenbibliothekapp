// Preview of the Telegram channel banner and list on the start screen.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weltenbibliothek/widgets/telegram/wb_telegram_channels.dart';

import 'werkstatt/shot.dart';

void main() {
  setUpAll(werkstattSetUp);

  testWidgets('telegram channels', (tester) async {
    await werkstattShot(
        tester,
        'telegram_kanaele',
        const Scaffold(
            backgroundColor: Color(0xFF0D0B0A),
            body: SafeArea(
                child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Column(children: [
                WbTelegramBanner(),
                SizedBox(height: 16),
                Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: WbTelegramChannelsCard()),
              ]),
            ))),
        folder: 'telegram');
  });
}
