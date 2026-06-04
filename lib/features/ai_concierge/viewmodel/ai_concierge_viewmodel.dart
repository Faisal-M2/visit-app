import 'package:flutter/foundation.dart';
import 'package:visit_app/core/base/base_view_model.dart';
import 'package:visit_app/core/localization/translation_assets.dart';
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
    String initialLocale = 'en',
  }) : _supabaseService = supabaseService ?? SupabaseService.instance,
       _contentService = contentService ?? VisitContentService.instance,
       _locale = initialLocale {
    _init();
  }

  final SupabaseService _supabaseService;
  final VisitContentService _contentService;

  final List<ChatMessage> _messages = [];
  bool _isSending = false;
  String _locale;
  Map<String, String> _copy = {};

  List<ChatMessage> get messages => List.unmodifiable(_messages);
  bool get isSending => _isSending;
  bool get hasMessages => _messages.isNotEmpty;

  Future<void> _init() async {
    _copy = await TranslationAssets.loadFlatCopy(_locale);
    _messages.add(
      ChatMessage(
        role: MessageRole.assistant,
        text: _message('ai.welcomeMessage'),
      ),
    );
    notifyListeners();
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
    final destinations = _contentService.getCachedDestinations(locale: _locale);

    if (q.contains('destination') ||
        q.contains('place') ||
        q.contains('visit')) {
      if (destinations.isNotEmpty) {
        final names = destinations.take(3).map((d) => d.title).join(', ');
        return _message('ai.fallbackDestinations', {'names': names});
      }
    }
    if (q.contains('ticket') || q.contains('book') || q.contains('entry')) {
      return _message('ai.fallbackTickets');
    }
    if (q.contains('hour') || q.contains('open') || q.contains('time')) {
      return _message('ai.fallbackHours');
    }
    if (q.contains('price') || q.contains('cost') || q.contains('fee')) {
      return _message('ai.fallbackPrices');
    }
    if (q.contains('transport') ||
        q.contains('uber') ||
        q.contains('careem') ||
        q.contains('how to get')) {
      return _message('ai.fallbackTransport');
    }
    return _message('ai.fallbackGeneral');
  }

  Future<void> setLocale(String locale) async {
    if (_locale == locale) return;
    _locale = locale;
    _copy = await TranslationAssets.loadFlatCopy(_locale);
    if (_messages.length == 1 &&
        _messages.first.role == MessageRole.assistant) {
      _messages[0] = ChatMessage(
        role: MessageRole.assistant,
        text: _message('ai.welcomeMessage'),
      );
    }
    notifyListeners();
  }

  String _message(String key, [Map<String, String> namedArgs = const {}]) {
    var value = _copy[key] ?? key;
    for (final entry in namedArgs.entries) {
      value = value.replaceAll('{${entry.key}}', entry.value);
    }
    return value;
  }
}
