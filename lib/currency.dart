/// A country and its currency. The app shows the 3-letter currency code (e.g. AED, INR, USD) next to amounts.
class Country {
  final String name, iso, currency;
  const Country(this.name, this.iso, this.currency);

  /// Flag emoji built from the two-letter country code.
  String get flag => String.fromCharCodes(iso.codeUnits.map((c) => 0x1F1E6 + c - 0x41));
}

const defaultCountry = Country('United Arab Emirates', 'AE', 'AED');

const countries = <Country>[
  Country('United Arab Emirates', 'AE', 'AED'),
  Country('Saudi Arabia', 'SA', 'SAR'),
  Country('Qatar', 'QA', 'QAR'),
  Country('Kuwait', 'KW', 'KWD'),
  Country('Bahrain', 'BH', 'BHD'),
  Country('Oman', 'OM', 'OMR'),
  Country('India', 'IN', 'INR'),
  Country('Pakistan', 'PK', 'PKR'),
  Country('Bangladesh', 'BD', 'BDT'),
  Country('Sri Lanka', 'LK', 'LKR'),
  Country('Nepal', 'NP', 'NPR'),
  Country('Philippines', 'PH', 'PHP'),
  Country('Indonesia', 'ID', 'IDR'),
  Country('Malaysia', 'MY', 'MYR'),
  Country('Singapore', 'SG', 'SGD'),
  Country('Thailand', 'TH', 'THB'),
  Country('Vietnam', 'VN', 'VND'),
  Country('Japan', 'JP', 'JPY'),
  Country('China', 'CN', 'CNY'),
  Country('South Korea', 'KR', 'KRW'),
  Country('Hong Kong', 'HK', 'HKD'),
  Country('Australia', 'AU', 'AUD'),
  Country('New Zealand', 'NZ', 'NZD'),
  Country('United States', 'US', 'USD'),
  Country('Canada', 'CA', 'CAD'),
  Country('Mexico', 'MX', 'MXN'),
  Country('Brazil', 'BR', 'BRL'),
  Country('United Kingdom', 'GB', 'GBP'),
  Country('Germany', 'DE', 'EUR'),
  Country('France', 'FR', 'EUR'),
  Country('Italy', 'IT', 'EUR'),
  Country('Spain', 'ES', 'EUR'),
  Country('Netherlands', 'NL', 'EUR'),
  Country('Ireland', 'IE', 'EUR'),
  Country('Portugal', 'PT', 'EUR'),
  Country('Switzerland', 'CH', 'CHF'),
  Country('Sweden', 'SE', 'SEK'),
  Country('Norway', 'NO', 'NOK'),
  Country('Denmark', 'DK', 'DKK'),
  Country('Turkey', 'TR', 'TRY'),
  Country('Egypt', 'EG', 'EGP'),
  Country('Jordan', 'JO', 'JOD'),
  Country('Lebanon', 'LB', 'LBP'),
  Country('South Africa', 'ZA', 'ZAR'),
  Country('Nigeria', 'NG', 'NGN'),
  Country('Kenya', 'KE', 'KES'),
  Country('Morocco', 'MA', 'MAD'),
  Country('Russia', 'RU', 'RUB'),
];

Country countryByIso(String? iso) => countries.firstWhere((c) => c.iso == iso, orElse: () => defaultCountry);
