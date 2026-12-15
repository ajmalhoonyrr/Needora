import '../../../../../custom_widgets/widgets.dart';

/// Icon and colour for a payment method name ("Visa ending 4417", "JazzCash", "Cash").
(IconData, Tone) methodStyle(String method) {
  final m = method.toLowerCase();
  if (m.contains('jazz') || m.contains('easypaisa') || m.contains('wallet')) return (Icons.account_balance_wallet_outlined, Tone.green);
  if (m.contains('cash')) return (Icons.payments_outlined, Tone.orange);
  return (Icons.credit_card_rounded, Tone.blue);
}
