import 'package:flutter/material.dart';
import 'package:habit_tracker_app/models/app_settings.dart';
import 'package:habit_tracker_app/models/habit.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';

class HabitDatabase extends ChangeNotifier {
  static late Isar isar;

  /*

  SETUP

  */

  // INITIALIZE DATABASE
  static Future<void> initialize() async {
    final dir = await getApplicationDocumentsDirectory();
    isar = await Isar.open([
      HabitSchema,
      AppSettingsSchema,
    ], directory: dir.path);
  }

  // SAVE FIRST DATE FOR APP START UP FOR HEAT MAP
  Future<void> saveFirstLaunchDate() async {
    final existingSettings = await isar.appSettings.where().findFirst();
    if (existingSettings == null) {
      final settings = AppSettings()..firstLaunchDate = DateTime.now();
      await isar.writeTxn(() => isar.appSettings.put(settings));
    }
  }

  // GET FIRST DATE FOR APP START UP FOR HEAT MAP
  Future<DateTime?> getFirstLaunchDate() async {
    final settings = await isar.appSettings.where().findFirst();
    return settings?.firstLaunchDate;
  }

  /*

  CRUD OPERATIONS

  */

  // LIST OF HABITS
  final List<Habit> currentHabits = [];

  // CREATE -- ADD A NEW HABIT
  Future<void> addHabit(String habitName) async {
    // CREATE A NEW HABIT
    final newHabit = Habit()..name = habitName;

    // SAVE TO DB
    await isar.writeTxn(() => isar.habits.put(newHabit));

    // RE-READ FROM DB
    readHabits();
  }

  // READ -- READ SAVED HABITS FROM DATABASE
  Future<void> readHabits() async {
    // FETCH ALL HABITS FROM DB
    List<Habit> fetchedHabits = await isar.habits.where().findAll();

    // GIVE TO CURRENT HABITS
    currentHabits.clear();
    currentHabits.addAll(fetchedHabits);

    // UPDATE UI
    notifyListeners();
  }

  // UPDATE -- CHECK HABIT ON AND OFF
  Future<void> updateHabitCompletion(int id, bool isCompleted) async {
    // FIND THE SPECIFIC HABIT
    final habit = await isar.habits.get(id);

    // UPDATE COMPLETION STATUS
    if (habit != null) {
      await isar.writeTxn(() async {
        // IF HABIT IS COMPLETED --> ADD THE CURRENT DATE TO THE COMPLETED_DAYS LIST
        if (isCompleted && !habit.completedDays.contains(DateTime.now())) {
          // TODAY
          final today = DateTime.now();

          // ADD CURRENT DATE IF IT"S NOT ALREADY ON THE LIST
          habit.completedDays.add(DateTime(today.year, today.month, today.day));
        }
        // IF HABIT IS NOT COMPLETED, REMOVE THE CURRENT DATE FROM THE LIST
        else {
          // REMOVE THE CURRENT DATE IF THE HABIT IS MARKED AS NOT COMPLETED
          habit.completedDays.removeWhere(
            (date) =>
                date.year == DateTime.now().year &&
                date.month == DateTime.now().month &&
                date.day == DateTime.now().day,
          );
        }
        // SAVE THE UPDATED HABITS BACK TO DB
        await isar.habits.put(habit);
      });
    }
    // RE_READ FROM DB
    readHabits();
  }

  // UPDATE -- EDIT HABIT NAME
  Future<void> updateHabitName(int id, String newName) async {
    // FIND THE SPECIFIC HABIT
    final habit = await isar.habits.get(id);

    // UPDATE HABIT NAME
    if (habit != null) {
      // UPDATE NAME
      await isar.writeTxn(() async {
        habit.name = newName;
        // SAVE UPDATED HABIT BACK TO DB
        await isar.habits.put(habit);
      });
    }

    // RE-READ DB
    readHabits();
  }

  // DELETE -- DELETE HABIT
  Future<void> deleteHabit(int id) async {
    // PERFORM THE DELETE
    await isar.writeTxn(() async {
      await isar.habits.delete(id);
    });
    // RE-READ DB
    readHabits();
  }
}
