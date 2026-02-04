import '../../state/model/member_display_data_model.dart';
import 'group_information_viewmodel.dart';

extension GroupPermissions on GroupInfoViewModel {
  bool get canEditName => state.isOwner || state.isAdmin;
  bool get canEditProfile => state.isOwner || state.isAdmin;

  bool get canAddMembers => state.isOwner || state.isAdmin;

  bool get canDeleteGroup => state.isOwner;

  bool get canLeaveGroup => state.isMember && !state.isOwner;
  bool get Owner => state.isOwner ;
  bool get isAdmin => state.isAdmin ;
  bool get mangers => state.isOwner || state.isAdmin ;

  bool canRemoveMember(MemberDisplayData member) {
    if (state.isOwner) return !member.isOwner;
    if (state.isAdmin) return !member.isOwner && !member.isAdmin;
    return false;
  }

  bool canMakeAdmin(MemberDisplayData member) {
    return state.isOwner && !member.isOwner && !member.isAdmin;
  }

  bool canRemoveAdmin(MemberDisplayData member) {
    return state.isOwner && member.isAdmin;
  }
}
