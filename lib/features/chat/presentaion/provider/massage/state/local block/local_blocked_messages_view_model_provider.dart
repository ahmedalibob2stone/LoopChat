
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../state/massage/model/local/local_blocked_message.dart';
import '../../../../state/massage/model/notifier/local_blocked_message_notifier.dart';




final localBlockedMessagesProvider = StateNotifierProvider<LocalBlockedMessagesNotifier,
    List<LocalBlockedMessage>>(
      (ref) => LocalBlockedMessagesNotifier(),
);
