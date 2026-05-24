import 'package:flutter/foundation.dart';
import 'package:visit_app/core/base/base_view_model.dart';
import 'package:visit_app/data/services/supabase_service.dart';
import 'package:visit_app/data/services/visit_content_service.dart';

enum MessageRole { user, assistant }

class ChatMessage {
  const ChatMessage({required this.role, required this.text});

  final MessageRole role;
  final String text;
}

class AiConciergeViewModel extends BaseViewModel {
  AiConciergeViewModel({
    SupabaseService? supabaseService,
    VisitContentService? contentService,
  }) : _supabaseService = supabaseService ?? SupabaseService.instance,
       _contentService = contentService ?? VisitContentService.instance {
    _init();
  }

  final SupabaseService _supabaseService;
  final VisitContentService _contentService;

  final List<ChatMessage> _messages = [];
  bool _isSending = false;
  String _locale = 'en';

  List<ChatMessage> get messages => List.unmodifiable(_messages);
  bool get isSending => _isSending;
  bool get hasMessages => _messages.isNotEmpty;

  void _init() {
    _messages.add(
      const ChatMessage(
        role: MessageRole.assistant,
        text:
            'Hello! I\'m your Visit Sharqia AI Concierge. Ask me anything about '
            'destinations, activities, dining, transportation, or planning your '
            'perfect trip to Sharqia.',
      ),
    );
  }

  Future<void> sendMessage(String userText) async {
    final trimmed = userText.trim();
    if (trimmed.isEmpty || _isSending) return;

    _messages.add(ChatMessage(role: MessageRole.user, text: trimmed));
    _isSending = true;
    notifyListeners();

    try {
      final response = await _supabaseService.requireClient().rpc(
        'ai_concierge_message',
        params: {'p_message': trimmed, 'p_locale': _locale},
      );
      final reply = (response as String?) ?? '';
      _messages.add(ChatMessage(role: MessageRole.assistant, text: reply));
    } catch (e) {
      // If the RPC doesn't exist yet, fall back to a local helpful response.
      final fallback = _localFallback(trimmed);
      _messages.add(ChatMessage(role: MessageRole.assistant, text: fallback));
      debugPrint('AiConcierge RPC error: $e');
    } finally {
      _isSending = false;
      notifyListeners();
    }
  }

  /// Provides useful static answers while the backend RPC is not yet live.
  String _localFallback(String question) {
    final q = question.toLowerCase();
    final destinations = _contentService.getCachedDestinations();

    if (q.contains('destination') ||
        q.contains('place') ||
        q.contains('visit')) {
      if (destinations.isNotEmpty) {
        final names = destinations.take(3).map((d) => d.title).join(', ');
        return 'Some top destinations in Sharqia include: $names. Tap any destination card on the Home tab to explore details and book tickets.';
      }
    }
    if (q.contains('ticket') || q.contains('book') || q.contains('entry')) {
      return 'You can book tickets directly from any destination page. Tap "Book now" on the destination detail screen and complete secure payment via Moyasar.';
    }
    if (q.contains('hour') || q.contains('open') || q.contains('time')) {
      return 'Opening hours vary by destination. Visit any destination detail page to see the exact schedule, including last entry times.';
    }
    if (q.contains('price') || q.contains('cost') || q.contains('fee')) {
      return 'Ticket prices start from SAR 185 per person at most major destinations. Exact prices are shown on each destination detail page before booking.';
    }
    if (q.contains('transport') ||
        q.contains('uber') ||
        q.contains('careem') ||
        q.contains('how to get')) {
      return 'You can use Uber or Careem for transportation around Sharqia. Tap "Getting There" on any destination detail page for directions.';
    }
    return 'I\'m here to help you explore Sharqia! You can ask me about destinations, ticket booking, opening hours, prices, transportation, or activities. What would you like to know?';
  }

  void setLocale(String locale) {
    _locale = locale;
  }
}
