import 'package:flutter/material.dart';
import 'package:habit_tracker_app/components/my_drawer.dart';
import 'package:habit_tracker_app/components/my_habit_tile.dart';
import 'package:habit_tracker_app/components/my_heat_map.dart';
import 'package:habit_tracker_app/database/habit_database.dart';
import 'package:habit_tracker_app/models/habit.dart';
import 'package:habit_tracker_app/utilities/habit_util.dart';
import 'package:provider/provider.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    // READ EXISTING HABITS ON APP START UP
    Provider.of<HabitDatabase>(context, listen: false).readHabits();

    super.initState();
  }

  // TEXT CONTROLLER
  final TextEditingController textController = TextEditingController();

  // CREATE NEW HABIT
  void createNewHabit() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        content: TextField(
          controller: textController,
          decoration: InputDecoration(hint: Text("Create a new habit")),
        ),
        actions: [
          // SAVE BUTTON
          MaterialButton(
            onPressed: () {
              // GET THE NEW HABIT NAME
              String newHabitName = textController.text;

              // SAVE TO DB
              context.read<HabitDatabase>().addHabit(newHabitName);

              // POP BOX
              Navigator.pop(context);

              // CLEAR CONTROLLER
              textController.clear();
            },
            child: Text("Save"),
          ),

          // CANCEL BUTTON
          MaterialButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Cancel"),
          ),
        ],
      ),
    );
  }

  // CHECK HABIT ON AND OFF
  void checkHabitOnOff(bool? value, Habit habit) {
    // UPDATE HABIT COMPLETED STATUS
    if (value != null) {
      context.read<HabitDatabase>().updateHabitCompletion(habit.id, value);
    }
  }

  // EDIT HABIT BOX
  void editHabitBox(Habit habit) {
    // SET THE CONTROLLER"S TEXT TO THE HABIT CURRENT NAME
    textController.text = habit.name;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        content: TextField(controller: textController),
        actions: [
          // SAVE BUTTON
          MaterialButton(
            onPressed: () {
              // GET THE NEW HABIT NAME
              String newHabitName = textController.text;

              // SAVE TO DB
              context.read<HabitDatabase>().updateHabitName(
                habit.id,
                newHabitName,
              );

              // POP BOX
              Navigator.pop(context);

              // CLEAR CONTROLLER
              textController.clear();
            },
            child: Text("Save"),
          ),

          // CANCEL BUTTON
          MaterialButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Cancel"),
          ),
        ],
      ),
    );
  }

  // EDIT DELETE BOX
  void deleteHabitBox(Habit habit) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        content: Text("Are you sure you want to delete?"),
        actions: [
          // DELETE BUTTON
          MaterialButton(
            onPressed: () {
              // SAVE TO DB
              context.read<HabitDatabase>().deleteHabit(habit.id);

              // POP BOX
              Navigator.pop(context);
            },
            child: Text("Delete"),
          ),

          // CANCEL BUTTON
          MaterialButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Cancel"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("HABIT TRACKER"), centerTitle: true),
      drawer: MyDrawer(),
      floatingActionButton: FloatingActionButton(
        onPressed: createNewHabit,
        backgroundColor: Theme.of(context).colorScheme.tertiary,
        child: Icon(
          Icons.add,
          color: Theme.of(context).colorScheme.inversePrimary,
        ),
      ),
      body: ListView(
        children: [
          // HEATMAP
          _buildHeatMap(),

          // HABITLIST
          _buildHabitList(),
        ],
      ),
    );
  }

  // BUILD HEAT MAP
  Widget _buildHeatMap() {
    // HABIT DATABASE
    final habitDatabase = context.watch<HabitDatabase>();

    // CURRENT HABITS
    List<Habit> currentHabits = habitDatabase.currentHabits;

    // RETURN HEAT MAP UI
    return FutureBuilder<DateTime?>(
      future: habitDatabase.getFirstLaunchDate(),
      builder: (context, snapshot) {
        // ONCE THE DATA IS AVAILABLE --> BUILD HEATMAP
        if (snapshot.hasData) {
          return MyHeatMap(
            startDate: snapshot.data!,
            datasets: prepHeatMapDataset(currentHabits),
          );
        }
        // HANDLE CASE WHERE NO DATA IS RETURNED
        else {
          return Container();
        }
      },
    );
  }

  // BUILD HABIT LIST
  Widget _buildHabitList() {
    // HABIT DB
    final habitDatabase = context.watch<HabitDatabase>();

    // CURRENT HABIT
    List<Habit> currentHabits = habitDatabase.currentHabits;

    // RETURN LIST OF HABITS UI
    return ListView.builder(
      itemCount: currentHabits.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemBuilder: (context, index) {
        // GET EACH INDIVIDUAL HABIT
        final habit = currentHabits[index];

        // CHECK IF THE HABIT IS COMPLETED TODAY
        bool isCompletedToday = isHabitCompletedToday(habit.completedDays);

        // RETURN HABIT TILE UI
        return MyHabitTile(
          text: habit.name,
          isCompleted: isCompletedToday,
          onChanged: (value) => checkHabitOnOff(value, habit),
          editHabit: (context) => editHabitBox(habit),
          deleteHabit: (context) => deleteHabitBox(habit),
        );
      },
    );
  }
}
