import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../api.dart';
import '../theme.dart';
import 'service.dart';

class ConfirmationScreen extends StatefulWidget {
  const ConfirmationScreen({super.key, required this.payment});
  final Map<String, dynamic> payment;
  @override
  State<ConfirmationScreen> createState() => _ConfirmationScreenState();
}

class _ConfirmationScreenState extends State<ConfirmationScreen> {
  late Map<String, dynamic> p = widget.payment;
  bool loading = false;

  bool get confirmed => p['status'] == 'confirmed';
  Map get r => p['recipient'] as Map;
  Service get svc => serviceById(p['service'] as String?);
  String get refValue => '${p['reference_number'] ?? r['meter_number'] ?? ''}';
  String get detailsValue => '${p['details'] ?? ''}';

  Future<void> _simulateYes() async {
    setState(() => loading = true);
    try {
      p = await Api.confirmPayment(p['id'] as int);
    } on ApiException catch (e) {
      if (mounted) toast(context, e.message);
    }
    if (mounted) setState(() => loading = false);
  }

  String get receiptText => 'Reçu Ahoé ${p['reference']}\n'
      '${svc.billTitle} - ${r['name']} (${r['city']})\n'
      '${svc.refShort} : $refValue\n'
      'Montant : ${eur(p['amount_eur'])} (${fcfa(p['amount_fcfa'])})\n'
      'Frais : ${eur(p['fee_eur'])}\n'
      'Date : ${fmtDate(p['created_at'], time: true)}';

  Widget _row(String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(width: 105, child: Text(k, style: const TextStyle(fontSize: 12))),
          Expanded(child: Text(': $v', style: const TextStyle(fontSize: 12))),
        ]),
      );

  Widget _step(String label, bool done) => Column(children: [
        Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(shape: BoxShape.circle, color: done ? C.green : Colors.white, border: Border.all(color: done ? C.green : const Color(0xFFB8860B), width: 2)),
          child: done ? const Icon(Icons.check, color: Colors.white, size: 16) : null,
        ),
        const SizedBox(height: 5),
        Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
      ]);

  @override
  Widget build(BuildContext context) {
    final fee = toD(p['fee_eur']);
    return FlowScaffold(
      title: 'Paiement',
      child: Column(children: [
        Container(
          width: 84,
          height: 84,
          decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFF0AA64F), boxShadow: [BoxShadow(color: Color(0xFFE3F7EA), spreadRadius: 10)]),
          child: const Icon(Icons.check, color: Colors.white, size: 56),
        ),
        const SizedBox(height: 18),
        Text(confirmed ? 'Paiement confirmé' : 'Paiement livré', style: const TextStyle(color: Color(0xFF08893F), fontSize: 25, fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        Text(confirmed ? 'Votre famille a confirmé\nla réception' : 'En attente de la confirmation\nde ${r['name']}', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
        const SizedBox(height: 16),
        Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
          _step('Payé', true),
          _step('Transmis', true),
          _step('Livré', true),
          _step('Confirmé', confirmed),
        ]),
        const SizedBox(height: 14),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(color: const Color(0xFFE3F6E9), borderRadius: BorderRadius.circular(11)),
          child: const Text('✔ Merci pour votre confiance !', textAlign: TextAlign.center, style: TextStyle(color: Color(0xFF08763A), fontWeight: FontWeight.w700, fontSize: 12)),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(13),
          decoration: cardDecoration(),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Détails du reçu', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            _row('Service', svc.billTitle),
            _row('Bénéficiaire', '${r['name']}'),
            _row('Téléphone', '${r['phone']}'),
            _row('Lieu', '${r['city']}, Togo'),
            _row(svc.refShort, refValue),
            if (detailsValue.isNotEmpty) _row(svc.detailsLabel ?? 'Détails', detailsValue),
            _row('Montant', '${eur(p['amount_eur'])} (${fcfa(toD(p['amount_fcfa']))})'),
            _row('Frais', '${eur(fee)} (${fcfa(fee * 655.957)})'),
            _row('Date', fmtDate(p['created_at'], time: true)),
            _row('Référence', '${p['reference']}'),
          ]),
        ),
        const SizedBox(height: 14),
        if (!confirmed) ...[
          PrimaryButton('Simuler la réponse « OUI » de ${r['name']}', outlined: true, loading: loading, onPressed: _simulateYes),
          const SizedBox(height: 10),
        ],
        PrimaryButton('Copier le reçu', color: C.navy, onPressed: () {
          Clipboard.setData(ClipboardData(text: receiptText));
          toast(context, 'Reçu copié');
        }),
        const SizedBox(height: 10),
        PrimaryButton('Retour à l’accueil', outlined: true, onPressed: () {
          Session.tab.value = 0;
          Navigator.of(context).popUntil((r) => r.isFirst);
        }),
      ]),
    );
  }
}
