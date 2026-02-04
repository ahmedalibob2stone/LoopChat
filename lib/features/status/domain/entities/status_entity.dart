
  class StatusEntity {
    final String uid;
    final String username;
    final List<String> messages;
    final String phoneNumber;
    final List<String> photoUrls;
    final String profilePic;
    final DateTime createdAt;
    final String statusId;
    final List<String> whoCanSee;
    final Map<String, List<String>> seenBy;


    StatusEntity({
      required this.uid,
      required this.username,
      required this.messages,
      required this.phoneNumber,
      required this.photoUrls,
      required this.profilePic,
      required this.createdAt,
      required this.statusId,
      required this.whoCanSee,
      required this.seenBy,
    });
  }
