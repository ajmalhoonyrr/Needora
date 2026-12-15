import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../config/material.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/customer_repository.dart';
import '../../../model/models.dart';

/// C-34 Project Scope Builder (installation or multi-step work).
class ProjectScopeController extends GetxController {
  ProjectScopeController({CustomerRepository? repo}) : _repo = repo ?? Get.find<CustomerRepository>();

  final CustomerRepository _repo;

  static const roomOptions = ['1 room', '2 rooms', '3 rooms', '4 rooms', '5 rooms', 'Whole house'];
  static const timelineOptions = ['Within a week', 'Within 2 weeks', 'Within a month', 'I am flexible'];

  late final ServiceCategory category;
  late final List<String> needs;

  final selected = <int>{0, 1}.obs;
  final rooms = 3.obs;
  final timeline = 1.obs;
  final submitted = false.obs;

  final roomsController = TextEditingController();
  final timelineController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments is Map ? Get.arguments as Map : const {};
    category = _repo.category(args['categoryId'] as String? ?? 'electrical');
    needs = _needsFor(category.id);
    roomsController.text = roomOptions[rooms.value];
    timelineController.text = timelineOptions[timeline.value];
  }

  List<String> _needsFor(String id) {
    switch (id) {
      case 'painting':
        return ['Interior walls', 'Exterior walls', 'Doors and windows', 'Wood polish', 'Other'];
      case 'carpentry':
        return ['Kitchen cabinets', 'Doors', 'Wardrobes', 'Furniture repair', 'Other'];
      case 'cctv':
        return ['CCTV cameras', 'Wi-Fi network', 'Intercom', 'Cabling', 'Other'];
      case 'seepage':
        return ['Roof', 'Bathroom walls', 'Basement', 'Water tank', 'Other'];
      default:
        return ['Wiring', 'Light fixtures', 'Switches', 'Fan installation', 'Other'];
    }
  }

  String? get needsError => submitted.value && selected.isEmpty ? 'Choose at least one item' : null;

  void toggle(int i) {
    if (selected.contains(i)) {
      selected.remove(i);
    } else {
      selected.add(i);
    }
  }

  Future<void> pickRooms() async {
    final picked = await AppSheets.choose(title: 'Rooms', options: roomOptions, initial: rooms.value);
    if (picked == null) return;
    rooms.value = picked;
    roomsController.text = roomOptions[picked];
  }

  Future<void> pickTimeline() async {
    final picked = await AppSheets.choose(title: 'Timeline', options: timelineOptions, initial: timeline.value);
    if (picked == null) return;
    timeline.value = picked;
    timelineController.text = timelineOptions[picked];
  }

  void requestInspection() {
    submitted.value = true;
    if (selected.isEmpty) return;
    final items = (selected.toList()..sort()).map((i) => needs[i]).join(', ');
    Get.toNamed(AppRoutes.cInspection, arguments: {
      'categoryId': category.id,
      'scope': '${category.name}: $items, ${roomOptions[rooms.value].toLowerCase()}',
    });
  }

  @override
  void onClose() {
    roomsController.dispose();
    timelineController.dispose();
    super.onClose();
  }
}
