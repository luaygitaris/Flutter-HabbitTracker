import 'package:habbit_tracker/models/habbit.dart';

bool isHabbitCompletedToday(List<DateTime> completedDays) {
  final today = DateTime.now();
  return completedDays.any(
    (date) =>
      date.year == today.year &&
      date.month == today.month &&
      date.day == today.day,
  );
}

Map<DateTime, int> prepHeatMapDataset(List<Habbit> habbits) {
  Map<DateTime, int> dataset = {};

  for (var habbit in habbits) {
    for (var date in habbit.completedDays) {
      final normalizedDate = DateTime(date.year, date.month, date.day);

      if (dataset.containsKey(normalizedDate)) {
        dataset[normalizedDate] = dataset[normalizedDate]! + 1; 
      } else {
        dataset[normalizedDate] = 1;
      }
    }
  }
  return dataset;
}