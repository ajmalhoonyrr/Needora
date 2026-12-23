import 'package:get/get.dart';

import '../../../../../custom_widgets/widgets.dart';
import '../../../../../repository/customer_repository.dart';

/// Tickets the user opened, newest first. Used on both help screens.
class MyTickets extends StatelessWidget {
  const MyTickets({super.key});

  @override
  Widget build(BuildContext context) {
    final tickets = Get.find<CustomerRepository>().tickets;
    return Obx(() {
      if (tickets.isEmpty) return const SizedBox();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('MY TICKETS', style: AppTextStyles.label),
          const SizedBox(height: 8),
          NCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (final (i, t) in tickets.take(5).indexed) ...[
                  if (i > 0) const Divider(height: 1, color: AppColors.border),
                  ListTile(
                    title: Text(t.subject, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTextStyles.bodyStrong),
                    subtitle: Text('${t.number} · ${t.created}', style: AppTextStyles.small),
                    trailing: Text(
                      t.status,
                      style: AppTextStyles.caption.copyWith(
                        color: t.status == 'Answered' ? AppColors.green : AppColors.slate,
                      ),
                    ),
                    onTap: () => Get.toNamed(AppRoutes.cTicket, arguments: {'ticketId': t.id}),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
      );
    });
  }
}
