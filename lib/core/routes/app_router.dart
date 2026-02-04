import 'dart:io';
import 'package:flutter/material.dart';
import 'package:loopchat/core/routes/page_routes.dart';

import '../../app/presentation/onboarding/welcome_screen.dart';
import '../../features/auth/presentation/screan/OTP_screan.dart';
import '../../features/auth/presentation/screan/login_screan.dart';
import '../../features/call/presentation/view/group call/video/group_active_call_screan.dart';
import '../../features/call/presentation/view/group call/video/group_incoming_call_screan.dart';
import '../../features/call/presentation/view/group call/video/group_outgoing_call_screen.dart';
import '../../features/call/presentation/view/singel call/audio/incomming_audio_call_screan.dart';
import '../../features/call/presentation/view/singel call/audio/single_caller_audio_call_screan.dart';
import '../../features/call/presentation/view/singel call/audio/single_receiver_audio_call_screan.dart';
import '../../features/call/presentation/view/singel call/video/single_outgoing_video_call.dart';
import '../../features/chat/presentaion/screan/chat/mobile_chat_screan.dart';
import '../../features/chat/presentaion/screan/contact/widgets/archive/archived_chats_screen.dart';
import '../../features/contact/presentation/view/contacts_screan.dart';
import '../../features/group/presentation/view/create/create_group_screan.dart';
import '../../features/group/presentation/view/manage/group_profile.dart';
import '../../features/profile/presentation/screan/disappearing message/disappearing_message_screen.dart';
import '../../features/profile/presentation/screan/encryption/encryption_info_screen.dart';
import '../../features/profile/presentation/screan/profile_screan.dart';
import '../../features/settings/presentation/screan/settings/acount/account_details_screan.dart';
import '../../features/settings/presentation/screan/settings/acount/change number/change_number_info_screan.dart';
import '../../features/settings/presentation/screan/settings/acount/change number/enter_phone_number.dart';
import '../../features/settings/presentation/screan/settings/acount/change number/success_screan.dart';
import '../../features/settings/presentation/screan/settings/acount/delete account/delete_account_screen.dart';
import '../../features/settings/presentation/screan/settings/acount/email/email_screen.dart';
import '../../features/settings/presentation/screan/settings/acount/report/report_screan.dart';
import '../../features/settings/presentation/screan/settings/acount/security/security_notification_screan.dart';
import '../../features/settings/presentation/screan/settings/acount/twostep/set_pin_screan.dart';
import '../../features/settings/presentation/screan/settings/acount/twostep/two_step_verification_screen.dart';
import '../../features/settings/presentation/screan/settings/privacy/about/privacy_about_screan.dart';
import '../../features/settings/presentation/screan/settings/privacy/advanced/advanced_privacy_screan.dart';
import '../../features/settings/presentation/screan/settings/privacy/app lock/app_lock_gate.dart';
import '../../features/settings/presentation/screan/settings/privacy/app lock/app_lock_screan.dart';
import '../../features/settings/presentation/screan/settings/privacy/auto disappear screan/auth_disappear_massage_titel.dart';
import '../../features/settings/presentation/screan/settings/privacy/auto disappear screan/auto_disappear_sscrean.dart';
import '../../features/settings/presentation/screan/settings/privacy/block/blocked_users_screan.dart';
import '../../features/settings/presentation/screan/settings/privacy/block/select_contact_to_block_screan.dart';
import '../../features/settings/presentation/screan/settings/privacy/call/privacy_calls_screan.dart';
import '../../features/settings/presentation/screan/settings/privacy/camera effect/camera_effects_listtile.dart';
import '../../features/settings/presentation/screan/settings/privacy/group/excluded_contact_screan.dart';
import '../../features/settings/presentation/screan/settings/privacy/group/group_privacy_screan.dart';
import '../../features/settings/presentation/screan/settings/privacy/last seen and online/excluded_contact_last_seen_and_online_screan.dart';
import '../../features/settings/presentation/screan/settings/privacy/last seen and online/last_seen_and_online_screan.dart';
import '../../features/settings/presentation/screan/settings/privacy/links/links_privacy_screan.dart';
import '../../features/settings/presentation/screan/settings/privacy/privacy_screan.dart';
import '../../features/settings/presentation/screan/settings/privacy/profile/excluded_contacts_profile_privacy_screan.dart';
import '../../features/settings/presentation/screan/settings/privacy/profile/profile_privacy_screan.dart';
import '../../features/settings/presentation/screan/settings/privacy/review/account_protection_screan.dart';
import '../../features/settings/presentation/screan/settings/privacy/review/add_big_privacy_to _your _chats.dart';
import '../../features/settings/presentation/screan/settings/privacy/review/control_in_my_private_information.dart';
import '../../features/settings/presentation/screan/settings/privacy/review/privacy_settings_review_screan.dart';
import '../../features/settings/presentation/screan/settings/privacy/review/select_who_can_connect_with_you.dart';
import '../../features/settings/presentation/screan/settings/privacy/status/my_contact_exception_screan.dart';
import '../../features/settings/presentation/screan/settings/privacy/status/onlyshare_with_screan.dart';
import '../../features/settings/presentation/screan/settings/privacy/status/status_privacy_scraen.dart';
import '../../features/settings/presentation/screan/settings/profile_screan/update_profile_screan.dart';
import '../../features/settings/presentation/screan/settings/settings/settings_screan.dart';
import '../../features/status/presentation/screan/upload/select_status_screan.dart';
import '../../features/user/presentation/ui/add/add_user_info_screan.dart';
import '../../features/user/presentation/ui/ckeck/ckeck_user.dart';
import '../layout/mobile_screen_layout.dart';


class OnGenerateRoutes{
  static Route<dynamic>? route(RouteSettings settings) {
    switch (settings.name) {
      case PageRouter.checkUser:
        {
          return MaterialPageRoute(builder: (_) => CheckUserScreen());
        }
      case PageRouter.Welcome_Screan:
        {
          return MaterialPageRoute(builder: (_) => WelcomeScrean());
        }

      case PageRouter.LoginScrean:
        {
          return MaterialPageRoute(builder: (_) => LoginScreen());
        }



      case PageRouter.otp_screan:
        final args = settings.arguments as Map<String, dynamic>;
        final isFromAddAccount = args['isFromAddAccount'] as bool;
        final phoneNumber = args['phoneNumber'] ;

        return routeBuilder(VerifyScreen(
          isFromAddAccount: isFromAddAccount, phoneNumber: phoneNumber,
        ));

      case PageRouter.AddUserInfoScrean:
        {
          return routeBuilder(
              AddUserInfoScrean());
        }
    //DisappearingMessageScreen
      case PageRouter.DisappearingMessageScreen:
        final arguments = settings.arguments as Map<String, dynamic>;
        final chatId = arguments['chatId'] ?? '';
        {
          return routeBuilder(
              DisappearingMessageScreen(chatId: chatId,));
        }
      case PageRouter.ContactsScrean:


        {
          return MaterialPageRoute(
              builder: (context) =>

                  ContactsScrean()

          );
        }



      case PageRouter.MobileScreenLayout:
        {
          return routeBuilder(
              MobileScreenLayout());
        }

      case PageRouter.IncomingCallScreen:
        final arguments = settings.arguments as Map<String, dynamic>;

        final receiverId = arguments['receiverId']?? '';
        {
          return MaterialPageRoute(
              builder: (context) =>
                  IncomingCallScreen(receiverId:receiverId,)

          );
        }
      case PageRouter.OutgoingCallScreen:
        final arguments = settings.arguments as Map<String, dynamic>;
        final receiverName = arguments['receiverName'] ?? '';
        final receiverPic = arguments['receiverPic']?? '';
        final receiverId = arguments['receiverId']?? '';

        final isVideo = arguments['isVideo'] ?? true;

        {
          return MaterialPageRoute(
              builder: (context) =>
                  OutgoingCallScreen(receiverName: receiverName, receiverPic: receiverPic,
                    isVideo: isVideo, receiverId: receiverId,
                  )

          );
        }

      case PageRouter.GroupOutgoingCallScreen:
        final arguments = settings.arguments as Map<String, dynamic>;
        final groupName = arguments['groupName'] ?? '';
        final isVideo = arguments['isVideo'] ?? true;
        final groupProfilePic = arguments['groupProfilePic'] ?? '';


        {
          return MaterialPageRoute(
              builder: (context) =>
                  GroupOutgoingCallScreen( groupName:
                  groupName, groupProfilePic: groupProfilePic, isVideo:isVideo,
                  )

          );
        }
      case PageRouter.GroupActiveCallScreen:
        final arguments = settings.arguments as Map<String, dynamic>;
        final callId = arguments['callId'] ?? '';


        {
          return MaterialPageRoute(
              builder: (context) =>
                  GroupActiveCallScreen(callId: callId,
                  )

          );
        }
      case PageRouter.GroupIncomingCallScreen:


        {
          return MaterialPageRoute(
              builder: (context) =>
                  GroupIncomingCallScreen(
                  )

          );
        }
    //GroupOutgoingCallScreen GroupIncomingCallScreen GroupActiveCallScreen
      case PageRouter.SingleCallCallerScreen:
        final arguments = settings.arguments as Map<String, dynamic>;
        final receiverName = arguments['receiverName'] ?? '';
        final receiverPic = arguments['receiverPic']?? '';
        final receiverId = arguments['receiverId']?? '';

        {
          return MaterialPageRoute(
              builder: (context) =>
                  SingleCallCallerScreen(receiverName: receiverName, receiverPic: receiverPic, receiverId: receiverId,)

          );
        }
      case PageRouter.SingleCallReceiverScreen:

        {
          return MaterialPageRoute(
              builder: (context) =>
                  SingleCallReceiverScreen()

          );
        }
    //SingleCallReceiverScreen
      case PageRouter.MobileChatScreen:
        final arguments = settings.arguments as Map<String, dynamic>;
        final name = arguments['name'] ?? '';
        final uid = arguments['uid']?? '';
        final isGroupChat = arguments['isGroupChat']?? '';
        final profilePic = arguments['profilePic']?? '';



        {
          return routeBuilder(
              MobileChatScreen(isGroupChat: isGroupChat,
                name: name,
                uid: uid,
                profilePic: profilePic,
              ));
        }
      case PageRouter.status:
        final photofromgallery = settings.arguments as File;
        {
          return routeBuilder(
              SelectStatusScreen(file: photofromgallery,));
        }

      case PageRouter.GroupScrean:
        {
          return routeBuilder(
              CreateGroupScreen());
        }
      case PageRouter.Profile_Chat:
        final arguments = settings.arguments as Map<String, dynamic>;
        final name = arguments['name'];
        final uid = arguments['uid'];
        final profilePic = arguments['profile'];



        {
          return routeBuilder(
              ProfileChat(uid: uid, profilePic: profilePic, name: name,
              ));
        }
      case PageRouter.Profile_group:
        final arguments = settings.arguments as Map<String, dynamic>;
        final groupId = arguments['groupId'];
        final members = arguments['members'];

        return routeBuilder(
            GroupProfile(groupId: groupId, members: members,));



      case PageRouter.Edit_Profile:{return routeBuilder(EditProfileScreen());}

      case PageRouter.Add_Usr_To_Group:


      case PageRouter.Encryption_Info_Screen:
        return routeBuilder(EncryptionInfoScreen());


      case PageRouter.archiveScreen:
        return routeBuilder(ArchivedChatsScreen());

      case PageRouter.SettingsScreen:
        return routeBuilder(SettingsScreen());


      case PageRouter.AccountDetailsScreen:
        return routeBuilder(AccountDetailsScreen());

      case PageRouter.EnterPhoneNumberScreen:
        return routeBuilder(EnterPhoneNumberScreen());

      case PageRouter.SuccessScreen:
        return routeBuilder(SuccessScreen());

      case PageRouter.SetPinScreen:
        return routeBuilder(SetPinScreen());

      case PageRouter.EditEmailScreen:
        return routeBuilder(EditEmailScreen());

      case PageRouter.SecurityNotificationsScreen:
        return routeBuilder(SecurityNotificationsScreen());

      case PageRouter.TwoStepVerificationScreen:
        return routeBuilder(TwoStepVerificationScreen());

      case PageRouter.ChangeNumberInfoScreen:
        return routeBuilder(ChangeNumberInfoScreen());

      case PageRouter.AccountReportScreen:
        return routeBuilder(AccountReportScreen());

      case PageRouter.DeleteAccountScreen:
        return routeBuilder(DeleteAccountScreen());

      case PageRouter.LastSeenAndOnlineScreen:
        return routeBuilder(LastSeenAndOnlineScreen());

      case PageRouter.ExcludedContactsLastSeenAndOnlineScreen:
        return routeBuilder(ExcludedContactsLastSeenAndOnlineScreen());

      case PageRouter.AdvancedPrivacyScreen:
        return routeBuilder(AdvancedPrivacyScreen());

      case PageRouter.PrivacyScreen:
        return routeBuilder(PrivacyScreen());

      case PageRouter.AppLockGate:
        return routeBuilder(AppLockGate());

      case PageRouter.AppLockMainScreen:
        return routeBuilder(AppLockMainScreen());



      case PageRouter.SelectContactToBlockScreen:
        return routeBuilder(SelectContactToBlockScreen());

      case PageRouter.BlockedUsersScreen:
        return routeBuilder(BlockedUsersScreen());

      case PageRouter.CameraEffectsListTile:
        return routeBuilder(CameraEffectsListTile());


      case PageRouter.PrivacyCallsScreen:
        return routeBuilder(PrivacyCallsScreen());

      case PageRouter.ExcludedContactsScreen:
        return routeBuilder(ExcludedContactsScreen());

      case PageRouter.GroupPrivacyScreen:
        return routeBuilder(GroupPrivacyScreen());

      case PageRouter.ProfileLinksPrivacyScreen:
        return routeBuilder(ProfileLinksPrivacyScreen());

      case PageRouter.ExcludedContactsProfilePrivacyScreen:
        return routeBuilder(ExcludedContactsProfilePrivacyScreen());

      case PageRouter.ProfilePhotoPrivacyScreen:
        return routeBuilder(ProfilePhotoPrivacyScreen());


      case PageRouter.AutoDisappearSettingsScreen:
        return routeBuilder(AutoDisappearSettingsScreen());
      case PageRouter.AccountProtectionScreen:
        return routeBuilder(AccountProtectionScreen());

      case PageRouter.AddBigPrivacyToYourChats:
        return routeBuilder(AddBigPrivacyToYourChats());

      case PageRouter.PrivacySettingsReviewScreen:
        return routeBuilder(PrivacySettingsReviewScreen());

      case PageRouter.ControlInMyPrivateInformation:
        return routeBuilder(ControlInMyPrivateInformation());

      case PageRouter.ChooseWhoCanContactWithYou:
        return routeBuilder(ChooseWhoCanContactWithYou());

      case PageRouter.MyContactsExceptScreen:
        return routeBuilder(ContactsExceptScreen());

      case PageRouter.OnlyShareWithScreen:
        return routeBuilder(ShareWithOnlyScreen());

      case PageRouter.AboutPrivacyScreen:
        return routeBuilder(AboutPrivacyScreen());

      case PageRouter.StatusPrivacyScreen:
        return routeBuilder(StatusPrivacyScreen());

      case PageRouter.AutoDisappearMessageTile:
        return routeBuilder(AutoDisappearMessageTile(rightSideText: 'DisappearMessage after 24', onTap: () {  },));


      default:{
        return null;

      }
    }
  }

}
dynamic routeBuilder(Widget child){
  return MaterialPageRoute(builder: (context)=>child);

}
class NoPageFound extends StatelessWidget {
  const NoPageFound({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Page not found "),
      ),
      body: Center(child: Text("Page not found "),),
    );
  }
}
