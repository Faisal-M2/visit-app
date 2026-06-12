import 'package:flutter/material.dart';
import 'package:visit_app/core/constants/app_colors.dart';
import 'package:visit_app/core/localization/l10n.dart';
import 'package:visit_app/core/widgets/visit_text_field.dart';
import 'package:visit_app/data/services/auth_service.dart';
import 'package:visit_app/features/business/viewmodel/add_business_viewmodel.dart';
import 'package:visit_app/features/business/widgets/business_error_banner.dart';
import 'package:visit_app/features/business/widgets/business_submit_success.dart';
import 'package:visit_app/features/business/widgets/category_picker_field.dart';

/// Full-screen "Add your business" registration form.
/// Requires the user to be signed in (gated by the caller).
class AddBusinessScreen extends StatefulWidget {
  const AddBusinessScreen({super.key});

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
        child: _submitted
            ? BusinessSubmitSuccess(onDone: () => Navigator.of(context).pop())
            : _buildForm(context),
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
                  BusinessErrorBanner(
                    text: context.t(
                      _viewModel.isDuplicate
                          ? 'business.duplicate'
                          : 'business.errorGeneric',
                    ),
                  ),
                VisitTextField(
                  fillColor: AppColors.surface,
                  controller: _crId,
                  label: context.t('business.commercialRegistrationId'),
                  icon: Icons.badge_outlined,
                  keyboardType: TextInputType.number,
                  validator: _required,
                ),
                const SizedBox(height: 14),
                VisitTextField(
                  fillColor: AppColors.surface,
                  controller: _businessName,
                  label: context.t('business.businessName'),
                  icon: Icons.storefront_outlined,
                  validator: _required,
                ),
                const SizedBox(height: 14),
                BusinessCategoryField(
                  value: _category,
                  label: context.t('business.category'),
                  validator: (v) =>
                      v == null ? context.t('business.required') : null,
                  onChanged: (v) => setState(() => _category = v),
                ),
                const SizedBox(height: 14),
                VisitTextField(
                  fillColor: AppColors.surface,
                  controller: _contactName,
                  label: context.t('business.contactName'),
                  icon: Icons.person_outline_rounded,
                  validator: _required,
                ),
                const SizedBox(height: 14),
                VisitTextField(
                  fillColor: AppColors.surface,
                  controller: _phone,
                  label: context.t('business.phone'),
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  validator: _required,
                ),
                const SizedBox(height: 14),
                VisitTextField(
                  fillColor: AppColors.surface,
                  controller: _email,
                  label: context.t('business.email'),
                  icon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  validator: _emailValidator,
                ),
                const SizedBox(height: 14),
                VisitTextField(
                  fillColor: AppColors.surface,
                  controller: _city,
                  label: context.t('business.city'),
                  icon: Icons.location_city_outlined,
                  validator: _required,
                ),
                const SizedBox(height: 14),
                VisitTextField(
                  fillColor: AppColors.surface,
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
