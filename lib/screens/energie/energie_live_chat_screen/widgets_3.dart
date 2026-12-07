// setState is called from an extension of the same State class.
// ignore_for_file: invalid_use_of_protected_member
part of '../energie_live_chat_screen.dart';

extension _Widgets3 on _EnergieLiveChatScreenState {
  // ✨ MOOD PICKER ROW — erscheint über dem Input-Feld
  Widget _buildMoodPickerRow() {
    const moods = [
      '🧘',
      '💫',
      '🔮',
      '✨',
      '🌙',
      '💜',
      '🌟',
      '🕊️',
      '🌺',
      '⚡',
      '🔥',
      '💎'
    ];
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          GestureDetector(
            onTap: () => setState(() {
              _myMood = '';
              _showMoodPicker = false;
            }),
            child: Container(
              width: 32,
              height: 32,
              margin: const EdgeInsets.only(right: 6),
              decoration: WBBoxDecoration(
                world: WBWorld.energie,
                color: const Color(0xFF1A0A2E),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.withValues(alpha: 0.3)),
              ),
              child: const Icon(Icons.close, size: 14, color: Colors.grey),
            ),
          ),
          ...moods.map((e) => GestureDetector(
                onTap: () => setState(() {
                  _myMood = e;
                  _showMoodPicker = false;
                }),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: 32,
                  height: 32,
                  margin: const EdgeInsets.only(right: 6),
                  decoration: WBBoxDecoration(
                    world: WBWorld.energie,
                    color: _myMood == e
                        ? const Color(0xFF4A148C)
                        : const Color(0xFF1A0A2E),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: _myMood == e
                          ? const Color(0xFF9B51E0)
                          : Colors.grey.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Center(
                      child: Text(e, style: const TextStyle(fontSize: 16))),
                ),
              )),
        ],
      ),
    );
  }

  // ✨ MEDITATION SYNC — Gemeinsamer Timer für den Meditation-Raum
  void _toggleMeditationSync() {
    if (_meditationSyncActive) {
      _meditationSyncTimer?.cancel();
      setState(() {
        _meditationSyncActive = false;
        _meditationSyncSeconds = 0;
      });
    } else {
      setState(() {
        _meditationSyncActive = true;
        _meditationSyncSeconds = 0;
      });
      _meditationSyncTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() => _meditationSyncSeconds++);
      });
    }
  }
}
