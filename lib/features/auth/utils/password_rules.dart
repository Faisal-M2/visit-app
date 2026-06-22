/// Pure password-strength validation shared by sign-up and password-reset
/// forms. No Supabase or ViewModel dependency — safe to call directly
/// from any Form field validator.
class PasswordRules {
  PasswordRules._();

  static const int minLength = 8;

  /// A small denylist of common weak passwords. Not exhaustive — this
  /// is a basic guardrail against the most obvious choices, not a full
  /// breached-password check (which would need a network call and is
  /// out of scope for a pure client-side validator).
  static const Set<String> _commonPasswords = {
    'password',
    'password1',
    'password123',
    '123456',
    '12345678',
    '123456789',
    '1234567890',
    'qwerty123',
    'qwertyuiop',
    'letmein',
    'welcome1',
    'iloveyou',
    'admin123',
    'abc12345',
  };

  /// Returns a translation key describing the first failed rule, or
  /// null if [password] passes all checks. Callers resolve the key via
  /// context.t(...).
  ///
  /// [email] is optional — pass the current/target account email to
  /// also reject passwords that match it (case-insensitive). Omit it
  /// for flows where no email is available yet (shouldn't normally
  /// happen, but keeps this function usable without one).
  static String? firstFailure(String password, {String? email}) {
    if (password.length < minLength) return 'auth.passwordMin';
    if (!password.contains(RegExp(r'[A-Z]'))) return 'auth.passwordNeedsUpper';
    if (!password.contains(RegExp(r'[0-9]'))) return 'auth.passwordNeedsNumber';
    if (_commonPasswords.contains(password.toLowerCase())) {
      return 'auth.passwordTooCommon';
    }
    if (email != null && email.isNotEmpty) {
      final localPart = email.split('@').first.toLowerCase();
      if (password.toLowerCase() == email.toLowerCase() ||
          password.toLowerCase() == localPart) {
        return 'auth.passwordMatchesEmail';
      }
    }
    return null;
  }
}
