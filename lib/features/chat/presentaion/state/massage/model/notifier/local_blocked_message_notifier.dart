  import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../local/local_blocked_message.dart';

    class LocalBlockedMessagesNotifier extends StateNotifier<List<LocalBlockedMessage>> {
      LocalBlockedMessagesNotifier() : super([]);

      void addLocalBlockedMessage(LocalBlockedMessage message) {
        state = [...state, message];
      }

      void clear() {
        state = [];
      }
    }
