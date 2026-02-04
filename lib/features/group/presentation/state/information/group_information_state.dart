import '../../../domain/entities/group_entity.dart';
import '../model/member_display_data_model.dart';

class GroupInfoState {
  final bool isLoading;
  final GroupEntity? groupData;
  final String? error;
  final List<MemberDisplayData>? members;
  final bool isOwner;
  final bool isAdmin;
  final bool isMember;


  GroupInfoState({
    this.isLoading = false,
    this.groupData,
    this.error,
    this.members = const [],
    this.isOwner = false,
    this.isAdmin = false,
    this.isMember = false,
  });

  GroupInfoState copyWith({
    bool? isLoading,
    GroupEntity? groupData,
    String? error,
    List<MemberDisplayData>? members,
    bool? isOwner,
    bool? isAdmin,
    bool? isMember,
  }) {
    return GroupInfoState(
      isLoading: isLoading ?? this.isLoading,
      groupData: groupData ?? this.groupData,
      error: error,
      members: members ?? this.members,
      isOwner: isOwner ?? this.isOwner,
      isAdmin: isAdmin ?? this.isAdmin,
      isMember: isMember ?? this.isMember,

    );
  }
}
