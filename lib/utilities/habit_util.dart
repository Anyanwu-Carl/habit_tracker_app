// GIVEN A HABIT LIST OF COMPLETION DAYS
// IS THE HABIT COMPLETED TODAY
import 'package:habit_tracker_app/models/habit.dart';

bool isHabitCompletedToday(List<DateTime> completedDays) {
  final today = DateTime.now();
  return completedDays.any(
    (date) =>
        date.year == today.year &&
        date.month == today.month &&
        date.day == today.day,
  );
}

// PREPARE HEAT MAP DATASET
Map<DateTime, int> prepHeatMapDataset(List<Habit> habits) {
  Map<DateTime, int> dataset = {};

  for (var habit in habits) {
    for (var date in habit.completedDays) {
      // NORMALIZE DATE TO AVOID TIME MISMATCH
      final normalizedDate = DateTime(date.year, date.month, date.day);

      // IF THE DATE ALREADY EXIST IN THE DATASET, INCREMENT ITS COUNT
      if (dataset.containsKey(normalizedDate)) {
        dataset[normalizedDate] = dataset[normalizedDate]! + 1;
      } else {
        // INITIALIZE IT WITH A COUNT OF 1
        dataset[normalizedDate] = 1;
      }
    }
  }
  return dataset;
}
