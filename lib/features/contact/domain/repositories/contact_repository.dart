import 'package:phone_numbers_parser/phone_numbers_parser.dart';

import '../../../user/domain/entities/user_entity.dart';

abstract class IContactRepository {
  Future<Map<String, List<UserEntity>>> getAllContacts({
    required String currentUserPhone,
    required String currentUserCountry,
    required IsoCode isoCode,

  });
  Future<List<UserEntity>> getAppContacts({
    required String currentUserCountry,
    required String  currentUserPhone,
    required IsoCode isoCode,

  });
}
