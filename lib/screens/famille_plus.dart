import 'package:flutter/material.dart';
import '../api.dart';
import '../theme.dart';
import 'card_payment.dart';

class FamillePlusScreen extends StatefulWidget {
  const FamillePlusScreen({super.key, this.standalone = false});
  final bool standalone; // true when opened from the profile (no payment afterwards)
  @override
  State<FamillePlusScreen> createState() => _FamillePlusScreenState();
}

class _FamillePlusScreenState extends State<FamillePlusScreen> {
  final holder = TextEditingController();
  final number = TextEditingController();
  final expiry = TextEditingController();
  final cvv = TextEditingController();
  bool loading = false;

  void _toPayment() {
    if (widget.standalone) {
      Session.refresh.value++;
      Navigator.pop(context);
      return;
    }
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const CardPaymentScreen()));
  }

  Future<void> _subscribe() async {
    final err = validateCard(holder.text, number.text, expiry.text, cvv.text);
    if (err != null) return toast(context, err);
    setState(() => loading = true);
    try {
      await Api.subscribe(); // DEMO: card details stay on the phone, nothing is charged
      if (mounted && widget.standalone) toast(context, 'Famille+ activé : 0 € de frais');
      if (mounted) _toPayment();
      return;
    } on ApiException catch (e) {
      if (mounted) toast(context, e.message);
    }
    if (mounted) setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) => FlowScaffold(
        title: 'Abonnement Famille+',
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: const Color(0xFFFFF8E1), borderRadius: BorderRadius.circular(11)),
            child: const Text('Sans frais sur vos paiements\n3 € / mois', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
          ),
          const SizedBox(height: 16),
          CardFields(holder: holder, number: number, expiry: expiry, cvv: cvv),
          const SizedBox(height: 4),
          PrimaryButton('S’abonner pour 3 € / mois', onPressed: _subscribe, loading: loading),
          const SizedBox(height: 10),
          Center(
            child: GestureDetector(
              onTap: () {
                Session.wantsPremium = false;
                _toPayment();
              },
              child: const Text('Plus tard', style: TextStyle(color: C.blue, fontWeight: FontWeight.w700)),
            ),
          ),
        ]),
      );
}
