import 'dart:io';

import 'package:riverpod/riverpod.dart';

import 'package:firebase_storage/firebase_storage.dart';

import 'firebase_storage_repository.dart';
final FirebaseStorageRepositoryProvider=Provider((ref) =>
    FirebaseStorageRepository(firebasestorage: FirebaseStorage.instance)
);
