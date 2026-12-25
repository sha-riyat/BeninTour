class Routes {
  const Routes._();

  static const String welcome = '/welcome';
  static const String explore = '/explore';
  static const String map = '/map';
  static const String notebook = '/carnet';

  // Alias conservés pour compatibilité interne
  static const String favorites = notebook;
  static const String passport = notebook;

  static const String placeDetail = '/place/:id';
  static const String placeDetailName = 'place-detail';
  static const String about = '/about';
  static const String legal = '/legal';

  static String placeDetailPath(String id) => '/place/$id';
}
