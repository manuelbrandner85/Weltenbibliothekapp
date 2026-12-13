// Title picture of a Wikipedia article with a link to its origin.

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

import 'wb_picture_credit.dart';

class WbWikiPicture extends StatefulWidget {
  const WbWikiPicture({
    super.key,
    required this.article,
    this.picture,
    this.linkText,
    this.height = 260,
  });

  /// Wikipedia article, 'en:' in front for the English one.
  final String article;

  /// Fixed Commons picture instead of the title picture.
  final String? picture;

  /// Text of the link under the picture.
  final String? linkText;
  final double height;

  @override
  State<WbWikiPicture> createState() => _WbWikiPictureState();
}

class _WbWikiPictureState extends State<WbWikiPicture> {
  late final bool _english = widget.article.startsWith('en:');
  late final String _host = '${_english ? 'en' : 'de'}.wikipedia.org';
  late final String _title =
      (_english ? widget.article.substring(3) : widget.article)
          .replaceAll(' ', '_');
  late final Future<String?> _picture = _load();

  Future<String?> _load() async {
    if (widget.picture != null) return widget.picture;
    try {
      final r = await http
          .get(Uri.https(_host, '/api/rest_v1/page/summary/$_title'))
          .timeout(const Duration(seconds: 12));
      if (r.statusCode != 200) return null;
      final data = jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>;
      return (data['thumbnail'] as Map<String, dynamic>?)?['source'] as String?;
    } catch (_) {
      // The page works without the picture.
      return null;
    }
  }

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FutureBuilder<String?>(
            future: _picture,
            builder: (_, s) => s.data == null
                ? const SizedBox.shrink()
                : ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      s.data!,
                      width: double.infinity,
                      height: widget.height,
                      fit: BoxFit.contain,
                      alignment: Alignment.centerLeft,
                      errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                    ),
                  ),
          ),
          if (widget.picture != null)
            WbPictureCredit(widget.picture!)
          else
            TextButton.icon(
              onPressed: () => launchUrl(
                Uri.https(_host, '/wiki/$_title'),
                mode: LaunchMode.externalApplication,
              ),
              icon: const Icon(Icons.open_in_new, size: 18),
              label: Text(
                '${widget.linkText ?? 'Quelle und Bildrechte: Wikipedia'}'
                '${_english ? ' (englisch)' : ''}',
              ),
            ),
        ],
      );
}
