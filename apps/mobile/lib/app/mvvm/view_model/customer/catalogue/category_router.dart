import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../config/material.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/customer_repository.dart';
import '../../../model/models.dart';

/// Decides where a service category opens. Used by Home and the catalogue
/// so both screens send the customer to the same place.
class CategoryRouter {
  CategoryRouter._();

  /// Trades where water or power can hurt someone, these get the safety screen.
  static const riskyIds = {'electrical', 'plumbing', 'geyser', 'solar', 'generator', 'pumps'};

  static void open(ServiceCategory category) {
    if (!category.available) {
      Get.toNamed(AppRoutes.cWaitlist, arguments: {'categoryId': category.id});
    } else if (category.directBooking) {
      Get.toNamed(AppRoutes.cServiceDetail, arguments: {'categoryId': category.id});
    } else if (category.project) {
      Get.toNamed(AppRoutes.cProjectScope, arguments: {'categoryId': category.id});
    } else {
      startReport(category);
    }
  }

  /// New report, optionally already tagged with a category.
  static Future<void> startReport([ServiceCategory? category]) async {
    final repo = Get.find<CustomerRepository>();
    final saved = category == null ? await repo.savedDraft() : null;
    if (saved != null) {
      final go = await AppDialogs.confirm(
        title: 'Continue your saved request?',
        message: saved.description.isEmpty ? saved.category : saved.description,
        confirmText: 'Continue',
        cancelText: 'Start new',
        kind: DialogKind.info,
        icon: Icons.edit_note_rounded,
      );
      if (go) {
        repo.draft = saved;
        Get.toNamed(AppRoutes.cBrief);
        return;
      }
    }
    repo.startDraft();
    if (category != null) useCategory(repo.draft, category);
    Get.toNamed(AppRoutes.cComposer);
  }

  static void useCategory(RequestDraft draft, ServiceCategory category) {
    draft.categoryId = category.id;
    draft.category = category.name;
    draft.risky = riskyIds.contains(category.id);
  }

  /// Drops the times of today that are already over.
  static List<String> upcoming(List<String> slots) =>
      [for (final s in slots) if (timeFor(s)?.isAfter(DateTime.now()) ?? true) s];

  /// "Tomorrow, 10 AM" -> the real date and time, sent as preferred_from.
  static DateTime? timeFor(String slot) {
    final m = RegExp(r'(\d{1,2})(?::(\d\d))?\s*(AM|PM)', caseSensitive: false).firstMatch(slot);
    if (m == null) return null;
    var hour = int.parse(m[1]!) % 12;
    if (m[3]!.toUpperCase() == 'PM') hour += 12;
    final minute = int.tryParse(m[2] ?? '') ?? 0;

    final now = DateTime.now();
    final lower = slot.toLowerCase();
    var day = DateTime(now.year, now.month, now.day);
    if (lower.startsWith('tomorrow')) {
      day = day.add(const Duration(days: 1));
    } else if (lower.startsWith('day after')) {
      day = day.add(const Duration(days: 2));
    } else if (!lower.startsWith('today')) {
      const names = ['mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun'];
      final i = names.indexWhere((n) => lower.startsWith(n));
      if (i != -1) {
        var add = (i + 1 - now.weekday) % 7;
        if (add == 0) add = 7;
        day = day.add(Duration(days: add));
      }
    }
    return DateTime(day.year, day.month, day.day, hour, minute);
  }
}
