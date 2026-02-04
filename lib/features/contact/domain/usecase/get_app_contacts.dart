import 'package:phone_numbers_parser/phone_numbers_parser.dart';

import '../../../user/domain/entities/user_entity.dart';
import '../constants/country_iso_map.dart';
import '../repositories/contact_repository.dart';
import '../../../user/domain/entities/user_entity.dart';
import '../repositories/contact_repository.dart';

class GetAppContactsUseCase {
  final IContactRepository repository;
  final String currentUserCountry;
  final String currentUserPhone;

  GetAppContactsUseCase({
    required this.repository,
    required this.currentUserCountry,
    required this.currentUserPhone,
  });

  Future<List<UserEntity>> call() async {
    CountryIsoMap countryIso=CountryIsoMap();
    final isoCode = countryIso.countryIsoMap[currentUserCountry] ?? IsoCode.YE;

    final contacts = await repository.getAppContacts(
      currentUserCountry: currentUserCountry,
      currentUserPhone: currentUserPhone, isoCode: isoCode,
    );
    return contacts;
  }
}

