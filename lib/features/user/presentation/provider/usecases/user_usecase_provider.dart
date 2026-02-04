
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../auth/presentation/providers/repsoitory/auth_api_reposiory_provider.dart';
import '../../../domain/usecases/add_user_name_usecase.dart';
import '../../../domain/usecases/add_user_profile_picture_usecase.dart';
import '../../../domain/usecases/add_user_status_usecase.dart';
import '../../../domain/usecases/get_my_data_stream_usecase.dart';
import '../../../domain/usecases/get_user_by_id_usecase.dart';
import '../../../domain/usecases/save_user_data_to_firebase_usecase.dart';
import '../../../domain/usecases/update_uer_profile_picture_usecase.dart';
import '../../../domain/usecases/update_uer_status_usecase.dart';
import '../../../domain/usecases/update_user_name_usercase.dart';
import '../repository/repository_provider.dart';

final addProfileImageUseCaseProvider = Provider<AddProfileImageUseCase>((ref) {
  final repository = ref.read(userRepositoryProvider);
  final auth = ref.read(authUserRepositoryProvider);

  return AddProfileImageUseCase(repository,auth);
});
final addUserNameUseCaseProvider = Provider<AddUserNameUseCase>((ref) {
  final repository = ref.read(userRepositoryProvider);
  final authuser = ref.read(authUserRepositoryProvider);

  return AddUserNameUseCase(repository,authuser);
});
final addUserStatusUseCaseProvider = Provider<AddUserStatusUseCase>((ref) {
  final repository = ref.read(userRepositoryProvider);
  final auth = ref.read(authUserRepositoryProvider);

  return AddUserStatusUseCase(repository,auth);
});
final getMyDataStreamUseCaseProvider = Provider<GetMyDataStreamUseCase>((ref) {
  final repository = ref.read(userRepositoryProvider);
  return GetMyDataStreamUseCase(repository);
});
final getUserByIdUseCaseProvider = Provider<GetUserByIdUseCase>((ref) {
  final repository = ref.read(userRepositoryProvider);
  return GetUserByIdUseCase(repository);
});
final saveUserDataToFirebaseUseCaseProvider = Provider<SaveUserDataToFirebaseUseCase>((ref) {
  final repository = ref.read(userRepositoryProvider);
  final auth = ref.read(authUserRepositoryProvider);

  return SaveUserDataToFirebaseUseCase(repository: repository, auth: auth);
});

final updateProfileImageUseCaseProvider = Provider<UpdateProfileImageUseCase>((ref) {
  final repository = ref.read(userRepositoryProvider);
  final auth = ref.read(authUserRepositoryProvider);

  return UpdateProfileImageUseCase(repository,auth);
});
final updateUserNameUseCaseProvider = Provider<UpdateUserNameUseCase>((ref) {
  final repository = ref.read(userRepositoryProvider);
  final authuser = ref.read(authUserRepositoryProvider);

  return UpdateUserNameUseCase(repository,authuser);
});
final updateUserStatusUseCaseProvider = Provider<UpdateUserStatusUseCase>((ref) {
  final repository = ref.read(userRepositoryProvider);
  final auth = ref.read(authUserRepositoryProvider);

  return UpdateUserStatusUseCase(repository,auth);
});