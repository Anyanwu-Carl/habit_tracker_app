import 'package:isar/isar.dart';

// RUN CMD TO GENERATE FILE: dart run build_runner build
part 'app_settings.g.dart';

@Collection()
class AppSettings {
  Id id = Isar.autoIncrement;
  DateTime? firstLaunchDate;
}
