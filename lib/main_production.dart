import 'package:genui_playing/app/app.dart';
import 'package:genui_playing/bootstrap.dart';

Future<void> main() async {
  await bootstrap(() => const App());
}
