import 'package:get/get.dart';

import '../../../../config/app_routes.dart';
import '../../../../config/material.dart';
import '../../../../config/utils.dart';
import '../../../../custom_widgets/dialogs.dart';
import '../../../../repository/customer_repository.dart';
import '../../../../services/api_client.dart';
import '../../../model/models.dart';
import 'category_router.dart';

/// One size option with its base price, e.g. "3 bedrooms, 2 baths" - Rs 3,500.
class SizeOption {
  const SizeOption(this.label, this.price);

  final String label;
  final int price;
}

/// C-33 Service Detail & Direct Booking (fixed price services).
class ServiceDetailController extends GetxController {
  ServiceDetailController({CustomerRepository? repo}) : _repo = repo ?? Get.find<CustomerRepository>();

  final CustomerRepository _repo;

  static const serviceFee = 250;

  late final ServiceCategory category;
  late final String title;
  late final String kind;
  late final String sizeLabel;
  late final List<SizeOption> sizes;

  final sizeIndex = 0.obs;
  final date = Rxn<DateTime>();
  final booking = false.obs;

  final sizeController = TextEditingController();
  final dateController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments is Map ? Get.arguments as Map : const {};
    category = _repo.category(args['categoryId'] as String? ?? 'cleaning');
    _setupOffer();
    final now = DateTime.now();
    date.value = DateTime(now.year, now.month, now.day + 1, 10);
    sizeController.text = size.label;
    dateController.text = dateText;
  }

  void _setupOffer() {
    switch (category.id) {
      case 'sofa':
        title = 'Sofa and carpet cleaning';
        kind = 'Carpet and sofa';
        sizeLabel = 'Sofa size';
        sizes = const [
          SizeOption('5-seater sofa', 2500),
          SizeOption('7-seater sofa', 3200),
          SizeOption('Sofa and 1 carpet', 4200),
        ];
        break;
      case 'solar_wash':
        title = 'Solar panel washing';
        kind = 'Solar care';
        sizeLabel = 'Number of panels';
        sizes = const [
          SizeOption('Up to 6 panels', 1500),
          SizeOption('7 to 12 panels', 2500),
          SizeOption('13 to 20 panels', 3500),
        ];
        break;
      default:
        title = 'Deep cleaning';
        kind = 'Home cleaning';
        sizeLabel = 'Property size';
        sizes = const [
          SizeOption('2 bedrooms, 1 bath', 2800),
          SizeOption('3 bedrooms, 2 baths', 3500),
          SizeOption('4 bedrooms, 3 baths', 4600),
          SizeOption('5 bedrooms or more', 5800),
        ];
        sizeIndex.value = 1;
    }
  }

  String get subtitle => '$kind · from ${Fmt.rs(sizes.first.price)}';

  SizeOption get size => sizes[sizeIndex.value];

  int get total => size.price + serviceFee;

  String get dateText {
    final d = date.value;
    if (d == null) return 'Choose a date';
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return '${days[d.weekday - 1]} ${Fmt.shortDate(d).replaceFirst(RegExp(r'^0'), '')}, ${Fmt.time(d)}';
  }

  List<(String, String)> get priceRows => [
        ('Base price', Fmt.rs(size.price)),
        ('Service fee', Fmt.rs(serviceFee)),
        ('Total', Fmt.rs(total)),
      ];

  Future<void> pickSize() async {
    final picked = await AppSheets.choose(
      title: sizeLabel,
      subtitle: 'The base price depends on the size of the job.',
      options: [for (final s in sizes) '${s.label}  ·  ${Fmt.rs(s.price)}'],
      initial: sizeIndex.value,
    );
    if (picked == null) return;
    sizeIndex.value = picked;
    sizeController.text = size.label;
  }

  Future<void> pickDate(BuildContext context) async {
    final now = DateTime.now();
    final current = date.value ?? now;
    final day = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 30)),
    );
    if (day == null || !context.mounted) return;
    final time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(current));
    final picked = time ?? TimeOfDay.fromDateTime(current);
    date.value = DateTime(day.year, day.month, day.day, picked.hour, picked.minute);
    dateController.text = dateText;
  }

  Future<void> book() async {
    if (date.value == null) {
      AppToast.show('Choose a preferred date first', error: true);
      return;
    }
    booking.value = true;
    try {
      final job = await _repo.createJob(
        title: '$title, ${size.label}',
        categoryId: category.id,
        description: '$title for ${size.label}. Price shown in the app: ${Fmt.rs(total)}.',
        when: date.value,
      );
      _repo.startDraft();
      CategoryRouter.useCategory(_repo.draft, category);
      _repo.draft.jobId = job.id;
      booking.value = false;
      Get.toNamed(AppRoutes.cMatches, arguments: {'jobId': job.id});
    } on ApiException catch (e) {
      booking.value = false;
      AppToast.show(e.message, error: true);
    }
  }

  // there is no job yet, so questions go to the support team
  void askQuestion() => Get.toNamed(AppRoutes.cNewTicket, arguments: {'category': 'Booking'});

  @override
  void onClose() {
    sizeController.dispose();
    dateController.dispose();
    super.onClose();
  }
}
