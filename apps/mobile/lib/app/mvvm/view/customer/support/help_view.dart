import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/customer/support/help_controller.dart';
import '../profile/widgets/menu_card.dart';
import 'widgets/my_tickets.dart';

/// C-31 Help and support.
class HelpView extends GetView<HelpController> {
  const HelpView({super.key});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return NPage(
      title: 'Help and support',
      subtitle: 'We are here to help',
      bottom: PrimaryButton(
        label: 'Create support ticket',
        icon: Icons.chat_bubble_outline_rounded,
        onTap: c.createTicket,
      ),
      body: [
        HelpSearchTile(onTap: c.search),
        const SizedBox(height: 16),
        MenuCard(items: [
          MenuItem('How booking works', Icons.build_outlined, Tone.blue, () => c.openTopic('Booking')),
          MenuItem('Payments and refunds', Icons.account_balance_wallet_outlined, Tone.green, () => c.openTopic('Payments')),
          MenuItem('Safety and verification', Icons.verified_user_outlined, Tone.teal, () => c.openTopic('Safety')),
          MenuItem('Report a problem', Icons.flag_outlined, Tone.red, () => c.openTopic('Problems')),
        ]),
        const SizedBox(height: 16),
        const MyTickets(),
        InfoBanner(
          text: 'Still stuck? Create a support ticket and our team will reply in the app.',
          icon: Icons.chat_bubble_outline_rounded,
          onTap: c.createTicket,
        ),
      ],
    );
  }
}

/// Grey search box with the label inside, as on the Figma frame. It only
/// opens the help centre where the real search happens.
class HelpSearchTile extends StatelessWidget {
  const HelpSearchTile({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.field,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('SEARCH', style: AppTextStyles.label.copyWith(fontSize: 10.5)),
              const SizedBox(height: 6),
              Text('Search for help topics...', style: AppTextStyles.body.copyWith(color: AppColors.muted)),
            ],
          ),
        ),
      ),
    );
  }
}
