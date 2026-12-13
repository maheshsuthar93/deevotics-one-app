/// Product identity shared by company and platform screens.
abstract final class AppBrand {
  static const brand = 'Deevotics';
  static const company = '$brand Technologies';
  static const product = '$brand One';
  static const tagline = 'Optimize. Produce. Deliver.';
  static const companyTagline = 'Technology that evolves with you.';
  static const endorsement = 'By $company';
  static const website = 'https://deevotics.com';
  static const about = '$product • $endorsement\n$website';
  static String get copyright => '© ${DateTime.now().year} $company';
}
