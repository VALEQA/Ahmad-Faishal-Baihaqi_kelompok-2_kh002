// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Student Directory';

  @override
  String get userTab => 'Users';

  @override
  String get adminTab => 'Admins';

  @override
  String get detailTitle => 'User Details';

  @override
  String get adminDetailTitle => 'Admin Details';

  @override
  String get email => 'Email';

  @override
  String get city => 'City';

  @override
  String get language => 'Language';

  @override
  String get errorMessage => 'Failed to retrieve data';

  @override
  String get retry => 'Try Again';

  @override
  String get noData => 'No data available';

  @override
  String get idLabel => 'ID';

  @override
  String get nameLabel => 'Name';

  @override
  String get department => 'Department';

  @override
  String get deleteAdmin => 'Delete Admin';

  @override
  String get deleteConfirm =>
      'Are you sure you want to delete this admin data?';

  @override
  String get deleteSuccess => 'Admin data deleted successfully';

  @override
  String get deleteFailed => 'Failed to delete admin data';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';
}
