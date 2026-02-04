import 'package:phone_numbers_parser/phone_numbers_parser.dart';

import '../../../user/domain/entities/user_entity.dart';
import '../constants/country_iso_map.dart';
import '../repositories/contact_repository.dart';

class GetAllContactsUseCase {
  final IContactRepository repository;

  GetAllContactsUseCase(this.repository);

  Future<Map<String, List<UserEntity>>> call({
    required String currentUserPhone,
    required String currentUserCountry,
  }) async {
    CountryIsoMap countryIso=CountryIsoMap();
      final isoCode = countryIso.countryIsoMap[currentUserCountry] ?? IsoCode.YE;

    return await repository.getAllContacts(
      currentUserPhone: currentUserPhone,
      currentUserCountry: currentUserCountry, isoCode: isoCode,
    );
  }
}
