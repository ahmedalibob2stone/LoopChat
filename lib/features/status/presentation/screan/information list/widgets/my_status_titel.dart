import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../domain/entities/status_entity.dart';
import '../../story/status_story_screan.dart';


class MyStatusTile extends StatelessWidget {
  final bool hasMyStatus;
  final StatusEntity? myStatus;
  final double subtitleFontSize;

  const MyStatusTile({
    Key? key,
 required this.hasMyStatus, this.myStatus, required this.subtitleFontSize,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: hasMyStatus
          ? ClipOval(
        child: CachedNetworkImage(
          imageUrl: myStatus!.photoUrls.last,
          width: 60,
          height: 60,
          fit: BoxFit.cover,
        ),
      )
          : const CircleAvatar(
        radius: 30,
        backgroundColor: Color(0xFFE0E0E0),
        child: Icon(Icons.person, size: 30,color: Colors.white,),
      ),


      title: const Text(
        "My Status",
        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),

      subtitle: Text(
        hasMyStatus ? "View your status" : "Tap to add status update",
        style: TextStyle(fontSize: subtitleFontSize),
      ),

      onTap: () {
        if (hasMyStatus && myStatus != null) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => StatusStoryScrean(
                statusData: myStatus!,
                isMyStatus: true,
              ),
            ),
          );
        } else {
        }
      },
    );
  }
}
