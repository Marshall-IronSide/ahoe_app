import 'package:flutter/material.dart';
import '../api.dart';
import '../theme.dart';
import 'confirmation.dart';
import 'service.dart';

/// Returns an error message, or null when the card looks valid.
/// DEMO ONLY: real apps never handle raw card numbers themselves (use Stripe or a similar SDK).
String? validateCard(String holder, String number, String expiry, String cvv) {
  if (holder.trim().isEmpty) return 'Entrez le nom sur la carte.';
  if (number.replaceAll(' ', '').length != 16) return 'Le numéro de carte doit avoir 16 chiffres.';
  if (!RegExp(r'^(0[1-9]|1[0-2])/\d{2}$').hasMatch(expiry.trim())) return 'Date d’expiration invalide (MM/AA).';
  if (cvv.length < 3) return 'CVV invalide.';
  return null;
}

// Country of the bank card. Add or remove countries here.
const countries = [
  'France',
  'Belgique',
  'Suisse',
  'Allemagne',
  'Italie',
  'Espagne',
  'Portugal',
  'Pays-Bas',
  'Luxembourg',
  'Royaume-Uni',
  'Irlande',
  'Autriche',
  'Suède',
  'Danemark',
  'Norvège',
  'Finlande',
  'Pologne',
  'Grèce',
  'Togo',
  'Autre',
];

class CardFields extends StatelessWidget {
  const CardFields({super.key, required this.holder, required this.number, required this.expiry, required this.cvv});
  final TextEditingController holder, number, expiry, cvv;

  @override
  Widget build(BuildContext context) => Column(children: [
        AhoeField(label: 'Nom sur la carte', controller: holder, hint: 'Nom et prénom'),
        AhoeField(label: 'Numéro de carte', controller: number, hint: '0000 0000 0000 0000', keyboard: TextInputType.number),
        Row(children: [
          Expanded(child: AhoeField(label: 'Expiration', controller: expiry, hint: 'MM/AA', keyboard: TextInputType.datetime)),
          const SizedBox(width: 12),
          Expanded(child: AhoeField(label: 'CVV', controller: cvv, hint: '123', obscure: true, keyboard: TextInputType.number)),
        ]),
      ]);
}

class CardPaymentScreen extends StatefulWidget {
  const CardPaymentScreen({super.key});
  @override
  State<CardPaymentScreen> createState() => _CardPaymentScreenState();
}

class _CardPaymentScreenState extends State<CardPaymentScreen> {
  final holder = TextEditingController();
  final number = TextEditingController();
  final expiry = TextEditingController();
  final cvv = TextEditingController();
  String country = 'France';
  bool loading = false;
  late Future<Map<String, dynamic>> quote = Api.quote(Session.serviceId, Session.amount); // fresh price (Famille+ may have just been activated)

  Future<void> _pay() async {
    final err = validateCard(holder.text, number.text, expiry.text, cvv.text);
    if (err != null) return toast(context, err);
    setState(() => loading = true);
    try {
      final payment = await Api.createPayment(Session.recipient!['id'] as int);
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => ConfirmationScreen(payment: payment)), (r) => r.isFirst);
      return;
    } on ApiException catch (e) {
      if (mounted) toast(context, e.message);
    }
    if (mounted) setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) => FlowScaffold(
        title: 'Paiement par carte',
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Payer : ${serviceById(Session.serviceId).billTitle}', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          FutureBuilder<Map<String, dynamic>>(
            future: quote,
            builder: (context, snap) => Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: C.bg, borderRadius: BorderRadius.circular(10)),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const Text('Montant à payer'),
                Text(snap.hasData ? eur(snap.data!['total_eur']) : '…', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
              ]),
            ),
          ),
          const SizedBox(height: 14),
          CardFields(holder: holder, number: number, expiry: expiry, cvv: cvv),
          AhoeDropdown(label: 'Pays de la carte', value: country, items: countries, onChanged: (v) => country = v),
          const SizedBox(height: 4),
          PrimaryButton('🔒 Confirmer le paiement', onPressed: _pay, loading: loading),
          const SizedBox(height: 10),
          const Center(child: Text('Démo : aucune donnée de carte n’est envoyée ni enregistrée.', style: TextStyle(color: C.muted, fontSize: 11))),
        ]),
      );
}
