// A real photo with a short text and its author, for pages that explain
// something which can be seen in a laboratory or museum.

import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../cinematic/wb_remote_asset.dart';

class WBPhotoCard extends StatelessWidget {
  const WBPhotoCard({
    super.key,
    required this.photo,
    required this.aspectRatio,
    required this.label,
    required this.text,
    required this.commonsFile,
    required this.author,
    required this.licence,
  });

  /// File below pages_extra/echt.
  final String photo;
  final double aspectRatio;

  /// What the photo shows, read out by screen readers.
  final String label;
  final String text;

  /// File name on Wikimedia Commons, its page names author and licence.
  final String commonsFile;
  final String author;
  final String licence;

  Uri get _page => Uri.parse('https://commons.wikimedia.org/wiki/'
      '${Uri.encodeComponent('File:${commonsFile.replaceAll(' ', '_')}')}');

  Future<void> _open(BuildContext context) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    var ok = false;
    try {
      ok = await launchUrl(_page, mode: LaunchMode.externalApplication);
    } catch (_) {
      ok = false;
    }
    if (!ok) {
      messenger?.showSnackBar(
        const SnackBar(content: Text('Die Seite ließ sich nicht öffnen.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: AspectRatio(
              aspectRatio: aspectRatio,
              child: Semantics(
                image: true,
                label: label,
                child: CachedNetworkImage(
                  imageUrl: '${WBRemoteAsset.pagesBase}/echt/$photo',
                  fit: BoxFit.cover,
                  placeholder: (_, __) =>
                      const ColoredBox(color: Color(0xFF141414)),
                  errorWidget: (_, __, ___) => const ColoredBox(
                    color: Color(0xFF141414),
                    child: Center(
                      child: Text('Das Foto braucht Internet.',
                          style:
                              TextStyle(color: Colors.white54, fontSize: 14)),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(text,
              style: const TextStyle(
                  color: Colors.white, fontSize: 15, height: 1.45)),
          Semantics(
            link: true,
            child: InkWell(
              onTap: () => unawaited(_open(context)),
              child: Container(
                width: double.infinity,
                constraints: const BoxConstraints(minHeight: 48),
                alignment: Alignment.centerLeft,
                child: Text('Bild: $author · $licence · Wikimedia Commons',
                    style: const TextStyle(
                        color: Colors.white60,
                        fontSize: 14,
                        decoration: TextDecoration.underline)),
              ),
            ),
          ),
        ],
      );
}
