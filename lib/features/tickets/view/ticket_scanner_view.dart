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
        // for every barcode symbology. Resolution is left to the plugin so the
        // device picks a mode its autofocus handles well.
        formats: const [BarcodeFormat.qrCode],
      );
      _isCameraActive = true;
    });
  }

  /// Verifies a code typed in manually — the reliable fallback when the camera
  /// can't lock onto the QR.
  Future<void> _submitManualToken(
    String token,
    TicketScannerViewModel viewModel,
  ) async {
    final trimmed = token.trim();
    if (trimmed.isEmpty) return;
    FocusScope.of(context).unfocus();
    final result = await viewModel.scanToken(trimmed);
    if (result != null && mounted) {
      _showResultDialog(viewModel, result);
    }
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
              onManualSubmit: (token) => _submitManualToken(token, viewModel),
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
      fit: StackFit.expand,
      children: [
        MobileScanner(
          controller: controller,
          onDetect: onDetect,
          fit: BoxFit.cover,
          errorBuilder: (context, error, child) {
            onError(error);
            return _CameraError(error: error, viewModel: viewModel);
          },
        ),
        if (!hasCameraError) ...[
          // A clean guide frame (no heavy dark mask) — the whole frame is still
          // scanned, so the QR just needs to be roughly inside the box.
          Center(
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white, width: 3),
                borderRadius: BorderRadius.circular(18),
              ),
            ),
          ),
          Positioned(
            left: 24,
            right: 24,
            bottom: 120,
            child: Text(
              viewModel.text('ticket.scanHint').isNotEmpty
                  ? viewModel.text('ticket.scanHint')
                  : context.t('ticket.scanHint'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
                shadows: [Shadow(color: Colors.black, blurRadius: 6)],
              ),
            ),
          ),
          // Torch toggle (top-right) — helps when scanning glossy screens.
          Positioned(
            top: 12,
            right: 12,
            child: ValueListenableBuilder<MobileScannerState>(
              valueListenable: controller,
              builder: (context, state, _) {
                final on = state.torchState == TorchState.on;
                return IconButton.filled(
                  onPressed: () => controller.toggleTorch(),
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
        ],
        Positioned(
          bottom: 48,
          left: 20,
          right: 20,
          child: OutlinedButton.icon(
            onPressed: onCancel,
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: const BorderSide(color: Colors.white54),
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

class _IdleState extends StatefulWidget {
  const _IdleState({
    required this.viewModel,
    required this.errorMessage,
    required this.onStart,
    required this.onManualSubmit,
  });

  final TicketScannerViewModel viewModel;
  final String? errorMessage;
  final VoidCallback onStart;
  final ValueChanged<String> onManualSubmit;

  @override
  State<_IdleState> createState() => _IdleStateState();
}

class _IdleStateState extends State<_IdleState> {
  final TextEditingController _manualController = TextEditingController();

  @override
  void dispose() {
    _manualController.dispose();
    super.dispose();
  }

  String _t(String key) {
    final value = widget.viewModel.text(key);
    return value.isNotEmpty ? value : context.t(key);
  }

  void _submitManual() {
    widget.onManualSubmit(_manualController.text);
    _manualController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(30, 24, 30, 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 112,
            height: 112,
            decoration: BoxDecoration(
              color: AppColors.blue.withValues(alpha: 0.12),
              border: Border.all(color: AppColors.blue.withValues(alpha: 0.35)),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.qr_code_scanner_rounded,
              size: 54,
              color: AppColors.blue,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            _t('ticket.scanTitle'),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: AppColors.primaryText,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            _t('ticket.scanSummary'),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.secondaryText,
              height: 1.45,
            ),
          ),
          if (widget.errorMessage != null) ...[
            const SizedBox(height: 18),
            Text(
              widget.errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.fuchsia),
            ),
          ],
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: widget.onStart,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.blue,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(52),
            ),
            icon: const Icon(Icons.camera_alt_outlined),
            label: Text(_t('ticket.startScanning')),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              const Expanded(child: Divider(color: AppColors.border)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  _t('ticket.or'),
                  style: const TextStyle(color: AppColors.mutedText),
                ),
              ),
              const Expanded(child: Divider(color: AppColors.border)),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            _t('ticket.manualLabel'),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.secondaryText,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _manualController,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submitManual(),
            style: const TextStyle(color: AppColors.primaryText),
            decoration: InputDecoration(
              hintText: _t('ticket.manualPlaceholder'),
              hintStyle: const TextStyle(color: AppColors.mutedText),
              filled: true,
              fillColor: AppColors.surface,
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.blue),
              ),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _submitManual,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.blue,
              side: const BorderSide(color: AppColors.blue),
              minimumSize: const Size.fromHeight(48),
            ),
            icon: const Icon(Icons.check_rounded),
            label: Text(_t('ticket.verify')),
          ),
        ],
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
