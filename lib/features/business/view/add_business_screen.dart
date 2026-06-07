import 'package:flutter/material.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/data/services/auth_service.dart';
import 'package:visit_app/features/business/viewmodel/add_business_viewmodel.dart';

/// Full-screen "Add your business" registration form.
/// Requires the user to be signed in (gated by the caller).
class AddBusinessScreen extends StatefulWidget {
  const AddBusinessScreen({super.key});

  static const List<String> categoryKeys = [
    'restaurant',
    'cafe',
    'hotel',
    'attraction',
    'shop',
    'tour',
    'other',
  ];

  @override
  State<AddBusinessScreen> createState() => _AddBusinessScreenState();
}

class _AddBusinessScreenState extends State<AddBusinessScreen> {
  final _formKey = GlobalKey<FormState>();
  final _viewModel = AddBusinessViewModel();

  final _crId = TextEditingController();
  final _businessName = TextEditingController();
  final _contactName = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _city = TextEditingController();
  final _description = TextEditingController();

  String? _category;
  bool _submitted = false;

  @override
  void initState() {
    super.initState();
    _email.text = AuthService.instance.currentUser?.email ?? '';
  }

  @override
  void dispose() {
    _viewModel.dispose();
    _crId.dispose();
    _businessName.dispose();
    _contactName.dispose();
    _phone.dispose();
    _email.dispose();
    _city.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final ok = await _viewModel.submit(
      commercialRegistrationId: _crId.text.trim(),
      businessName: _businessName.text.trim(),
      category: _category ?? '',
      contactName: _contactName.text.trim(),
      phone: _phone.text.trim(),
      email: _email.text.trim(),
      city: _city.text.trim(),
      description: _description.text.trim(),
    );

    if (!mounted) return;
    if (ok) {
      setState(() => _submitted = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: Text(context.t('business.title')),
      ),
      body: SafeArea(
        child: _submitted ? _buildSuccess(context) : _buildForm(context),
      ),
    );
  }

  Widget _buildForm(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  context.t('business.subtitle'),
                  style: const TextStyle(
                    color: AppColors.secondaryText,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 20),
                if (_viewModel.hasError)
                  _ErrorBanner(
                    text: context.t(
                      _viewModel.isDuplicate
                          ? 'business.duplicate'
                          : 'business.errorGeneric',
                    ),
                  ),
                _Field(
                  controller: _crId,
                  label: context.t('business.commercialRegistrationId'),
                  icon: Icons.badge_outlined,
                  keyboardType: TextInputType.number,
                  validator: _required,
                ),
                const SizedBox(height: 14),
                _Field(
                  controller: _businessName,
                  label: context.t('business.businessName'),
                  icon: Icons.storefront_outlined,
                  validator: _required,
                ),
                const SizedBox(height: 14),
                _CategoryField(
                  value: _category,
                  label: context.t('business.category'),
                  validator: (v) =>
                      v == null ? context.t('business.required') : null,
                  onChanged: (v) => setState(() => _category = v),
                ),
                const SizedBox(height: 14),
                _Field(
                  controller: _contactName,
                  label: context.t('business.contactName'),
                  icon: Icons.person_outline_rounded,
                  validator: _required,
                ),
                const SizedBox(height: 14),
                _Field(
                  controller: _phone,
                  label: context.t('business.phone'),
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  validator: _required,
                ),
                const SizedBox(height: 14),
                _Field(
                  controller: _email,
                  label: context.t('business.email'),
                  icon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  validator: _emailValidator,
                ),
                const SizedBox(height: 14),
                _Field(
                  controller: _city,
                  label: context.t('business.city'),
                  icon: Icons.location_city_outlined,
                  validator: _required,
                ),
                const SizedBox(height: 14),
                _Field(
                  controller: _description,
                  label: context.t('business.description'),
                  icon: Icons.notes_rounded,
                  maxLines: 4,
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _viewModel.isLoading ? null : _submit,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.fuchsia,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                  ),
                  child: _viewModel.isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          context.t('business.submit'),
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSuccess(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 36),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.hourglass_top_rounded,
              color: AppColors.gold,
              size: 72,
            ),
            const SizedBox(height: 20),
            Text(
              context.t('business.successTitle'),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: AppColors.gold.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.gold.withValues(alpha: 0.5),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.schedule_rounded,
                    color: AppColors.gold,
                    size: 16,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    context.t('business.pendingApproval'),
                    style: const TextStyle(
                      color: AppColors.gold,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Text(
              context.t('business.successBody'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.secondaryText,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.fuchsia,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                ),
                child: Text(
                  context.t('business.done'),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? context.t('business.required') : null;

  String? _emailValidator(String? v) {
    if (v == null || v.trim().isEmpty) return context.t('business.required');
    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!emailRegex.hasMatch(v.trim())) {
      return context.t('business.emailInvalid');
    }
    return null;
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.controller,
    required this.label,
    required this.icon,
    this.keyboardType,
    this.maxLines = 1,
    this.validator,
  });

  final TextEditingController controller;
  final String label;
  final IconData icon;
  final TextInputType? keyboardType;
  final int maxLines;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      style: const TextStyle(color: AppColors.primaryText),
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        alignLabelWithHint: maxLines > 1,
        labelStyle: const TextStyle(color: AppColors.secondaryText),
        prefixIcon: Icon(icon, color: AppColors.secondaryText, size: 20),
        filled: true,
        fillColor: AppColors.surface,
        border: _border(AppColors.border),
        enabledBorder: _border(AppColors.border),
        focusedBorder: _border(AppColors.fuchsia),
        errorBorder: _border(AppColors.fuchsia),
        focusedErrorBorder: _border(AppColors.fuchsia),
      ),
    );
  }

  OutlineInputBorder _border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(16),
    borderSide: BorderSide(color: color),
  );
}

class _CategoryField extends StatelessWidget {
  const _CategoryField({
    required this.value,
    required this.label,
    required this.onChanged,
    required this.validator,
  });

  final String? value;
  final String label;
  final ValueChanged<String?> onChanged;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      validator: validator,
      isExpanded: true,
      dropdownColor: AppColors.surface,
      style: const TextStyle(color: AppColors.primaryText),
      icon: const Icon(Icons.expand_more_rounded, color: AppColors.secondaryText),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: AppColors.secondaryText),
        prefixIcon: const Icon(
          Icons.category_outlined,
          color: AppColors.secondaryText,
          size: 20,
        ),
        filled: true,
        fillColor: AppColors.surface,
        border: _border(AppColors.border),
        enabledBorder: _border(AppColors.border),
        focusedBorder: _border(AppColors.fuchsia),
        errorBorder: _border(AppColors.fuchsia),
        focusedErrorBorder: _border(AppColors.fuchsia),
      ),
      items: [
        for (final key in AddBusinessScreen.categoryKeys)
          DropdownMenuItem(
            value: key,
            child: Text(context.t('business.categories.$key')),
          ),
      ],
      onChanged: onChanged,
    );
  }

  OutlineInputBorder _border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(16),
    borderSide: BorderSide(color: color),
  );
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: AppColors.fuchsia.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.fuchsia.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded,
              color: AppColors.fuchsia, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: AppColors.primaryText),
            ),
          ),
        ],
      ),
    );
  }
}
