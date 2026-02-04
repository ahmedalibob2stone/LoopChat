    import 'dart:io';
    import 'package:cloud_firestore/cloud_firestore.dart';
    import 'package:firebase_auth/firebase_auth.dart';
    import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:phone_numbers_parser/phone_numbers_parser.dart';
    import 'package:uuid/uuid.dart';
    import '../../../../core/services/firebase_storage_repository.dart';
import '../../../contact/data/normalizephone/normalize_phone.dart';
import '../../../user/data/user_model/user_model.dart';
    import 'package:flutter_riverpod/flutter_riverpod.dart';
    import '../model/status/status_model.dart';

    class StatusRemoteDataSource {
      final FirebaseFirestore fire;
      final FirebaseAuth auth;
      final Ref ref;
      final FirebaseStorageRepository storageRepo;

      StatusRemoteDataSource({
        required this.fire,
        required this.auth,
        required this.ref,
        required this.storageRepo
      });

      Future<void> uploadStatus({
        required String username,
        required String profilePic,
        required String phoneNumber,
        required File statusImage,
        required String statusMessage,
        required Map<String, List<String>> seenBy,
        required String uid,

      }) async {


        var statusesSnapshot = await fire
            .collection('status')
            .where('uid', isEqualTo: uid)
            .get();

        String statusId;
        List<String> statusImageUrls;
        List<String> messages;

        if (statusesSnapshot.docs.isNotEmpty) {
          statusId = statusesSnapshot.docs[0].id;
          var status = StatusModel.fromMap(statusesSnapshot.docs[0].data());
          statusImageUrls = status.photoUrls;
          messages = status.messages;
        } else {
          statusId = const Uuid().v1();
          statusImageUrls = [];
          messages = [];
        }

        String imageUrl = await _uploadImage(statusId, uid, statusImage);

        statusImageUrls.add(imageUrl);
        messages.add(statusMessage);

        List<String> uidWhoCanSee = await _getUidWhoCanSee();

        await _saveStatus(
          uid: uid,
          username: username,
          phoneNumber: phoneNumber,
          profilePic: profilePic,
          statusId: statusId,
          statusImageUrls: statusImageUrls,
          messages: messages,
          uidWhoCanSee: uidWhoCanSee,
          seenBy: {},

        );
      }


      Future<String> _uploadImage(String statusId, String uid, File statusImage) async {
        return await storageRepo.storeFiletofirstorage('/status/$uid/$statusId', statusImage);
      }

      Future<List<String>> _getUidWhoCanSee() async {
        List<Contact> contacts = [];
        List<String> uidWhoCanSee = [];
        final currentUserUid = auth.currentUser!.uid;

        if (await FlutterContacts.requestPermission()) {
          contacts = await FlutterContacts.getContacts(withProperties: true);
        }

        for (var contact in contacts) {
          if (contact.phones.isNotEmpty) {
            final normalizedContact = normalizePhone(
              contact.phones[0].number,
              defaultCountry: IsoCode.YE,
            );

            var userDataFirebase = await fire
                .collection('users')
                .where('phoneNumber', isEqualTo: normalizedContact)
                .get();

            if (userDataFirebase.docs.isNotEmpty) {
              var firebaseContact = UserModel.fromMap(userDataFirebase.docs[0].data());
              uidWhoCanSee.add(firebaseContact.uid);
            }
          }
        }

        uidWhoCanSee.add(currentUserUid);

        return uidWhoCanSee.toSet().toList();
      }

      Future<List<String>> getStatusImageUrls(String uid, String imageUrl) async {
        List<String> statusImageUrls = [];
        var statusesSnapshot = await fire
            .collection('status')
            .where('uid', isEqualTo: uid)
            .get();

        if (statusesSnapshot.docs.isNotEmpty) {
          StatusModel status = StatusModel.fromMap(statusesSnapshot.docs[0].data());
          statusImageUrls = status.photoUrls;
          statusImageUrls.add(imageUrl);
          await fire.collection('status').doc(statusesSnapshot.docs[0].id).update({
            'photoUrl': statusImageUrls,
          });
        } else {
          statusImageUrls = [imageUrl];
        }
        return statusImageUrls;
      }

      Future<void> _saveStatus({
        required String uid,
        required String username,
        required String phoneNumber,
        required String profilePic,
        required String statusId,
        required List<String> statusImageUrls,
        required List<String> messages,
        required List<String> uidWhoCanSee,
        required Map<String, List<String>> seenBy,



      }) async {
        StatusModel status = StatusModel(
          uid: uid,
          username: username,
          phoneNumber: phoneNumber,
          photoUrls: statusImageUrls,
          createdAt: DateTime.now(),

          profilePic: profilePic,
          statusId: statusId,
          messages: messages,
          whoCanSee: uidWhoCanSee, seenBy: seenBy,
        );

        await fire.collection('status').doc(statusId).set(
          status.toMap(),
          SetOptions(merge: true),
        );
      }

      Stream<List<StatusModel>> getStatusStream() async* {
        try {
          List<Contact> contacts = [];
          if (await FlutterContacts.requestPermission()) {
            contacts = await FlutterContacts.getContacts(withProperties: true);
          } else {
            throw Exception('Contact permission denied');
          }

          List<String> phoneNumbers = contacts
              .where((contact) => contact.phones.isNotEmpty)
              .map((contact) => normalizePhone(
            contact.phones[0].number,
            defaultCountry: IsoCode.YE,
          ))
              .toList();

          final currentUserPhone = auth.currentUser?.phoneNumber;
          if (currentUserPhone == null) throw Exception('User not authenticated');
          phoneNumbers.add(normalizePhone(currentUserPhone, defaultCountry: IsoCode.YE));

          while (true) {
            List<StatusModel> statusData = [];

            for (int i = 0; i < phoneNumbers.length; i += 30) {
              var batch = phoneNumbers.sublist(
                i,
                i + 30 > phoneNumbers.length ? phoneNumbers.length : i + 30,
              );

              var statusSnapshot = await fire
                  .collection('status')
                  .where('phoneNumber', whereIn: batch)
                  .get();

              final now = DateTime.now();

              for (var tempData in statusSnapshot.docs) {
                Map<String, dynamic> map = tempData.data();

                DateTime createdAt;
                if (map['createdAt'] is int) {
                  createdAt = DateTime.fromMillisecondsSinceEpoch(map['createdAt']);
                } else if (map['createdAt'] is Timestamp) {
                  createdAt = (map['createdAt'] as Timestamp).toDate();
                } else {
                  continue;
                }

                StatusModel tempStatus = StatusModel.fromMap(map);

                if (createdAt.add(const Duration(hours: 24)).isBefore(now)) {
                  await fire.collection('status').doc(tempData.id).delete();
                  continue;
                }

                if (tempStatus.whoCanSee.contains(auth.currentUser!.uid)) {
                  statusData.add(tempStatus);
                }
              }
            }

            yield statusData;
            await Future.delayed(const Duration(seconds: 5));
          }
        } catch (e) {
          throw Exception('Failed to fetch status: $e');
        }
      }


      Future<bool> deleteStatusPhoto(String statusId, int index, List<String> photoUrls) async {
        try {


          final updatedPhotos = List<String>.from(photoUrls);

          updatedPhotos.removeAt(index);

          if (updatedPhotos.isEmpty) {
            await FirebaseFirestore.instance.collection('status').doc(statusId).delete();
          } else {
            await FirebaseFirestore.instance.collection('status').doc(statusId).update({
              'PhotoUrl': updatedPhotos,
            });
          }

          return true;
        } catch (e) {
          print('Error deleting photo from status: $e');
          return false;
        }
      }
      Future<void> markStatusAsSeen({
        required String statusId,
        required List<String> imageUrls,
        required String currentUserUid,
      }) async {
        final docRef = fire.collection('status').doc(statusId);

        for (var imageUrl in imageUrls) {
          await docRef.set({
            'seenBy': {
              imageUrl: FieldValue.arrayUnion([currentUserUid])
            }
          }, SetOptions(merge: true));
        }
      }



    }
