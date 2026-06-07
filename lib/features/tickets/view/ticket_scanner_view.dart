import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/data/models/ticket_scan_result.dart';
import 'package:visit_app/features/tickets/viewmodel/ticket_scanner_viewmodel.dart';

class TicketScannerView extends StatefulWidget {
  const TicketScannerView({super.key});

  @override
  State<TicketScannerView> createState() => _TicketScannerViewState();
}

class _TicketScannerViewState extends State<TicketScannerView> {
  final MobileScannerController _controller = MobileScannerController(
    // Process every frame (no throttle) so a code locks the instant it's sharp.
    detectionSpeed: DetectionSpeed.noDuplicates,
    formats: const [BarcodeFormat.qrCode],
    // Auto-zoom pulls the QR in when it's small/far — big reliability win.
    autoZoom: true,
  );
  bool _handling = false;
  bool _isDialogOpen = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<TicketScannerViewModel>().loadCopy(
        locale: context.localeCode,
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _onDetect(
    BarcodeCapture capture,
    TicketScannerViewModel viewModel,
  ) async {
    if (_handling) return;
    final token = capture.barcodes.firstOrNull?.rawValue;
    if (token == null || token.isEmpty) return;

    _handling = true;
    await _controller.stop();
    await _verify(token, viewModel);
  }

  Future<void> _verify(String token, TicketScannerViewModel viewModel) async {
    final result = await viewModel.scanToken(token.trim());
    if (result != null && mounted) {
      _showResultDialog(viewModel, result);
    } else {
      // No result (network/parse issue) — let them try again.
      _handling = false;
      _controller.start();
    }
  }

  Future<void> _resumeScanning() async {
    _handling = false;
    try {
      await _controller.start();
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<TicketScannerViewModel>();

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _text(viewModel, 'ticket.scanTitle'),
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      extendBodyBehindAppBar: true,
      body: Stack(
        fit: StackFit.expand,
        children: [
          MobileScanner(
            controller: _controller,
            fit: BoxFit.cover,
            tapToFocus: true,
            onDetect: (capture) => _onDetect(capture, viewModel),
            errorBuilder: (context, error) =>
                _CameraError(error: error, viewModel: viewModel),
          ),
          // Guide frame — the whole frame is scanned, so framing is forgiving.
          IgnorePointer(
            child: Center(
              child: Container(
                width: 250,
                height: 250,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.white, width: 3),
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
            ),
          ),
          Positioned(
            left: 24,
            right: 24,
            bottom: 150,
            child: IgnorePointer(
              child: Text(
                _text(viewModel, 'ticket.scanHint'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  shadows: [Shadow(color: Colors.black, blurRadius: 6)],
                ),
              ),
            ),
          ),
          // Torch toggle (top-right).
          Positioned(
            top: MediaQuery.of(context).padding.top + 8,
            right: 12,
            child: ValueListenableBuilder<MobileScannerState>(
              valueListenable: _controller,
              builder: (context, state, _) {
                final on = state.torchState == TorchState.on;
                return IconButton.filled(
                  onPressed: () => _controller.toggleTorch(),
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.black54,
                    foregroundColor: on ? AppColors.gold : Colors.white,
                  ),
                  icon: Icon(
                    on ? Icons.flash_on_rounded : Icons.flash_off_rounded,
                  ),
                );
              },
            ),
          ),
          // Manual entry fallback.
          Positioned(
            left: 20,
            right: 20,
            bottom: 40,
            child: OutlinedButton.icon(
              onPressed: () => _showManualEntry(viewModel),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: Colors.white54),
                backgroundColor: Colors.black54,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              icon: const Icon(Icons.keyboard_rounded),
              label: Text(_text(viewModel, 'ticket.enterCode')),
            ),
          ),
          // Verifying overlay.
          if (viewModel.isLoading)
            Container(
              color: Colors.black.withValues(alpha: 0.72),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(color: Colors.white),
                    const SizedBox(height: 18),
                    Text(
                      _text(viewModel, 'ticket.verifying'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _showManualEntry(TicketScannerViewModel viewModel) {
    final controller = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          title: Text(
            _text(viewModel, 'ticket.manualLabel'),
            style: const TextStyle(
              color: AppColors.primaryText,
              fontWeight: FontWeight.w800,
              fontSize: 16,
            ),
          ),
          content: TextField(
            controller: controller,
            autofocus: true,
            textInputAction: TextInputAction.done,
            style: const TextStyle(color: AppColors.primaryText),
            decoration: InputDecoration(
              hintText: _text(viewModel, 'ticket.manualPlaceholder'),
              hintStyle: const TextStyle(color: AppColors.mutedText),
              enabledBorder: const OutlineInputBorder(
                borderSide: BorderSide(color: AppColors.border),
              ),
              focusedBorder: const OutlineInputBorder(
                borderSide: BorderSide(color: AppColors.blue),
              ),
            ),
            onSubmitted: (_) {
              Navigator.of(dialogContext).pop();
              _verifyManual(controller.text, viewModel);
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(_text(viewModel, 'ticket.cancel')),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                _verifyManual(controller.text, viewModel);
              },
              style: FilledButton.styleFrom(backgroundColor: AppColors.blue),
              child: Text(_text(viewModel, 'ticket.verify')),
            ),
          ],
        );
      },
    );
  }

  Future<void> _verifyManual(
    String token,
    TicketScannerViewModel viewModel,
  ) async {
    final trimmed = token.trim();
    if (trimmed.isEmpty) return;
    _handling = true;
    await _controller.stop();
    await _verify(trimmed, viewModel);
  }

  void _showResultDialog(
    TicketScannerViewModel viewModel,
    TicketScanResult result,
  ) {
    if (_isDialogOpen) return;
    _isDialogOpen = true;

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          title: Text(
            result.isRedeemed
                ? _text(viewModel, 'ticket.accepted')
                : _text(viewModel, 'ticket.notAccepted'),
            style: const TextStyle(
              color: AppColors.primaryText,
              fontWeight: FontWeight.w800,
            ),
          ),
          content: Text(
            viewModel.messageFor(result),
            style: const TextStyle(color: AppColors.secondaryText),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                _resumeScanning();
              },
              child: Text(_text(viewModel, 'ticket.scanAgain')),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                Navigator.pop(context);
              },
              style: FilledButton.styleFrom(backgroundColor: AppColors.blue),
              child: Text(_text(viewModel, 'ticket.done')),
            ),
          ],
        );
      },
    ).then((_) => _isDialogOpen = false);
  }

  String _text(TicketScannerViewModel viewModel, String key) {
    final value = viewModel.text(key);
    return value.isNotEmpty ? value : context.t(key);
  }
}

class _CameraError extends StatelessWidget {
  const _CameraError({required this.error, required this.viewModel});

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
