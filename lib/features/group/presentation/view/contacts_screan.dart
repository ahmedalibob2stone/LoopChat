import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/error/error_widget.dart';
import '../../../../core/widgets/loading/loading_widget.dart';
import '../../../contact/presentation/state/get_app_contacts_state.dart';
import '../../../user/domain/entities/user_entity.dart';
import '../../../user/presentation/provider/stream_provider/stream_providers.dart';
import '../../../contact/presentation/provider/vm/get_app_contacts_viewmodel_provider.dart';

class SelectContactsGroup extends ConsumerStatefulWidget {
  final void Function(int index, UserEntity user) onSelectUser;
  final Set<int> selectedIndices;
  final double titleFontSize;
  final double padding;
  final double avatarRadius;
  final double iconSize;
  const SelectContactsGroup({
    Key? key,
    required this.onSelectUser,
    required this.selectedIndices,
    required this.titleFontSize,
    required this.padding,
    required this.avatarRadius,
    required this.iconSize,
  }) : super(key: key);

  @override
  ConsumerState<SelectContactsGroup> createState() => _SelectContactsGroupState();
}

class _SelectContactsGroupState extends ConsumerState<SelectContactsGroup> {
  late Set<int> selectedIndicesLocal;
  bool selectAll = false;

  @override
  void initState() {
    super.initState();
    selectedIndicesLocal = Set<int>.from(widget.selectedIndices);

  }

  @override
  void dispose() {
    selectedIndicesLocal.clear();
    selectAll = false;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentUserAsync = ref.watch(currentUserStreamProvider);
    final contactsState = ref.watch(getAppContactsViewModelProvider);

    final screenWidth = MediaQuery.of(context).size.width;
    final double titleFontSize = screenWidth * 0.045;
    final double iconSize = screenWidth * 0.07;
    final double avatarRadius = screenWidth * 0.07;
    final double padding = screenWidth * 0.02;

    return currentUserAsync.when(
      data: (currentUser) {
        if (currentUser == null) {
          return const Center(child: Text("فشل تحميل المستخدم الحالي"));
        }

        switch (contactsState.status) {
          case ContactsStatus.loading:
            return const Loading();

          case ContactsStatus.error:
            return ErrorScreanWidget(
              error: contactsState.errorMessage ?? 'حدث خطأ أثناء تحميل البيانات',
            );

          case ContactsStatus.loaded:
            final appUsers = contactsState.contacts;
            if (appUsers.isEmpty) {
              return const Center(
                child: Text(
                  "لا توجد جهات اتصال تستخدم التطبيق",
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
              );
            }

            return SizedBox.expand(
              child: Column(
                crossAxisAlignment:CrossAxisAlignment.start,
                children: [


                  Expanded(
                    child: ListView.builder(
                      itemCount: appUsers.length,
                      itemBuilder: (context, index) {
                        final user = appUsers[index];
                        final isSelected = selectedIndicesLocal.contains(index);

                        return InkWell(
                          onTap: () {
                            setState(() {
                              if (selectedIndicesLocal.contains(index)) {
                                selectedIndicesLocal.remove(index);
                              } else {
                                selectedIndicesLocal.add(index);
                              }
                              selectAll = selectedIndicesLocal.length == appUsers.length;
                            });
                            widget.onSelectUser(index, user);
                          },
                          child: Padding(
                            padding: EdgeInsets.only(bottom: padding),
                            child: ListTile(
                              title: Text(
                                user.name,
                                style: TextStyle(fontSize: titleFontSize),
                              ),
                              leading: CircleAvatar(
                                backgroundColor: isSelected
                                    ? Colors.grey[400]
                                    : const Color(0xFFE0E0E0),
                                radius: avatarRadius,
                                backgroundImage: user.profile.isNotEmpty
                                    ? CachedNetworkImageProvider(user.profile)
                                    : null,
                                child: user.profile.isEmpty
                                    ? Icon(
                                  Icons.person,
                                  color: Colors.white,
                                  size: iconSize,
                                )
                                    : null,
                              ),

                              trailing: isSelected
                                  ? const Icon(Icons.check_circle, color: Colors.green)
                                  : const Icon(Icons.radio_button_unchecked),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );

          default:
            return const Loading();
        }
      },
      error: (err, stack) => ErrorScreanWidget(error: err.toString()),
      loading: () => const Loading(),
    );
  }
}
