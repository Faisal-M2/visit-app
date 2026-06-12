import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:visit_app/features/tickets/viewmodel/ticket_scanner_viewmodel.dart';

/// Full-screen fallback shown when the scanner camera fails to start
/// (permission denied, unsupported device, or a generic start failure).
class ScannerCameraError extends StatelessWidget {
  const ScannerCameraError({
    super.key,
    required this.error,
    required this.viewModel,
  });

  final MobileScannerException error;
  final TicketScannerViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final message = switch (error.errorCode) {
      MobileScannerErrorCode.permissionDenied => _text(
        'ticket.cameraPermissionDenied',
      ),
      MobileScannerErrorCode.unsupported => _text('ticket.scannerUnsupported'),
      _ => _text('ticket.cameraStartFailed'),
    };

    return ColoredBox(
      color: Colors.black,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white),
          ),
        ),
      ),
    );
  }

  String _text(String key) {
    final value = viewModel.text(key);
    return value.isNotEmpty ? value : key;
  }
}
