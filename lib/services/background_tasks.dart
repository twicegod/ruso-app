import 'package:flutter/widgets.dart';
import 'package:workmanager/workmanager.dart';

import 'notification_service.dart';
import 'random_review.dart';
import 'ruso_repository.dart';

const String reviewTaskName = 'ruso-review-task';
const String reviewTaskUniqueName = 'ruso-review-unique';

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((taskName, inputData) async {
    WidgetsFlutterBinding.ensureInitialized();
    await RusoRepository.instance.init();
    final data = RusoRepository.instance.dataNotifier.value;
    if (data != null) {
      final message = pickRandomReviewMessage(data);
      await NotificationService.instance.showReview(message);
    }
    return true;
  });
}

Future<void> initializeBackgroundTasks() {
  return Workmanager().initialize(callbackDispatcher);
}

Future<void> schedulePeriodicReview(Duration interval) async {
  await Workmanager().cancelByUniqueName(reviewTaskUniqueName);
  await Workmanager().registerPeriodicTask(
    reviewTaskUniqueName,
    reviewTaskName,
    frequency: interval,
    existingWorkPolicy: ExistingPeriodicWorkPolicy.replace,
  );
}

Future<void> cancelPeriodicReview() {
  return Workmanager().cancelByUniqueName(reviewTaskUniqueName);
}
