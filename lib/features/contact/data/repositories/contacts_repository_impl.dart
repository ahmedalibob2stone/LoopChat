import 'package:phone_numbers_parser/phone_numbers_parser.dart';
import '../../../user/domain/entities/user_entity.dart';
import '../../domain/repositories/contact_repository.dart';
import '../datasources/contacts_remote_datasorce.dart';

class ContactRepositoryImpl implements IContactRepository {
  final ContactsRemoteDatasorce dataSource;

  ContactRepositoryImpl(this.dataSource);

  @override
  Future<Map<String, List<UserEntity>>> getAllContacts({
    required String currentUserPhone,
    required String currentUserCountry,
    required IsoCode isoCode,

  }) async {
    final rawData = await dataSource.getAllContacts(
      currentUserPhone: currentUserPhone,
      currentUserCountry: currentUserCountry, isoCode:isoCode,
    );
    final appContacts = rawData['appContacts']!
        .map((u) => u.toEntity())
        .toList();
    final nonAppContacts = rawData['nonAppContacts']!
        .map((u) => u.toEntity())
        .toList();

    return {
      'appContacts': appContacts,
      'nonAppContacts': nonAppContacts,
    };
  }

  @override
  Future<List<UserEntity>> getAppContacts({
    required String currentUserCountry, required String currentUserPhone,
    required IsoCode isoCode,

  }) async {
    final result = await dataSource.getAppContacts(
      currentUserCountry: currentUserCountry, currentUserPhone: currentUserPhone, isoCode: isoCode,
    );

    final appContacts = result.map((user) => user.toEntity()).toList();

    return appContacts;
  }
}
