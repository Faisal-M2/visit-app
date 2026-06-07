import 'package:visit_app/data/services/supabase_service.dart';

/// Handles "Add your business" submissions to Supabase.
class BusinessService {
  BusinessService._();

  static final BusinessService instance = BusinessService._();

  final SupabaseService _supabaseService = SupabaseService.instance;

  /// Inserts a business profile (status: pending) for the signed-in user.
  ///
  /// Throws a [PostgrestException] with code `23505` if the commercial
  /// registration ID already exists (the business is already registered).
  Future<void> submitBusiness({
    required String commercialRegistrationId,
    required String businessName,
    required String category,
    required String contactName,
    required String phone,
    required String email,
    required String city,
    required String description,
  }) async {
    final client = _supabaseService.requireClient();
    await client.from('businesses').insert({
      'commercial_registration_id': commercialRegistrationId,
      'name': businessName,
      'category_key': category,
      'contact_name': contactName,
      'phone': phone,
      'email': email,
      'city': city,
      'description': description,
      'submitted_by': client.auth.currentUser?.id,
    });
  }
}
