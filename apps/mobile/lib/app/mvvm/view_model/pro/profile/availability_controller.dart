import 'package:get/get.dart';

import '../../../../config/material.dart';
import '../../../../config/utils.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/pro_repository.dart';
import '../../../../services/api_client.dart';
import '../../../model/models.dart';

/// P-20 Availability & Schedule.
class AvailabilityController extends GetxController {
  AvailabilityController({ProRepository? repo}) : _repo = repo ?? Get.find<ProRepository>();

  final ProRepository _repo;

  static const hourOptions = ['8:00 AM - 5:00 PM', '9:00 AM - 6:00 PM', '10:00 AM - 7:00 PM', '12:00 PM - 9:00 PM'];
  static const weekendHours = '10:00 AM - 4:00 PM';

  RxBool get accepting => _repo.acceptingJobs;
  RxBool get weekdays => _repo.weekdays;
  RxBool get weekend => _repo.weekend;
  RxString get weekdayHours => _repo.weekdayHours;
  RxList<TimeOff> get timeOff => _repo.timeOff;

  /// Same switch as Online on the dashboard (PATCH /pro/me is_online).
  Future<void> setAccepting(bool on) async {
    try {
      await _repo.setOnline(on);
      AppToast.show(on ? 'You are visible to customers again' : 'You will not get new requests');
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
    }
  }

  /// Hours and time off are saved in working_hours on the profile.
  Future<bool> _save() async {
    try {
      await _repo.saveWorkingHours();
      return true;
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
      return false;
    }
  }

  void setWeekdays(bool on) {
    weekdays.value = on;
    _save();
  }

  void setWeekend(bool on) {
    weekend.value = on;
    _save();
  }

  Future<void> pickWeekdayHours() async {
    final current = hourOptions.indexOf(weekdayHours.value);
    final i = await AppSheets.choose(
      title: 'Weekday hours',
      subtitle: 'Customers can book you Monday to Friday in this time.',
      options: hourOptions,
      initial: current == -1 ? null : current,
      actionText: 'Save hours',
    );
    if (i == null) return;
    weekdayHours.value = hourOptions[i];
    weekdays.value = true;
    if (!await _save()) return;
    AppToast.show('Weekday hours set to ${hourOptions[i]}');
  }

  Future<void> addTimeOff() async {
    final range = await _pickDates();
    if (range == null) return;
    timeOff.add(TimeOff(title: 'Time off', dates: _label(range)));
    if (!await _save()) return;
    AppToast.show('Time off added');
  }

  Future<void> editTimeOff(TimeOff item) async {
    final i = await AppSheets.choose(
      title: item.title,
      subtitle: item.dates,
      options: const ['Change dates', 'Remove time off'],
      actionText: 'Continue',
    );
    if (i == 0) {
      final range = await _pickDates();
      if (range == null) return;
      item.dates = _label(range);
      timeOff.refresh();
      if (!await _save()) return;
      AppToast.show('Time off updated');
    } else if (i == 1) {
      timeOff.remove(item);
      if (!await _save()) return;
      AppToast.show('Time off removed');
    }
  }

  Future<DateTimeRange?> _pickDates() {
    final now = DateTime.now();
    return showDateRangePicker(
      context: Get.context!,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
      helpText: 'Select time off',
    );
  }

  /// "20 - 22 Dec" when both days are in the same month.
  String _label(DateTimeRange r) {
    if (r.start.month == r.end.month && r.start.year == r.end.year) {
      if (r.start.day == r.end.day) return Fmt.shortDate(r.start);
      return '${r.start.day} - ${Fmt.shortDate(r.end)}';
    }
    return '${Fmt.shortDate(r.start)} - ${Fmt.shortDate(r.end)}';
  }
}
