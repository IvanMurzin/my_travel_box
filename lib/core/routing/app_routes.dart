abstract final class AppRoutes {
  static const String root = '/';
  static const String bootstrap = '/bootstrap';
  static const String login = '/auth/login';
  static const String signup = '/auth/signup';
  static const String trips = '/trips';
  static const String trip = '/trips/:tripId';
  static const String tripSettings = '/trips/:tripId/settings';
  static const String tripInvite = '/trips/:tripId/invite';
  static const String current = '/current';
  static const String profile = '/profile';
  static const String designSystem = '/ds';

  static const String rootName = 'root';
  static const String bootstrapName = 'bootstrap';
  static const String loginName = 'login';
  static const String signupName = 'signup';
  static const String tripsName = 'trips';
  static const String tripName = 'trip';
  static const String tripSettingsName = 'trip_settings';
  static const String tripInviteName = 'trip_invite';
  static const String currentName = 'current';
  static const String profileName = 'profile';
  static const String designSystemName = 'design_system';

  static String tripPath(String tripId) => '/trips/$tripId';

  static String tripSettingsPath(String tripId) => '/trips/$tripId/settings';

  static String tripInvitePath(String tripId) => '/trips/$tripId/invite';
}
