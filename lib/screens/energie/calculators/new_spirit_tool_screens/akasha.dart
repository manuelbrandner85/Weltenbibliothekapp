part of '../new_spirit_tool_screens.dart';

class AkashaChronicleJournalScreen extends StatefulWidget {
  const AkashaChronicleJournalScreen({super.key});

  @override
  State<AkashaChronicleJournalScreen> createState() =>
      _AkashaChronicleJournalScreenState();
}

class _AkashaChronicleJournalScreenState
    extends State<AkashaChronicleJournalScreen> {
  final List<Map<String, String>> _entries = [];

  @override
  Widget build(BuildContext context) {
    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: Color(0xFF0A0A0A),
      appBar: WBGlassAppBar(
        world: WBWorld.energie,
        title: 'Akasha-Chronik Journal',
      ),
      body: Container(
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF311B92), Color(0xFF000000)],
          ),
        ),
        child: _entries.isEmpty
            ? _buildEmptyState()
            : ListView.builder(
                padding: EdgeInsets.all(20),
                itemCount: _entries.length + 1,
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return Padding(
                      padding: EdgeInsets.only(bottom: 20),
                      child: _buildInfoCard(),
                    );
                  }
                  return _buildJournalEntry(_entries[index - 1]);
                },
              ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addNewEntry,
        backgroundColor: Color(0xFF311B92),
        icon: Icon(Icons.add),
        label: Text('Neuer Eintrag'),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.menu_book, size: 80, color: Colors.white24),
          SizedBox(height: 20),
          Text(
            'Dein Seelen-Journal',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 12),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              'Dokumentiere deine spirituellen Erkenntnisse,\nTräume und Seelenerinnerungen',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white70),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        gradient: LinearGradient(
          colors: [Color(0xFF4527A0), Color(0xFF311B92)],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Color(0xFF4527A0).withValues(alpha: 0.5),
            blurRadius: 20,
            spreadRadius: 5,
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(Icons.auto_awesome, size: 40, color: Colors.white),
          SizedBox(height: 12),
          Text(
            'Die Akasha-Chronik',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Das universelle Gedächtnis aller Seelen, Gedanken und Ereignisse',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }

  Widget _buildJournalEntry(Map<String, String> entry) {
    return Container(
      margin: EdgeInsets.only(bottom: 16),
      padding: EdgeInsets.all(16),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            entry['date']!,
            style: TextStyle(
              fontSize: 14,
              color: Colors.white54,
            ),
          ),
          SizedBox(height: 8),
          PlainText(
            entry['title']!,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 8),
          PlainText(
            entry['content']!,
            style: TextStyle(
              fontSize: 14,
              color: Colors.white70,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  void _addNewEntry() {
    showDialog(
      context: context,
      builder: (context) {
        return _AkashaEntryDialog(
          onSave: (title, content) {
            setState(() {
              _entries.insert(0, {
                'date': DateTime.now().toString().split(' ')[0],
                'title': title,
                'content': content,
              });
            });
          },
        );
      },
    );
  }
}

// Dialog mit Speech-to-Text-Diktat im Content-Feld
class _AkashaEntryDialog extends StatefulWidget {
  final void Function(String title, String content) onSave;
  const _AkashaEntryDialog({required this.onSave});

  @override
  State<_AkashaEntryDialog> createState() => _AkashaEntryDialogState();
}

class _AkashaEntryDialogState extends State<_AkashaEntryDialog> {
  final _title = TextEditingController();
  final _content = TextEditingController();
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _listening = false;
  bool _ready = false;

  @override
  void dispose() {
    _title.dispose();
    _content.dispose();
    _speech.stop();
    super.dispose();
  }

  Future<void> _toggleMic() async {
    if (_listening) {
      await _speech.stop();
      if (mounted) setState(() => _listening = false);
      return;
    }
    if (!_ready) {
      _ready = await _speech.initialize(
        onStatus: (s) {
          if (s == 'done' || s == 'notListening') {
            if (mounted) setState(() => _listening = false);
          }
        },
        onError: (_) {
          if (mounted) setState(() => _listening = false);
        },
      );
      if (!_ready) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Mikrofon nicht verfügbar oder Berechtigung fehlt.'),
            backgroundColor: Colors.redAccent,
          ));
        }
        return;
      }
    }
    setState(() => _listening = true);
    await _speech.listen(
      localeId: 'de_DE',
      onResult: (result) {
        if (!mounted) return;
        final base = _content.text;
        final transcription = result.recognizedWords;
        _content.text =
            base.isEmpty ? transcription : '$base $transcription'.trim();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return WBAlertDialog(
      backgroundColor: const Color(0xFF1A1A1A),
      title: const Text('Neuer Eintrag', style: TextStyle(color: Colors.white)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _title,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'Titel',
                labelStyle: TextStyle(color: Colors.white70),
                enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.white24),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _content,
              style: const TextStyle(color: Colors.white),
              maxLines: 4,
              decoration: InputDecoration(
                labelText: 'Inhalt',
                labelStyle: const TextStyle(color: Colors.white70),
                enabledBorder: const WBInsetBorder(
                  borderSide: BorderSide(color: Colors.white24),
                ),
                suffixIcon: IconButton(
                  icon: Icon(
                    _listening ? Icons.mic : Icons.mic_none,
                    color: _listening ? Colors.redAccent : Colors.white60,
                  ),
                  tooltip: _listening ? 'Stop' : 'Diktat starten',
                  onPressed: _toggleMic,
                ),
              ),
            ),
            if (_listening)
              const Padding(
                padding: EdgeInsets.only(top: 6),
                child: Text('Höre zu… (Deutsch)',
                    style: TextStyle(color: Colors.redAccent, fontSize: 14)),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Abbrechen'),
        ),
        ElevatedButton(
          onPressed: () {
            widget.onSave(_title.text, _content.text);
            Navigator.pop(context);
          },
          child: const Text('Speichern'),
        ),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════
// 9. 🕉️ MANTRA-BIBLIOTHEK SCREEN
// ═══════════════════════════════════════════════════════════
