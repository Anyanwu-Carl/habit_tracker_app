import 'package:isar/isar.dart';

// RUN CMD TO GENERATE FILE: dart run build_runner build
part 'habit.g.dart';

@Collection()
class Habit {
  // HABIT ID
  Id id = Isar.autoIncrement;

  // HABIT NAME
  late String name;

  // COMPLETED DAYS
  List<DateTime> completedDays = [
    // DATETIME(YEAR MONTH DATE)
  ];
}
