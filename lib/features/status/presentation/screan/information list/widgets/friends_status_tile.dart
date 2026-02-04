import 'package:flutter/material.dart';
import '../../../../../../core/utilities/Date/format_date.dart';
import '../../../../domain/entities/status_entity.dart';
import '../../../widgets/status_ring.dart';
import '../../story/status_story_screan.dart';


class FriendStatusTile extends StatelessWidget {
  final StatusEntity statusData;
  final List<bool> seenStatusList;
  final double titleFontSize;
  final double subtitleFontSize;
  final FormatDateTime format;
  const FriendStatusTile({
    Key? key,
    required this.statusData,
    required this.seenStatusList,
    required this.titleFontSize,
    required this.subtitleFontSize,
    required this.format,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => StatusStoryScrean(
                  statusData: statusData,
                  isMyStatus: false,
                ),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: ListTile(
              leading: StatusRing(
                imageUrl: statusData.photoUrls.isNotEmpty
                    ? statusData.photoUrls.last
                    : statusData.profilePic,
                totalStories: statusData.photoUrls.length,
                seenStatusList: seenStatusList,
                size: 60,
              ),

              title: Text(
                statusData.username,
                style: TextStyle(fontSize: titleFontSize, color: Colors.black),
              ),

              subtitle: Text(
                format.formatTime(statusData.createdAt),
                style: TextStyle(fontSize: subtitleFontSize),
              ),

            ),
          ),
        ),
        const Divider(),
      ],
    );
  }


}
