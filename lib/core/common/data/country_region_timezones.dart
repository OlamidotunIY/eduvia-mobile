/// Maps ISO 3166-1 alpha-2 country codes (and subdivisions for multi-timezone
/// countries) to IANA timezone identifiers so picking Country + State can
/// derive the user's timezone automatically.
class CountryTimezoneOption {
  const CountryTimezoneOption({
    required this.defaultTimezone,
    this.states = const {},
  });

  final String defaultTimezone;
  final Map<String, String> states;
}

const Map<String, CountryTimezoneOption> kCountryRegionTimezones = {
  'NG': CountryTimezoneOption(defaultTimezone: 'Africa/Lagos'),
  'GH': CountryTimezoneOption(defaultTimezone: 'Africa/Accra'),
  'KE': CountryTimezoneOption(defaultTimezone: 'Africa/Nairobi'),
  'ZA': CountryTimezoneOption(defaultTimezone: 'Africa/Johannesburg'),
  'EG': CountryTimezoneOption(defaultTimezone: 'Africa/Cairo'),
  'GB': CountryTimezoneOption(defaultTimezone: 'Europe/London'),
  'IE': CountryTimezoneOption(defaultTimezone: 'Europe/Dublin'),
  'FR': CountryTimezoneOption(defaultTimezone: 'Europe/Paris'),
  'DE': CountryTimezoneOption(defaultTimezone: 'Europe/Berlin'),
  'ES': CountryTimezoneOption(defaultTimezone: 'Europe/Madrid'),
  'IT': CountryTimezoneOption(defaultTimezone: 'Europe/Rome'),
  'NL': CountryTimezoneOption(defaultTimezone: 'Europe/Amsterdam'),
  'AE': CountryTimezoneOption(defaultTimezone: 'Asia/Dubai'),
  'SA': CountryTimezoneOption(defaultTimezone: 'Asia/Riyadh'),
  'IN': CountryTimezoneOption(defaultTimezone: 'Asia/Kolkata'),
  'PK': CountryTimezoneOption(defaultTimezone: 'Asia/Karachi'),
  'SG': CountryTimezoneOption(defaultTimezone: 'Asia/Singapore'),
  'JP': CountryTimezoneOption(defaultTimezone: 'Asia/Tokyo'),
  'CN': CountryTimezoneOption(defaultTimezone: 'Asia/Shanghai'),
  'NZ': CountryTimezoneOption(defaultTimezone: 'Pacific/Auckland'),
  'US': CountryTimezoneOption(
    defaultTimezone: 'America/New_York',
    states: {
      'New York (Eastern)': 'America/New_York',
      'Florida (Eastern)': 'America/New_York',
      'Georgia (Eastern)': 'America/New_York',
      'Massachusetts (Eastern)': 'America/New_York',
      'Texas (Central)': 'America/Chicago',
      'Illinois (Central)': 'America/Chicago',
      'Colorado (Mountain)': 'America/Denver',
      'Arizona (Mountain)': 'America/Phoenix',
      'California (Pacific)': 'America/Los_Angeles',
      'Washington (Pacific)': 'America/Los_Angeles',
      'Alaska': 'America/Anchorage',
      'Hawaii': 'Pacific/Honolulu',
    },
  ),
  'CA': CountryTimezoneOption(
    defaultTimezone: 'America/Toronto',
    states: {
      'Ontario (Eastern)': 'America/Toronto',
      'Quebec (Eastern)': 'America/Toronto',
      'British Columbia (Pacific)': 'America/Vancouver',
      'Alberta (Mountain)': 'America/Edmonton',
      'Manitoba (Central)': 'America/Winnipeg',
      'Nova Scotia (Atlantic)': 'America/Halifax',
    },
  ),
  'AU': CountryTimezoneOption(
    defaultTimezone: 'Australia/Sydney',
    states: {
      'New South Wales (Sydney)': 'Australia/Sydney',
      'Victoria (Melbourne)': 'Australia/Melbourne',
      'Queensland (Brisbane)': 'Australia/Brisbane',
      'South Australia (Adelaide)': 'Australia/Adelaide',
      'Western Australia (Perth)': 'Australia/Perth',
    },
  ),
  'BR': CountryTimezoneOption(
    defaultTimezone: 'America/Sao_Paulo',
    states: {
      'São Paulo / Rio de Janeiro': 'America/Sao_Paulo',
      'Amazonas (Manaus)': 'America/Manaus',
    },
  ),
};

List<String> statesForCountry(String countryCode) {
  final entry = kCountryRegionTimezones[countryCode.toUpperCase()];
  if (entry == null) return const [];
  return entry.states.keys.toList(growable: false);
}

String resolveTimezoneForLocation(String countryCode, [String? stateName]) {
  final entry = kCountryRegionTimezones[countryCode.toUpperCase()];
  if (entry == null) return 'UTC';
  if (stateName != null && entry.states.containsKey(stateName)) {
    return entry.states[stateName]!;
  }
  return entry.defaultTimezone;
}

String? inferCountryForTimezone(String timezone) {
  for (final entry in kCountryRegionTimezones.entries) {
    if (entry.value.defaultTimezone == timezone ||
        entry.value.states.values.contains(timezone)) {
      return entry.key;
    }
  }
  return null;
}

String? inferStateForTimezone(String countryCode, String timezone) {
  final entry = kCountryRegionTimezones[countryCode.toUpperCase()];
  if (entry == null) return null;
  for (final state in entry.states.entries) {
    if (state.value == timezone) return state.key;
  }
  return null;
}
