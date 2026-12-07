part of '../new_spirit_tool_screens.dart';

class MoonCalendarScreen extends StatefulWidget {
  const MoonCalendarScreen({super.key});

  @override
  State<MoonCalendarScreen> createState() => _MoonCalendarScreenState();
}

class _MoonCalendarScreenState extends State<MoonCalendarScreen> {
  DateTime _currentMonth = DateTime.now();
  DateTime? _selectedDate;

  @override
  Widget build(BuildContext context) {
    return WBScaffold(
      world: WBWorld.energie,
      backgroundColor: const Color(0xFF0A0A0A),
      appBar: WBGlassAppBar(
        world: WBWorld.energie,
        title: '📅 Mondphasen-Kalender',
      ),
      body: Container(
        decoration: const WBBoxDecoration(
          world: WBWorld.energie,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1A237E), Color(0xFF000000)],
          ),
        ),
        child: Column(
          children: [
            _buildMonthNavigation(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    _buildCalendarGrid(),
                    const SizedBox(height: 24),
                    if (_selectedDate != null) _buildDayDetails(_selectedDate!),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMonthNavigation() {
    final monthName = _getMonthName(_currentMonth.month);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 10,
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            tooltip: 'Zurück',
            icon: const Icon(Icons.chevron_left, color: Colors.white),
            onPressed: () {
              setState(() {
                _currentMonth = DateTime(
                  _currentMonth.year,
                  _currentMonth.month - 1,
                );
              });
            },
          ),
          Text(
            '$monthName ${_currentMonth.year}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          IconButton(
            tooltip: 'Weiter',
            icon: const Icon(Icons.chevron_right, color: Colors.white),
            onPressed: () {
              setState(() {
                _currentMonth = DateTime(
                  _currentMonth.year,
                  _currentMonth.month + 1,
                );
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCalendarGrid() {
    final daysInMonth = DateTime(
      _currentMonth.year,
      _currentMonth.month + 1,
      0,
    ).day;

    final firstDayOfMonth = DateTime(
      _currentMonth.year,
      _currentMonth.month,
      1,
    );

    final weekdayOfFirst = firstDayOfMonth.weekday;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          _buildWeekdayHeader(),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              childAspectRatio: 0.9,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: 42,
            itemBuilder: (context, index) {
              final dayNumber = index - (weekdayOfFirst - 1) + 1;

              if (dayNumber < 1 || dayNumber > daysInMonth) {
                return const SizedBox();
              }

              final date = DateTime(
                _currentMonth.year,
                _currentMonth.month,
                dayNumber,
              );

              return _buildDayCell(date);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildWeekdayHeader() {
    const weekdays = ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So'];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: weekdays.map((day) {
        return SizedBox(
          width: 40,
          child: Text(
            day,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildDayCell(DateTime date) {
    final moonPhase = _getMoonPhaseForDate(date);
    final isToday = _isSameDay(date, DateTime.now());
    final isSelected =
        _selectedDate != null && _isSameDay(date, _selectedDate!);
    final isFullMoon = moonPhase['icon'] == '🌕';
    final isNewMoon = moonPhase['icon'] == '🌑';

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedDate = date;
        });
      },
      child: Container(
        decoration: WBBoxDecoration(
          world: WBWorld.energie,
          gradient: isSelected
              ? const LinearGradient(
                  colors: [Color(0xFF9C27B0), Color(0xFFE91E63)],
                )
              : isToday
                  ? LinearGradient(
                      colors: [
                        Colors.amber.withValues(alpha: 0.3),
                        Colors.orange.withValues(alpha: 0.3),
                      ],
                    )
                  : null,
          color: !isSelected && !isToday
              ? Colors.white.withValues(alpha: 0.05)
              : null,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isFullMoon || isNewMoon
                ? Colors.yellow.withValues(alpha: 0.5)
                : Colors.transparent,
            width: 2,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '${date.day}',
              style: TextStyle(
                color: isSelected || isToday ? Colors.white : Colors.white70,
                fontSize: 14,
                fontWeight:
                    isSelected || isToday ? FontWeight.bold : FontWeight.normal,
              ),
            ),
            const SizedBox(height: 4),
            WBEmojiIcon(moonPhase['icon'] as String, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildDayDetails(DateTime date) {
    final moonPhase = _getMoonPhaseForDate(date);
    final dayName = _getDayName(date.weekday);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: WBBoxDecoration(
        world: WBWorld.energie,
        gradient: const LinearGradient(
          colors: [Color(0xFF283593), Color(0xFF1A237E)],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF283593).withValues(alpha: 0.5),
            blurRadius: 20,
            spreadRadius: 5,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                '${moonPhase['icon']}',
                style: const TextStyle(fontSize: 48),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$dayName, ${date.day}. ${_getMonthName(date.month)} ${date.year}',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      moonPhase['name'] as String,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: WBBoxDecoration(
              world: WBWorld.energie,
              color: Colors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '🌟 ENERGIE',
                  style: TextStyle(
                    color: Colors.amber,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  moonPhase['energy'] as String,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (moonPhase['icon'] == '🌕' || moonPhase['icon'] == '🌑') ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: WBBoxDecoration(
                world: WBWorld.energie,
                color: Colors.amber.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: Colors.amber.withValues(alpha: 0.5),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.auto_awesome, color: Colors.amber, size: 16),
                      SizedBox(width: 8),
                      Text(
                        'RITUAL-EMPFEHLUNG',
                        style: TextStyle(
                          color: Colors.amber,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    moonPhase['icon'] == '🌕'
                        ? 'Vollmond-Ritual: Manifestation & Dankbarkeit. Zeit für Loslassen-Zeremonien und Energiereinigung.'
                        : 'Neumond-Ritual: Neue Absichten setzen. Zeit für Planung und Innenschau.',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  Map<String, dynamic> _getMoonPhaseForDate(DateTime date) {
    const lunarCycle = 29.53;
    final knownNewMoon = DateTime(2024, 1, 11);
    final daysSinceKnown = date.difference(knownNewMoon).inDays;
    final phaseDay = daysSinceKnown % lunarCycle;

    if (phaseDay < 3.7) {
      return {
        'icon': '🌑',
        'name': 'Neumond',
        'energy': 'Neue Anfänge, Innenschau'
      };
    } else if (phaseDay < 7.4) {
      return {
        'icon': '🌒',
        'name': 'Zunehmende Sichel',
        'energy': 'Wachstum beginnen'
      };
    } else if (phaseDay < 11.1) {
      return {
        'icon': '🌓',
        'name': 'Erstes Viertel',
        'energy': 'Aktion & Entscheidung'
      };
    } else if (phaseDay < 14.8) {
      return {
        'icon': '🌔',
        'name': 'Zunehmender Mond',
        'energy': 'Aufbau & Expansion'
      };
    } else if (phaseDay < 18.5) {
      return {
        'icon': '🌕',
        'name': 'Vollmond',
        'energy': 'Höhepunkt & Manifestation'
      };
    } else if (phaseDay < 22.2) {
      return {
        'icon': '🌖',
        'name': 'Abnehmender Mond',
        'energy': 'Dankbarkeit & Reflexion'
      };
    } else if (phaseDay < 25.9) {
      return {
        'icon': '🌗',
        'name': 'Letztes Viertel',
        'energy': 'Loslassen & Reinigung'
      };
    } else {
      return {
        'icon': '🌘',
        'name': 'Abnehmende Sichel',
        'energy': 'Ruhe & Vorbereitung'
      };
    }
  }

  String _getMonthName(int month) {
    const months = [
      'Januar',
      'Februar',
      'März',
      'April',
      'Mai',
      'Juni',
      'Juli',
      'August',
      'September',
      'Oktober',
      'November',
      'Dezember'
    ];
    return months[month - 1];
  }

  String _getDayName(int weekday) {
    const days = [
      'Montag',
      'Dienstag',
      'Mittwoch',
      'Donnerstag',
      'Freitag',
      'Samstag',
      'Sonntag'
    ];
    return days[weekday - 1];
  }
}

// ═══════════════════════════════════════════════════════════════
// ♈ ASTROLOGIE-RECHNER - KOMPLETT-SCREEN
// ═══════════════════════════════════════════════════════════════
