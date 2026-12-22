// Scanning the friend code of another person with the camera, right in the
// app. The code holds the invitation link (…/freund/<id>); the scanner gives
// back the person's id, or nothing when the person goes back.
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';

import '../calls/call_sheets.dart' show CallInk;

final _id =
    RegExp(r'[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-'
        r'[0-9a-fA-F]{12}');

/// The person in a friend code: the invitation link (…/freund/<id>), the
/// app link (…?freund=<id>) or the bare id. Null for anything else, so a
/// stranger's QR code (a web shop, a menu) opens nothing.
String? friendIdFromCode(String? raw) {
  final text = raw?.trim() ?? '';
  if (text.isEmpty) return null;
  if (RegExp(r'^[0-9a-fA-F-]{36}$').hasMatch(text) && _id.hasMatch(text)) {
    return text.toLowerCase();
  }
  final uri = Uri.tryParse(text);
  if (uri == null) return null;
  final q = uri.queryParameters['freund'];
  if (q != null && RegExp(r'^[0-9a-fA-F-]{36}$').hasMatch(q)) {
    return _id.hasMatch(q) ? q.toLowerCase() : null;
  }
  final parts = uri.pathSegments;
  final at = parts.indexOf('freund');
  if (at >= 0 && at + 1 < parts.length) {
    final id = parts[at + 1];
    if (RegExp(r'^[0-9a-fA-F-]{36}$').hasMatch(id) && _id.hasMatch(id)) {
      return id.toLowerCase();
    }
  }
  return null;
}

class FreundeScanner extends StatefulWidget {
  const FreundeScanner({super.key});

  @override
  State<FreundeScanner> createState() => _FreundeScannerState();
}

class _FreundeScannerState extends State<FreundeScanner> {
  final _controller = MobileScannerController(
    formats: const [BarcodeFormat.qrCode],
    detectionSpeed: DetectionSpeed.noDuplicates,
  );
  bool _done = false;
  String? _hint;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _found(BarcodeCapture capture) {
    if (_done) return;
    for (final b in capture.barcodes) {
      final id = friendIdFromCode(b.rawValue);
      if (id != null) {
        _done = true;
        Navigator.of(context).pop(id);
        return;
      }
    }
    if (capture.barcodes.isNotEmpty && mounted) {
      setState(() => _hint =
          'Das ist kein Freunde-Code der Weltenbibliothek. Halte die Kamera '
              'auf den Code, den die andere Person unter „Freunde“ zeigt.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        title: const Text('Code scannen'),
        actions: [
          ValueListenableBuilder<MobileScannerState>(
            valueListenable: _controller,
            builder: (context, state, _) {
              if (state.torchState == TorchState.unavailable) {
                return const SizedBox.shrink();
              }
              final on = state.torchState == TorchState.on;
              return IconButton(
                tooltip: on ? 'Licht aus' : 'Licht an',
                onPressed: () => _controller.toggleTorch(),
                icon: Icon(on ? Icons.flash_on : Icons.flash_off),
              );
            },
          ),
        ],
      ),
      body: Stack(fit: StackFit.expand, children: [
        MobileScanner(controller: _controller, onDetect: _found),
        const IgnorePointer(child: ScannerFrame()),
        ValueListenableBuilder<MobileScannerState>(
          valueListenable: _controller,
          builder: (context, state, _) {
            final error = state.error;
            if (error == null) return const SizedBox.shrink();
            return ScannerProblem(
                noPermission:
                    error.errorCode == MobileScannerErrorCode.permissionDenied);
          },
        ),
        Positioned(
          left: 24,
          right: 24,
          bottom: 40,
          child: SafeArea(
            top: false,
            child: ScannerHint(text: _hint),
          ),
        ),
      ]),
    );
  }
}

/// The gold frame in the middle and the dark around it.
class ScannerFrame extends StatelessWidget {
  const ScannerFrame({super.key});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, box) {
          final side = (box.biggest.shortestSide * 0.68).clamp(180.0, 320.0);
          return CustomPaint(
            size: box.biggest,
            painter: _FramePainter(side),
          );
        },
      );
}

class _FramePainter extends CustomPainter {
  _FramePainter(this.side);
  final double side;

  @override
  void paint(Canvas canvas, Size size) {
    final hole = Rect.fromCenter(
        center: size.center(const Offset(0, -30)), width: side, height: side);
    final r = RRect.fromRectAndRadius(hole, const Radius.circular(24));
    canvas.drawPath(
      Path.combine(PathOperation.difference,
          Path()..addRect(Offset.zero & size), Path()..addRRect(r)),
      Paint()..color = const Color(0x99000000),
    );
    final corner = Paint()
      ..color = CallInk.gold
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    const len = 34.0;
    for (final (dx, dy) in [(-1, -1), (1, -1), (-1, 1), (1, 1)]) {
      final cx = dx < 0 ? hole.left : hole.right;
      final cy = dy < 0 ? hole.top : hole.bottom;
      final path = Path()
        ..moveTo(cx, cy - dy * len)
        ..lineTo(cx, cy - dy * 12)
        ..quadraticBezierTo(cx, cy, cx - dx * 12, cy)
        ..lineTo(cx - dx * len, cy);
      canvas.drawPath(path, corner);
    }
  }

  @override
  bool shouldRepaint(_FramePainter old) => old.side != side;
}

class ScannerHint extends StatelessWidget {
  const ScannerHint({super.key, this.text});
  final String? text;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xCC15111D),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: CallInk.line),
        ),
        child: Text(
          text ??
              'Halte die Kamera auf den Freunde-Code der anderen Person. '
                  'Sie findet ihn unter „Freunde“ oben beim QR-Zeichen.',
          textAlign: TextAlign.center,
          style: TextStyle(
              color: text == null ? CallInk.text : CallInk.gold,
              fontSize: 15,
              height: 1.45),
        ),
      );
}

/// No camera: what to do now.
class ScannerProblem extends StatelessWidget {
  const ScannerProblem({super.key, required this.noPermission});
  final bool noPermission;

  @override
  Widget build(BuildContext context) => ColoredBox(
        color: CallInk.page,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.no_photography, color: CallInk.gold, size: 48),
              const SizedBox(height: 16),
              Text(
                noPermission
                    ? 'Die Weltenbibliothek darf die Kamera noch nicht nutzen.'
                    : 'Die Kamera lässt sich gerade nicht öffnen.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: CallInk.text,
                    fontSize: 18,
                    fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 10),
              Text(
                noPermission
                    ? 'Erlaube die Kamera in den Einstellungen deines Handys, '
                        'dann klappt das Scannen.'
                    : 'Schließe andere Apps, die die Kamera nutzen, und '
                        'versuche es noch einmal.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: CallInk.text2, fontSize: 15, height: 1.5),
              ),
              if (noPermission) ...[
                const SizedBox(height: 20),
                FilledButton(
                  style: FilledButton.styleFrom(
                      backgroundColor: CallInk.gold,
                      foregroundColor: CallInk.page,
                      minimumSize: const Size(200, 48)),
                  onPressed: () => openAppSettings(),
                  child: const Text('Einstellungen öffnen'),
                ),
              ],
            ]),
          ),
        ),
      );
}
