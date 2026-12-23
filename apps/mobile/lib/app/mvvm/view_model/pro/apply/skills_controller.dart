import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../config/material.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/pro_repository.dart';
import '../../../../services/api_client.dart';

/// P-03 Categories & Skills (step 2 of 6).
class SkillsController extends GetxController {
  SkillsController({ProRepository? pro}) : _pro = pro ?? Get.find<ProRepository>();

  final ProRepository _pro;

  /// Category names from GET /categories.
  List<String> get allCategories => [for (final c in _pro.catalogue) c['name'] as String];
  /// Services inside the picked categories, e.g. "Drain unblock" for plumbing.
  List<String> get allSkills => [
        for (final c in _pro.catalogue)
          if (categories.contains(c['name']))
            for (final s in (c['subcategories'] as List? ?? const [])) s['name'] as String,
      ];
  static const experience = ['0-1', '1-3', '3-5', '5+'];

  final bioCtrl = TextEditingController();
  final bioError = RxnString();
  final saving = false.obs;

  RxSet<String> get categories => _pro.categories;
  RxSet<String> get skills => _pro.skills;

  Set<int> get selectedCategories => _indexes(allCategories, categories);
  Set<int> get selectedSkills => _indexes(allSkills, skills);

  int get experienceIndex {
    final years = _pro.years.value;
    if (years < 1) return 0;
    if (years < 3) return 1;
    if (years <= 5) return 2;
    return 3;
  }

  Set<int> _indexes(List<String> all, Set<String> picked) =>
      {for (var i = 0; i < all.length; i++) if (picked.contains(all[i])) i};

  @override
  void onInit() {
    super.onInit();
    bioCtrl.text = _pro.bio.value;
    _loadCatalogue();
  }

  Future<void> _loadCatalogue() async {
    try {
      await _pro.loadCatalogue();
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
    }
  }

  void toggleCategory(int i) {
    final name = allCategories[i];
    if (!categories.contains(name) && categories.length >= 4) {
      AppToast.show('You can pick up to 4 categories', error: true);
      return;
    }
    _toggle(categories, name);
  }

  void toggleSkill(int i) => _toggle(skills, allSkills[i]);

  void _toggle(RxSet<String> set, String value) {
    if (set.contains(value)) {
      set.remove(value);
    } else {
      set.add(value);
    }
  }

  void setExperience(int i) => _pro.years.value = const [0, 2, 4, 6][i];

  Future<void> saveAndContinue() async {
    if (categories.isEmpty) {
      AppToast.show('Pick at least one service category', error: true);
      return;
    }
    final offered = allSkills;
    skills.removeWhere((s) => offered.isNotEmpty && !offered.contains(s));
    if (skills.isEmpty && offered.isNotEmpty) {
      AppToast.show('Pick at least one skill', error: true);
      return;
    }
    final bio = bioCtrl.text.trim();
    bioError.value = bio.length < 20 ? 'Write a short bio (at least 20 characters)' : null;
    if (bioError.value != null || saving.value) return;
    _pro.bio.value = bio;
    _pro.trade.value = categories.first;
    // Saved as a draft so nothing is lost if the app closes.
    saving.value = true;
    try {
      await _pro.saveApplication();
    } on ApiException catch (e) {
      AppToast.show(e.message, error: true);
      return;
    } finally {
      saving.value = false;
    }
    Get.toNamed(AppRoutes.pDocuments);
  }

  @override
  void onClose() {
    bioCtrl.dispose();
    super.onClose();
  }
}
