

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../state/contact/search/search_chat_user_contact_state.dart';
import '../../../viewmodel/contact/contact/search/search_chat_contact_view_model.dart';
import '../usecase/chat_group_contact_usecase_provider.dart';
import '../usecase/chat_user_contact_usecase_provider.dart';

final searchChatContactViewModelProvider = StateNotifierProvider<
    SearchChatUserContactViewModel, SearchChatContactState>((ref) {
  final searchUseCase = ref.watch(SearchContactUseCaseProvider);
final  searchGroupUseCase= ref.read(searchGroupUseCaseProvider);

  return SearchChatUserContactViewModel(
    searchContactUseCase: searchUseCase, searchGroupUseCase: searchGroupUseCase,

  );
});
