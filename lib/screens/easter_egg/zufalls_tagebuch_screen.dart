// "Tagebuch der Zufälle": the meaningful coincidences and the déjà-vus used to
// be two separate cards with almost the same purpose. Now one entry with two
// pages; each page keeps its own entries as before.

import 'package:weltenbibliothek/widgets/wb/wb_material.dart';

import 'glitch_matrix_detektor_screen.dart';
import 'synchronizitaeten_logger_screen.dart';

class ZufallsTagebuchScreen extends StatefulWidget {
  const ZufallsTagebuchScreen({super.key});

  @override
  State<ZufallsTagebuchScreen> createState() => _ZufallsTagebuchScreenState();
}

class _ZufallsTagebuchScreenState extends State<ZufallsTagebuchScreen> {
  int _seite = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: IndexedStack(index: _seite, children: const [
        SynchronizitaetenLoggerScreen(),
        GlitchMatrixDetektorScreen(),
      ]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _seite,
        backgroundColor: const Color(0xFF14110F),
        indicatorColor: const Color(0x55E7C77A),
        onDestinationSelected: (i) => setState(() => _seite = i),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.auto_awesome_rounded), label: 'Zufälle'),
          NavigationDestination(
              icon: Icon(Icons.replay_rounded), label: 'Déjà-vus'),
        ],
      ),
    );
  }
}
