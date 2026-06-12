-- ============================================================
-- Remove the old "Al Ula" direction from user-facing app copy.
-- The app covers the Sharqia (Eastern Province) region.
-- Updates ui_translations (surfaced to the app via the mobile_copy view).
-- ============================================================
UPDATE ui_translations SET value = 'Visit Sharqia'
  WHERE key = 'mobile.app.title' AND locale = 'en';
UPDATE ui_translations SET value = 'زوروا الشرقية'
  WHERE key = 'mobile.app.title' AND locale = 'ar';

UPDATE ui_translations SET value = 'Sharqia'
  WHERE key = 'mobile.location.default' AND locale = 'en';
UPDATE ui_translations SET value = 'الشرقية'
  WHERE key = 'mobile.location.default' AND locale = 'ar';

UPDATE ui_translations SET value = 'Your bookable Sharqia tickets and secure QR passes.'
  WHERE key = 'mobile.ticket.walletSummary' AND locale = 'en';
UPDATE ui_translations SET value = 'تذاكر الشرقية القابلة للحجز ورموز الدخول الآمنة.'
  WHERE key = 'mobile.ticket.walletSummary' AND locale = 'ar';
