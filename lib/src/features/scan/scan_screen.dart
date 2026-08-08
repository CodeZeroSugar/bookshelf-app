import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../core/isbn.dart';
import '../../core/providers.dart';
import '../../data/models.dart';

/// Full-screen barcode scanner. On a successful scan + Open Library lookup it
/// pops with a [ScannedBook]; failures show a message and keep scanning.
class ScanScreen extends ConsumerStatefulWidget {
  const ScanScreen({super.key});

  @override
  ConsumerState<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends ConsumerState<ScanScreen> {
  final _controller = MobileScannerController(
    formats: const [BarcodeFormat.ean13, BarcodeFormat.upcA],
  );
  bool _processing = false;
  String? _failedRaw;
  ScaffoldMessengerState? _messenger;

  @override
  void dispose() {
    _messenger?.hideCurrentSnackBar();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_processing) return;
    final raw = capture.barcodes.isNotEmpty ? capture.barcodes.first.rawValue : null;
    if (raw == null) return;
    if (raw == _failedRaw) return;

    _processing = true;
    final isbn = Isbn.normalize(raw);
    if (isbn == null) {
      _processing = false;
      _failedRaw = raw;
      _showFailure('Unrecognized barcode "$raw" — try another angle or enter it manually');
      return;
    }
    final client = ref.read(openLibraryClientProvider);
    final book = await client.lookup(isbn);
    if (!mounted) return;

    if (book == null) {
      _processing = false;
      _failedRaw = raw;
      _showFailure('Could not look up "$raw" — try another angle or enter it manually');
      return;
    }

    _failedRaw = null;
    await _controller.stop();
    if (!mounted) return;
    Navigator.pop(context, ScannedBook(title: book.title, author: book.author, isbn: isbn));
  }

  void _showFailure(String message) {
    final messenger = ScaffoldMessenger.of(context);
    _messenger = messenger;
    messenger
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          action: SnackBarAction(
            label: 'Dismiss',
            onPressed: () => messenger.hideCurrentSnackBar(),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan a book')),
      body: Stack(
        children: [
          MobileScanner(controller: _controller, onDetect: _onDetect),
          Center(
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white, width: 3),
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
          const Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'Point the camera at the barcode on the back of the book',
                style: TextStyle(color: Colors.white),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
