import 'package:flutter/cupertino.dart';
import 'package:habbit_tracker/models/app_settings.dart';
import 'package:habbit_tracker/models/habbit.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';


class HabbitDatabase extends ChangeNotifier {
  static late Isar isar;

  static Future<void> initialize() async {
    final dir = await getApplicationDocumentsDirectory();
    isar = await Isar.open(
      [HabbitSchema, AppSettingsSchema],
      directory: dir.path,
    );
  }  

  Future<void> saveFirstLaunchDate() async {
    final existingSettings = await isar.appSettings.where().findFirst();
    if (existingSettings == null) {
      final settings = AppSettings()..firstLaunchDate = DateTime.now();
      await isar.writeTxn(() => isar.appSettings.put(settings));
    }
  }

  Future<DateTime?> getFirstlaunchDate() async {
    final settings = await isar.appSettings.where().findFirst();
    return settings?.firstLaunchDate;
  }

  // list of habbit
  final List<Habbit> currentHabbits = [];

  // create new habbit
  Future<void> addHabbit(String habbitName) async {
    // create new habbit
    final newHabbit = Habbit()..name = habbitName;

    // save to db
    await isar.writeTxn(() => isar.habbits.put(newHabbit));

    // reload from db
    readHabbits();
  }

  Future<void> readHabbits() async {
    // fetch all habbits from db
    List<Habbit> fetchedhabbits = await isar.habbits.where().findAll();

    // give to current habbits
    currentHabbits.clear();
    currentHabbits.addAll(fetchedhabbits);

    // update UI
    notifyListeners();
  }

  // Update
  Future<void> updateHabbitCompletion(int id, bool isCompleted) async {
    // find the specipic habbit
    final habbit = await isar.habbits.get(id);

    // update completion status
    if (habbit != null) {
      await isar.writeTxn(() async {
        if (isCompleted && !habbit.completedDays.contains(DateTime.now())) {
          final today = DateTime.now();

          habbit.completedDays.add(
            DateTime(
              today.year,
              today.month,
              today.day
            ),
          );
        }

        else {
          habbit.completedDays.removeWhere((date) => 
            date.year == DateTime.now().year &&
            date.month == DateTime.now().month &&
            date.day == DateTime.now().day,
          );
        }

        // save habbit is Not completed -> remove the current date from list
        await isar.habbits.put(habbit);
      });
    }
    // reload from db
    readHabbits();
  }

  // update - edit habbit name
  Future<void> updateHabbitName(int id, String newName) async {
    // find the specific habbit
    final habbit = await isar.habbits.get(id);

    // update habbit name
    if (habbit != null) {
      // update name
      await isar.writeTxn(() async {
        habbit.name = newName;
        // save update
        await isar.habbits.put(habbit);
      });
    }
    readHabbits();
  }


  // Delete habbit
  Future<void> deletehabbit(int id) async {
    // perfrom the delete
    await isar.writeTxn(() async {
      await isar.habbits.delete(id);
    });

    readHabbits();
  }

}