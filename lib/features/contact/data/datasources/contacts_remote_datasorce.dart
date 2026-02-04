import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import '../normalizephone/normalize_phone.dart';
import '../../../user/data/user_model/user_model.dart';
import 'package:phone_numbers_parser/phone_numbers_parser.dart';


class ContactsRemoteDatasorce {
  final FirebaseFirestore firestore;

  ContactsRemoteDatasorce({required this.firestore});

  Future<Map<String, List<UserModel>>> getAllContacts({
    required String currentUserPhone,
    required String currentUserCountry,
    required IsoCode isoCode,
  }) async {
    //  final isoCode = countryIsoMap[currentUserCountry] ?? IsoCode.YE;

    final normalizedCurrentUserPhone = normalizePhone(
      currentUserPhone,
      defaultCountry: isoCode,
    );

    List<UserModel> firebaseContacts = [];
    List<Contact> phoneContacts = [];

    final permissionGranted = await FlutterContacts.requestPermission();
    if (permissionGranted) {
      phoneContacts = await FlutterContacts.getContacts(withProperties: true);
    } else {
      phoneContacts = [];
    }

    try {
      var userCollection = await firestore.collection('users').get();
      for (var doc in userCollection.docs) {
        firebaseContacts.add(UserModel.fromMap(doc.data()));
      }
    } catch (e) {
      // إذا فشل الاتصال، نترك firebaseContacts فارغة
      firebaseContacts = [];
    }

    List<UserModel> appContacts = [];
    List<UserModel> nonAppContacts = [];

    for (var contact in phoneContacts) {
      if (contact.phones.isEmpty) continue;

      String phoneNumber = normalizePhone(
        contact.phones.first.number,
        defaultCountry: isoCode,
      );

      if (phoneNumber == normalizedCurrentUserPhone) continue;

      bool isAppUser = false;

      for (var firebaseContact in firebaseContacts) {
        final firebasePhone = normalizePhone(
          firebaseContact.phoneNumber,
          defaultCountry: isoCode,
        );

        if (firebasePhone == phoneNumber) {
          appContacts.add(firebaseContact);
          isAppUser = true;
          break;
        }
      }

      if (!isAppUser && phoneNumber.isNotEmpty) {
        nonAppContacts.add(UserModel(
          name: contact.displayName.isNotEmpty
              ? contact.displayName
              : phoneNumber,
          phoneNumber: phoneNumber,
          uid: '',
          profile: '',
          isOnline: false,
          groupId: [],
          statu: '',
          lastSeen: '',
          blockedUsers: [], isBlocked:false,
        ));
      }
    }

    // إزالة التكرار
    final uniqueAppContacts = {for (var c in appContacts) c.uid: c};
    final uniqueNonAppContacts = {for (var c in nonAppContacts) c.phoneNumber: c};

    return {
      'appContacts': uniqueAppContacts.values.toList(),
      'nonAppContacts': uniqueNonAppContacts.values.toList(),
    };
  }

  Future<List<UserModel>>
  getAppContacts({
    required String currentUserPhone,
    required String currentUserCountry,
    required IsoCode isoCode,

  }) async {

    final normalizedCurrentUserPhone = normalizePhone(
      currentUserPhone,
      defaultCountry: isoCode,
    );

    List<UserModel> firebaseContacts = [];
    List<Contact> phoneContacts = [];

    final permissionGranted = await FlutterContacts.requestPermission();
    if (permissionGranted) {
      phoneContacts = await FlutterContacts.getContacts(withProperties: true);
    } else {
      // إذا لم تُمنح الصلاحية، أظهر قائمة فارغة
      phoneContacts = [];
    }

    // جلب كل المستخدمين من Firestore
    try {
      var userCollection = await firestore.collection('users').get();
      for (var doc in userCollection.docs) {
        firebaseContacts.add(UserModel.fromMap(doc.data()));
      }
    } catch (e) {
      firebaseContacts = [];
    }

    List<UserModel> appContacts = [];

    for (var contact in phoneContacts) {
      if (contact.phones.isEmpty) continue;

      String phoneNumber = normalizePhone(
        contact.phones.first.number,
        defaultCountry: isoCode,
      );

      // استبعاد رقم المستخدم الحالي
      if (phoneNumber == normalizedCurrentUserPhone) continue;

      bool isAppUser = false; // ⚠️ هنا داخل loop phoneContacts، وليس خارجها

      for (var firebaseContact in firebaseContacts) {
        final firebasePhone = normalizePhone(
          firebaseContact.phoneNumber,
          defaultCountry: isoCode,
        );

        if (firebasePhone == normalizedCurrentUserPhone) continue;

        if (firebasePhone == phoneNumber) {
          appContacts.add(firebaseContact);
          isAppUser = true;
          break;
        }
      }
    }

    final uniqueAppContacts = {for (var c in appContacts) c.uid: c};


    log(" App contacts found: ${uniqueAppContacts.values.map((c) => c.name).toList()}");

    return uniqueAppContacts.values.toList();
  }

}



