import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/customer/jobs/job_record_controller.dart';
import '../matching/widgets/pro_header.dart';

/// C-27 Job record.
class JobRecordView extends GetView<JobRecordController> {
  const JobRecordView({super.key});

  @override
  Widget build(BuildContext context) {
    final pro = controller.pro;
    return NPage(
      title: 'Job record',
      subtitle: controller.subtitle,
      bottom: ButtonPair(
        primary: Obx(
          () => PrimaryButton(
            label: 'Download receipt',
            icon: Icons.file_download_outlined,
            loading: controller.downloading.value,
            onTap: controller.downloadReceipt,
          ),
        ),
        secondary: SecondaryButton(label: 'Book again', icon: Icons.replay_rounded, onTap: controller.bookAgain),
      ),
      body: [
        ProHeader(name: pro.name, line: controller.job.title, photo: pro.photo),
        const SizedBox(height: 16),
        // rows change when the fresh job arrives from the server
        Obx(() => DetailRows(rows: controller.rows, emphasizeLast: true)),
        if (controller.photos.isNotEmpty) ...[
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: PhotoTile(image: controller.photos[0].$1, caption: controller.photos[0].$2, height: 100)),
              const SizedBox(width: 12),
              Expanded(child: PhotoTile(image: controller.photos[1].$1, caption: controller.photos[1].$2, height: 100)),
            ],
          ),
        ],
      ],
    );
  }
}
