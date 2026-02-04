import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:loopchat/features/status/presentation/screan/information%20list/widgets/friends_status_tile.dart';
import 'package:loopchat/features/status/presentation/screan/information%20list/widgets/my_status_titel.dart';

import '../../../../../core/utilities/Date/format_date.dart';
import '../../provider/viewmodel/information list/get_status_viewmodel_provider.dart';



class StatusListScreen extends ConsumerWidget {
  const StatusListScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final FormatDateTime format = FormatDateTime();
    final statusState = ref.watch(getStatusesViewModelProvider);
    final screenWidth = MediaQuery.of(context).size.width;

    final double titleFontSize = screenWidth * 0.04;
    final double subtitleFontSize = screenWidth * 0.03;

    if (statusState.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (statusState.error != null) {
      return Center(child: Text('Error: ${statusState.error}'));
    }

    final myStatuses = statusState.myStatuses;
    final friendsStatuses = statusState.friendsStatuses;

    return ListView(
      children: [
        MyStatusTile(
          hasMyStatus: statusState.hasMyStatus,
          myStatus: myStatuses.isNotEmpty ? myStatuses.first : null,
          subtitleFontSize: subtitleFontSize,
        ),

        const Divider(thickness: 1),

        const Padding(
          padding: EdgeInsets.all(8.0),
          child: Text(
            "Recent Updates",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
          ),
        ),

        ...friendsStatuses.map(
              (status) => FriendStatusTile(

            statusData: status,
            seenStatusList: statusState.seenStatusMap[status.uid]!,
            titleFontSize: titleFontSize,
            subtitleFontSize: subtitleFontSize, format:format
          ),
        ),
      ],
    );
  }
}

