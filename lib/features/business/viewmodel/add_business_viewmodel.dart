import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:visit_app/core/base/base_view_model.dart';
import 'package:visit_app/data/services/business_service.dart';

class AddBusinessViewModel extends BaseViewModel {
  AddBusinessViewModel({BusinessService? service})
    : _service = service ?? BusinessService.instance;

  final BusinessService _service;

  /// Set to true when the failure was a duplicate commercial registration ID.
  bool _isDuplicate = false;
  bool get isDuplicate => _isDuplicate;

  Future<bool> submit({
    required String commercialRegistrationId,
    required String businessName,
    required String category,
    required String contactName,
    required String phone,
    required String email,
    required String city,
    required String description,
  }) async {
    if (isLoading) return false;
    _isDuplicate = false;
    setLoading();
    try {
      await _service.submitBusiness(
        commercialRegistrationId: commercialRegistrationId,
        businessName: businessName,
        category: category,
        contactName: contactName,
        phone: phone,
        email: email,
        city: city,
        description: description,
      );
      setSuccess();
      return true;
    } catch (e) {
      debugPrint('Business submit error: $e');
      // 23505 = unique_violation → commercial registration already registered.
      if (e is PostgrestException && e.code == '23505') {
        _isDuplicate = true;
      }
      setError(e.toString());
      return false;
    }
  }
}
