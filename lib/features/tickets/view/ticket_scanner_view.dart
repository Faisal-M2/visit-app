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
  MobileScannerController? _cameraController;
  bool _isCameraActive = false;
  bool _hasCameraError = false;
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
    _cameraController?.dispose();
    super.dispose();
  }

  void _startScanning() {
    final oldController = _cameraController;
    _cameraController = null;
    _hasCameraError = false;
    oldController?.dispose();

    setState(() {
      _cameraController = MobileScannerController(
        // Process every frame (no 250ms throttle) so a QR locks instantly.
        detectionSpeed: DetectionSpeed.noDuplicates,
        facing: CameraFacing.back,
        torchEnabled: false,
        // Only look for QR codes — much faster and more reliable than scanning
        // for every barcode symbology.
        formats: const [BarcodeFormat.qrCode],
        // A high-resolution preview gives the autofocus a sharp image to lock
        // onto, so codes read from further away without precise framing.
        cameraResolution: const Size(1920, 1080),
      );
      _isCameraActive = true;
    });
  }

  void _stopScanning() {
    _cameraController?.stop();
    if (mounted) {
      setState(() => _isCameraActive = false);
    }
  }

  Future<void> _onDetect(
    BarcodeCapture capture,
    TicketScannerViewModel viewModel,
  ) async {
    final barcode = capture.barcodes.firstOrNull;
    final token = barcode?.rawValue;
    if (token == null || token.isEmpty) return;

    _stopScanning();
    final result = await viewModel.scanToken(token);
    if (result != null && mounted) {
      _showResultDialog(viewModel, result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<TicketScannerViewModel>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primaryText),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          viewModel.text('ticket.scanTitle').isNotEmpty
              ? viewModel.text('ticket.scanTitle')
              : context.t('ticket.scanTitle'),
          style: const TextStyle(
            color: AppColors.primaryText,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: viewModel.isLoading
          ? _ProcessingState(viewModel: viewModel)
          : _isCameraActive && _cameraController != null
          ? _CameraPreview(
              controller: _cameraController!,
              hasCameraError: _hasCameraError,
              onCancel: _stopScanning,
              onDetect: (capture) => _onDetect(capture, viewModel),
              viewModel: viewModel,
              onError: (error) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted && !_hasCameraError) {
                    setState(() => _hasCameraError = true);
                  }
                });
              },
            )
          : _IdleState(
              viewModel: viewModel,
              errorMessage: viewModel.errorMessage,
              onStart: _startScanning,
            ),
    );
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
                _startScanning();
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
    return value.isNotEmpty ? value : key;
  }
}

class _CameraPreview extends StatelessWidget {
  const _CameraPreview({
    required this.controller,
    required this.hasCameraError,
    required this.onCancel,
    required this.onDetect,
    required this.viewModel,
    required this.onError,
  });

  final MobileScannerController controller;
  final bool hasCameraError;
  final VoidCallback onCancel;
  final ValueChanged<BarcodeCapture> onDetect;
  final TicketScannerViewModel viewModel;
  final ValueChanged<MobileScannerException> onError;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        MobileScanner(
          controller: controller,
          onDetect: onDetect,
          errorBuilder: (context, error, child) {
            onError(error);
            return _CameraError(error: error, viewModel: viewModel);
          },
        ),
        if (!hasCameraError)
          CustomPaint(
            painter: _ScanOverlayPainter(),
            child: const SizedBox.expand(),
          ),
        Positioned(
          bottom: 48,
          left: 20,
          right: 20,
          child: OutlinedButton.icon(
            onPressed: onCancel,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primaryText,
              side: const BorderSide(color: AppColors.border),
              backgroundColor: Colors.black54,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            icon: const Icon(Icons.close_rounded),
            label: Text(
              viewModel.text('ticket.cancel').isNotEmpty
                  ? viewModel.text('ticket.cancel')
                  : context.t('ticket.cancel'),
            ),
          ),
        ),
      ],
    );
  }
}

class _IdleState extends StatelessWidget {
  const _IdleState({
    required this.viewModel,
    required this.errorMessage,
    required this.onStart,
  });

  final TicketScannerViewModel viewModel;
  final String? errorMessage;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 112,
              height: 112,
              decoration: BoxDecoration(
                color: AppColors.blue.withValues(alpha: 0.12),
                border: Border.all(
                  color: AppColors.blue.withValues(alpha: 0.35),
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.qr_code_scanner_rounded,
                size: 54,
                color: AppColors.blue,
              ),
            ),
            const SizedBox(height: 28),
            Text(
              viewModel.text('ticket.scanTitle').isNotEmpty
                  ? viewModel.text('ticket.scanTitle')
                  : context.t('ticket.scanTitle'),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: AppColors.primaryText,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              viewModel.text('ticket.scanSummary').isNotEmpty
                  ? viewModel.text('ticket.scanSummary')
                  : context.t('ticket.scanSummary'),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.secondaryText,
                height: 1.45,
              ),
            ),
            if (errorMessage != null) ...[
              const SizedBox(height: 18),
              Text(
                errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.fuchsia),
              ),
            ],
            const SizedBox(height: 28),
            FilledButton.icon(
              onPressed: onStart,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.blue,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(52),
              ),
              icon: const Icon(Icons.camera_alt_outlined),
              label: Text(
                viewModel.text('ticket.startScanning').isNotEmpty
                    ? viewModel.text('ticket.startScanning')
                    : context.t('ticket.startScanning'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProcessingState extends StatelessWidget {
  const _ProcessingState({required this.viewModel});

  final TicketScannerViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(color: AppColors.blue),
          const SizedBox(height: 18),
          Text(
            viewModel.text('ticket.verifying').isNotEmpty
                ? viewModel.text('ticket.verifying')
                : context.t('ticket.verifying'),
            style: const TextStyle(
              color: AppColors.primaryText,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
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

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.secondaryText),
        ),
      ),
    );
  }

  String _text(String key) {
    final value = viewModel.text(key);
    return value.isNotEmpty ? value : key;
  }
}

class _ScanOverlayPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final overlayPaint = Paint()..color = Colors.black.withValues(alpha: 0.55);
    final scanSize = size.width * 0.72;
    final left = (size.width - scanSize) / 2;
    final top = (size.height - scanSize) / 2;
    final scanRect = Rect.fromLTWH(left, top, scanSize, scanSize);

    canvas.drawPath(
      Path.combine(
        PathOperation.difference,
        Path()..addRect(Rect.fromLTWH(0, 0, size.width, size.height)),
        Path()..addRRect(
          RRect.fromRectAndRadius(scanRect, const Radius.circular(8)),
        ),
      ),
      overlayPaint,
    );

    final cornerPaint = Paint()
      ..color = AppColors.blue
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    const cornerLength = 28.0;
    canvas.drawLine(
      Offset(left, top + cornerLength),
      Offset(left, top),
      cornerPaint,
    );
    canvas.drawLine(
      Offset(left, top),
      Offset(left + cornerLength, top),
      cornerPaint,
    );
    canvas.drawLine(
      Offset(left + scanSize, top + cornerLength),
      Offset(left + scanSize, top),
      cornerPaint,
    );
    canvas.drawLine(
      Offset(left + scanSize, top),
      Offset(left + scanSize - cornerLength, top),
      cornerPaint,
    );
    canvas.drawLine(
      Offset(left, top + scanSize - cornerLength),
      Offset(left, top + scanSize),
      cornerPaint,
    );
    canvas.drawLine(
      Offset(left, top + scanSize),
      Offset(left + cornerLength, top + scanSize),
      cornerPaint,
    );
    canvas.drawLine(
      Offset(left + scanSize, top + scanSize - cornerLength),
      Offset(left + scanSize, top + scanSize),
      cornerPaint,
    );
    canvas.drawLine(
      Offset(left + scanSize, top + scanSize),
      Offset(left + scanSize - cornerLength, top + scanSize),
      cornerPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
