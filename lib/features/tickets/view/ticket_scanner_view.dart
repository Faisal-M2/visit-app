import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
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
  // Controller used only to decode a QR from a still photo (no live preview).
  final MobileScannerController _analyzer = MobileScannerController(
    formats: const [BarcodeFormat.qrCode],
    autoStart: false,
  );
  final ImagePicker _picker = ImagePicker();
  bool _isDialogOpen = false;
  bool _noQrFound = false;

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
    _analyzer.dispose();
    super.dispose();
  }

  /// Takes a photo with the native camera (great autofocus) and decodes the QR
  /// from that still image — far more reliable than the live preview.
  Future<void> _scanFromPhoto(TicketScannerViewModel viewModel) async {
    final XFile? photo = await _picker.pickImage(
      source: ImageSource.camera,
      preferredCameraDevice: CameraDevice.rear,
    );
    if (photo == null || !mounted) return;

    setState(() => _noQrFound = false);

    final capture = await _analyzer.analyzeImage(
      photo.path,
      formats: const [BarcodeFormat.qrCode],
    );
    final token = capture?.barcodes.firstOrNull?.rawValue;
    if (token == null || token.isEmpty) {
      if (mounted) setState(() => _noQrFound = true);
      return;
    }

    final result = await viewModel.scanToken(token);
    if (result != null && mounted) {
      _showResultDialog(viewModel, result);
    }
  }

  /// Verifies a code typed in manually — the reliable fallback.
  Future<void> _submitManualToken(
    String token,
    TicketScannerViewModel viewModel,
  ) async {
    final trimmed = token.trim();
    if (trimmed.isEmpty) return;
    FocusScope.of(context).unfocus();
    setState(() => _noQrFound = false);
    final result = await viewModel.scanToken(trimmed);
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
          : _IdleState(
              viewModel: viewModel,
              errorMessage: viewModel.errorMessage,
              noQrFound: _noQrFound,
              onScanPhoto: () => _scanFromPhoto(viewModel),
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
              onPressed: () => Navigator.of(dialogContext).pop(),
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

class _IdleState extends StatefulWidget {
  const _IdleState({
    required this.viewModel,
    required this.errorMessage,
    required this.noQrFound,
    required this.onScanPhoto,
    required this.onManualSubmit,
  });

  final TicketScannerViewModel viewModel;
  final String? errorMessage;
  final bool noQrFound;
  final VoidCallback onScanPhoto;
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
          if (widget.noQrFound) ...[
            const SizedBox(height: 18),
            Text(
              _t('ticket.noQrFound'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.fuchsia,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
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
            onPressed: widget.onScanPhoto,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.blue,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(52),
            ),
            icon: const Icon(Icons.photo_camera_rounded),
            label: Text(_t('ticket.scanPhoto')),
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
            style: const TextStyle(color: AppColors.secondaryText, fontSize: 13),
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
