/// 👤 SCHLÜSSELPERSONEN — wer steht hinter dieser Org/Bewegung?
///
/// Quelle: Wikidata SPARQL via Worker (`/api/kaninchenbau/keypersons`)
/// Properties: P488 chair · P169 CEO · P112 founder · P3320 board ·
///             P39 position · P35 head of state · P6 head of gov
library;

import 'package:weltenbibliothek/widgets/wb/wb_box_decoration.dart';
import 'package:weltenbibliothek/widgets/wb/wb_material.dart';
import 'package:flutter/services.dart';
import '../models/thread.dart';
import '../services/kb_result.dart';
import '../widgets/kb_design.dart';
import '../widgets/kb_result_list.dart';
import '../../../../widgets/wb_cached_image.dart';
import '../../../../widgets/wb_empty_text.dart';

class KeyPersonsCard extends StatelessWidget {
  final List<KeyPerson> persons;
  final bool loading;
  final void Function(String name) onTapPerson;

  const KeyPersonsCard({
    super.key,
    required this.persons,
    required this.loading,
    required this.onTapPerson,
  });

  static const _accent = Color(0xFF3B82F6);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: KbDesign.glassBox(tint: _accent),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.diversity_3, color: _accent, size: 18),
              const SizedBox(width: 8),
              const Text(
                'Schlüsselpersonen',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                  letterSpacing: 0,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              if (persons.isNotEmpty)
                Text(
                  kbCount(persons),
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.5), fontSize: 14),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Wer steht hinter dieser Organisation?',
            style: TextStyle(
                color: Colors.white.withValues(alpha: 0.45), fontSize: 14),
          ),
          const SizedBox(height: 14),
          if (loading)
            _buildLoading()
          else if (persons.isNotEmpty)
            SizedBox(
              height: 200,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: persons.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (_, i) => _PersonTile(
                  person: persons[i],
                  onTap: () {
                    HapticFeedback.lightImpact();
                    onTapPerson(persons[i].name);
                  },
                ),
              ),
            ),
          // Aufgeklappt stehen alle Namen mit ganzer Beschreibung da.
          if (!loading)
            KbResultList(
              items: persons,
              first: 0,
              builder: _buildRow,
              empty: _buildEmpty(),
            ),
        ],
      ),
    );
  }

  Widget _buildRow(KeyPerson p) => ListTile(
        dense: true,
        contentPadding: EdgeInsets.zero,
        onTap: () {
          HapticFeedback.lightImpact();
          onTapPerson(p.name);
        },
        title: Text('${p.name} · ${p.role}',
            style: const TextStyle(color: Colors.white, fontSize: 14)),
        subtitle: p.description.isEmpty
            ? null
            : Text(p.description,
                style: const TextStyle(color: Colors.white70, fontSize: 14)),
      );

  Widget _buildLoading() => const Center(
        child: Padding(
          padding: EdgeInsets.all(28),
          child: SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(color: _accent, strokeWidth: 2),
          ),
        ),
      );

  Widget _buildEmpty() => Padding(
        padding: const EdgeInsets.all(20),
        child: WBEmptyText(
          'Keine Schlüsselpersonen in Wikidata erfasst.',
          style: TextStyle(color: Colors.white.withValues(alpha: 0.4)),
        ),
      );
}

class _PersonTile extends StatelessWidget {
  final KeyPerson person;
  final VoidCallback onTap;

  const _PersonTile({required this.person, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 140,
        decoration: WBBoxDecoration(
          world: WBWorld.materie,
          borderRadius: BorderRadius.circular(KbDesign.radiusSm),
          color: Colors.white.withValues(alpha: 0.04),
          border:
              Border.all(color: KeyPersonsCard._accent.withValues(alpha: 0.25)),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Bild (oder Initial)
            SizedBox(
              height: 100,
              width: double.infinity,
              child: person.imageUrl != null
                  // PERF (P11): Personen-Portraits cachen.
                  ? WbCachedImage(
                      person.imageUrl!,
                      fit: BoxFit.cover,
                      errorWidget: _initialAvatar(),
                    )
                  : _initialAvatar(),
            ),
            // Name + Rolle
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    person.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: WBBoxDecoration(
                      world: WBWorld.materie,
                      color: KeyPersonsCard._accent.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      person.role,
                      style: const TextStyle(
                        color: KeyPersonsCard._accent,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (person.description.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      person.description,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.55),
                        fontSize: 12,
                        height: 1.3,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _initialAvatar() => Container(
        color: KeyPersonsCard._accent.withValues(alpha: 0.18),
        alignment: Alignment.center,
        child: Text(
          person.name.isNotEmpty ? person.name[0].toUpperCase() : '?',
          style: TextStyle(
            color: KeyPersonsCard._accent,
            fontSize: 32,
            fontWeight: FontWeight.w900,
          ),
        ),
      );
}
