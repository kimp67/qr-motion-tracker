part of 'app_pages.dart';

abstract class Routes {
  Routes._();
  static const HOME = _Paths.HOME;
  static const CAMERA = _Paths.CAMERA;
}

abstract class _Paths {
  _Paths._();
  static const HOME = '/home';
  static const CAMERA = '/camera';
}
