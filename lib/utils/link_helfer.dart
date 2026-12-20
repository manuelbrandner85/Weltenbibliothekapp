import 'package:url_launcher/url_launcher.dart';

/// Whether [uri] can be opened. Newer Android versions answer "no" for web
/// pages although a browser is there, so those are simply tried.
Future<bool> kannOeffnen(Uri uri) async =>
    uri.isScheme('https') || uri.isScheme('http') || await canLaunchUrl(uri);
