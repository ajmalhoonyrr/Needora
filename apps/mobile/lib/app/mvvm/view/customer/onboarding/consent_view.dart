import 'package:get/get.dart';

import '../../../../custom_widgets/widgets.dart';
import '../../../view_model/customer/onboarding/consent_controller.dart';

/// C-07 Consent & Terms.
class ConsentView extends GetView<ConsentController> {
  const ConsentView({super.key});

  @override
  Widget build(BuildContext context) {
    return NPage(
      title: 'Before we begin',
      subtitle: 'Review and accept to use Needora',
      bottom: ButtonPair(
        primary: GestureDetector(
          onTap: controller.explainDisabled,
          child: Obx(
            () => PrimaryButton(
              label: 'Agree and continue',
              icon: Icons.check_rounded,
              loading: controller.saving.value,
              onTap: controller.canAgree ? controller.agree : null,
            ),
          ),
        ),
        secondary: SecondaryButton(label: 'Read full terms', icon: Icons.auto_awesome, onTap: controller.readTerms),
      ),
      body: [
        Obx(
          () => ToggleCard(
            rows: [
              ToggleRow(
                title: 'Terms of Service',
                subtitle: 'I have read and agree to the terms',
                value: controller.terms.value,
                onChanged: (v) => controller.terms.value = v,
              ),
              ToggleRow(
                title: 'Privacy Policy',
                subtitle: 'How your data is stored and used',
                value: controller.privacy.value,
                onChanged: (v) => controller.privacy.value = v,
              ),
              ToggleRow(
                title: 'Safety guidelines',
                subtitle: 'Meet professionals only through the app',
                value: controller.safety.value,
                onChanged: (v) => controller.safety.value = v,
              ),
              ToggleRow(
                title: 'Share job photos with AI',
                subtitle: 'Optional. Used only to assess the problem',
                value: controller.shareAiPhotos.value,
                onChanged: (v) => controller.shareAiPhotos.value = v,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const InfoBanner(
          text: 'You can change optional consents anytime in Privacy settings.',
          tone: Tone.teal,
          icon: Icons.verified_user_outlined,
        ),
      ],
    );
  }
}
