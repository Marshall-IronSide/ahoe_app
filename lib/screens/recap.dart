import 'package:flutter/material.dart';
import '../api.dart';
import '../theme.dart';
import 'card_payment.dart';
import 'famille_plus.dart';
import 'service.dart';

class RecapScreen extends StatefulWidget {
  const RecapScreen({super.key});
  @override
  State<RecapScreen> createState() => _RecapScreenState();
}

class _RecapScreenState extends State<RecapScreen> {
  late Future<Map<String, dynamic>> quote = Api.quote(Session.serviceId, Session.amount);

  @override
  void initState() {
    super.initState();
    Session.wantsPremium = false;
  }

  void _continue() {
    final next = Session.wantsPremium && !Session.isPremium ? const FamillePlusScreen() : const CardPaymentScreen();
    Navigator.push(context, MaterialPageRoute(builder: (_) => next));
  }

  Widget _line(String k, String v, {bool bold = false}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(k, style: TextStyle(fontSize: bold ? 17 : 14, fontWeight: bold ? FontWeight.w700 : FontWeight.w400, color: bold ? C.text : C.muted)),
          Text(v, style: TextStyle(fontSize: bold ? 17 : 14, fontWeight: bold ? FontWeight.w700 : FontWeight.w600)),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final r = Session.recipient!;
    final svc = serviceById(Session.serviceId);
    return FlowScaffold(
      title: 'Récapitulatif',
      child: FutureBuilder<Map<String, dynamic>>(
        future: quote,
        builder: (context, snap) {
          if (snap.hasError) return Text('${snap.error}', style: const TextStyle(color: Colors.red));
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final q = snap.data!;
          final free = Session.isPremium || Session.wantsPremium;
          final amount = toD(q['amount_eur']);
          final fee = free ? 0.0 : toD(q['fee_eur']);
          final total = amount + fee;
          return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(svc.icon, color: svc.color, size: 44),
              const SizedBox(width: 14),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(svc.billTitle, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
                Text('${r['name']} • ${r['city']}', style: const TextStyle(color: C.muted, fontSize: 15)),
              ]),
            ]),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: C.bg, borderRadius: BorderRadius.circular(11)),
              child: Column(children: [
                _line('Bénéficiaire', '${r['name']}'),
                _line('Téléphone', '${r['phone']}'),
                _line(svc.refShort, Session.serviceRef),
                if ((Session.serviceDetails ?? '').isNotEmpty) _line(svc.detailsLabel ?? 'Détails', Session.serviceDetails!),
              ]),
            ),
            const SizedBox(height: 14),
            Center(child: Text(eur(amount), style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w800, color: Color(0xFF06356B)))),
            Center(child: Text(fcfa(toD(q['amount_fcfa'])), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700))),
            const Divider(height: 24),
            _line('Frais de service', eur(fee)),
            _line('Total à payer', eur(total), bold: true),
            Align(alignment: Alignment.centerRight, child: Text('(${fcfa(total * 655.957)})', style: const TextStyle(color: C.muted, fontSize: 12))),
            const SizedBox(height: 12),
            if (Session.isPremium)
              const Text('★ Famille+ actif : aucun frais de paiement.', style: TextStyle(color: C.green, fontWeight: FontWeight.w700))
            else
              InkWell(
                onTap: () => setState(() => Session.wantsPremium = !Session.wantsPremium),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: const Color(0xFFFFF8E1), border: Border.all(color: C.yellow, width: 2), borderRadius: BorderRadius.circular(12)),
                  child: Row(children: [
                    Icon(Session.wantsPremium ? Icons.check_box : Icons.check_box_outline_blank, color: C.green),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Passez à Famille+', style: TextStyle(fontWeight: FontWeight.w700)),
                        Text('Offre premium : 0 € de frais de paiement.\nAbonnement : 3 € / mois', style: TextStyle(fontSize: 12, color: C.muted)),
                      ]),
                    ),
                  ]),
                ),
              ),
            const SizedBox(height: 14),
            PrimaryButton('Continuer vers le paiement →', onPressed: _continue),
          ]);
        },
      ),
    );
  }
}
