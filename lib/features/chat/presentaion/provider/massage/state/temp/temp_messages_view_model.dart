import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../state/massage/model/notifier/temp_messages_viewmodel.dart';
import '../../../../state/massage/model/temp/temp_massage_entity.dart';



final tempMessageProvider =
StateNotifierProvider<TempMessageNotifier, List<TempMessage>>(
      (ref) => TempMessageNotifier(),
);
