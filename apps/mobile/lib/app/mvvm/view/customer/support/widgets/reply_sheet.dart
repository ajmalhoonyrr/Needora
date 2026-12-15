import 'package:get/get.dart';

import '../../../../../custom_widgets/widgets.dart';

/// Bottom sheet with a text box. Pops with the typed reply.
class ReplySheet extends StatefulWidget {
  const ReplySheet({super.key});

  @override
  State<ReplySheet> createState() => _ReplySheetState();
}

class _ReplySheetState extends State<ReplySheet> {
  final _text = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _send() {
    if (_text.text.trim().isEmpty) {
      setState(() => _error = 'Write a short message first');
      return;
    }
    Get.back(result: _text.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.fromLTRB(24, 20, 24, 16 + MediaQuery.of(context).viewInsets.bottom),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Reply to support', style: AppTextStyles.h3.copyWith(fontSize: 19)),
            const SizedBox(height: 16),
            NoteBox(
              label: 'Your message',
              controller: _text,
              hint: 'Add any detail that can help our team...',
              error: _error,
              onChanged: (_) {
                if (_error != null) setState(() => _error = null);
              },
              maxLength: 500,
            ),
            const SizedBox(height: 16),
            SolidButton(label: 'Send reply', onTap: _send),
          ],
        ),
      ),
    );
  }
}
