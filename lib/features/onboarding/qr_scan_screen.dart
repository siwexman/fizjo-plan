import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../providers/providers.dart';

class QrScanScreen extends ConsumerStatefulWidget {
  /// When true, a successful scan links the currently logged-in patient to
  /// the scanned physiotherapist instead of starting registration.
  final bool addPhysioMode;

  const QrScanScreen({super.key, this.addPhysioMode = false});

  @override
  ConsumerState<QrScanScreen> createState() => _QrScanScreenState();
}

class _QrScanScreenState extends ConsumerState<QrScanScreen> {
  late MobileScannerController _controller;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _controller = MobileScannerController(
      detectionSpeed: DetectionSpeed.noDuplicates,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    final barcodes = capture.barcodes;
    if (barcodes.isEmpty || _navigated) return;
    final raw = barcodes.first.rawValue;
    if (raw == null || raw.isEmpty) return;

    if (!widget.addPhysioMode) {
      _navigated = true;
      _controller.stop();
      context.replace('/onboarding/register', extra: raw);
      return;
    }

    final added = ref.read(sessionProvider.notifier).addPhysio(raw);
    if (!added) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Nieprawidlowy kod QR lub ten fizjoterapeuta jest juz na Twojej liscie.',
          ),
        ),
      );
      return;
    }
    _navigated = true;
    _controller.stop();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Dodano nowego fizjoterapeute.')),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Skanuj kod QR')),
      body: Stack(
        children: [
          MobileScanner(controller: _controller, onDetect: _onDetect),
          _ScanOverlay(),
          Positioned(
            left: 24,
            right: 24,
            bottom: 32,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                widget.addPhysioMode
                    ? 'Skieruj aparat na kod QR otrzymany od nowego fizjoterapeuty.'
                    : 'Skieruj aparat na kod QR otrzymany od fizjoterapeuty.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScanOverlay extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          final center = Offset(size.width / 2, size.height / 2);
          final side = size.shortestSide * 0.65;
          final rect = Rect.fromCenter(
            center: center,
            width: side,
            height: side,
          );

          return Stack(
            children: [
              // Dark mask with transparent hole
              ColorFiltered(
                colorFilter: ColorFilter.mode(
                  Colors.black.withValues(alpha: 0.5),
                  BlendMode.srcOver,
                ),
                child: CustomPaint(painter: _HolePainter(rect), size: size),
              ),
              // Border around scan area
              Positioned.fromRect(
                rect: rect,
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.white, width: 3),
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _HolePainter extends CustomPainter {
  final Rect hole;
  _HolePainter(this.hole);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.transparent
      ..blendMode = BlendMode.clear;
    canvas.drawRect(hole, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
