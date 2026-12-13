// Entry to the Symbol-Lexikon under its old name; other pages open it by this
// class. The lexicon itself lives in symbole/.

import 'package:flutter/widgets.dart';

import 'symbole/symbol_start_screen.dart';

class VorhangSymbolDecoderScreen extends StatelessWidget {
  const VorhangSymbolDecoderScreen({super.key});

  @override
  Widget build(BuildContext context) => const SymbolStartScreen();
}
