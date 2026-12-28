// ignore_for_file: prefer_const_constructors
import 'package:flutter/material.dart';
import '../api.dart';
import '../art.dart';
import '../theme.dart';
import 'profile.dart';
import 'service.dart';

/// The 4 main tabs (Accueil / Historique / Support / Profil) with the bottom bar.
class Shell extends StatelessWidget {
  const Shell({super.key});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([Session.tab, Session.refresh]),
        builder: (context, _) {
          final pages = [HomePage(), HistoryPage(), SupportPage(), ProfilePage()];
          return Scaffold(backgroundColor: Colors.white, body: pages[Session.tab.value], bottomNavigationBar: AhoeNav());
        },
      );
}

class PaymentRow extends StatelessWidget {
  const PaymentRow(this.p, {super.key});
  final Map<String, dynamic> p;

  @override
  Widget build(BuildContext context) {
    final confirmed = p['status'] == 'confirmed';
    final s = serviceById(p['service'] as String?);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: cardDecoration(),
      child: Row(children: [
        Icon(s.icon, color: s.color, size: 30),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${s.tileLabel.replaceAll('\n', ' ')} - ${p['recipient']['name']}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
            Text('${fmtDate(p['created_at'])} • ${eur(p['total_eur'])}', style: const TextStyle(color: C.muted, fontSize: 12)),
          ]),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
          decoration: BoxDecoration(color: const Color(0xFFDCF5E5), borderRadius: BorderRadius.circular(12)),
          child: Text(confirmed ? 'Confirmé' : 'Livré', style: const TextStyle(color: Color(0xFF08763A), fontSize: 11, fontWeight: FontWeight.w700)),
        ),
      ]),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) => Column(children: [
        SizedBox(
          height: MediaQuery.of(context).padding.top + 255,
          child: Stack(children: [
            Positioned.fill(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF053366), Color(0xFF0A4A86)]),
                ),
              ),
            ),
            const Positioned(right: 22, bottom: 24, child: Monument(width: 100)),
            const Positioned(left: 0, right: 0, bottom: -1, child: HeroWave()),
            Padding(
              padding: EdgeInsets.fromLTRB(18, MediaQuery.of(context).padding.top + 12, 18, 0),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Row(children: [
                  AhoeLogo(),
                  SizedBox(width: 8),
                  Text('Ahoé', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w700)),
                  Spacer(),
                  Icon(Icons.notifications_none, color: Colors.white),
                ]),
                const SizedBox(height: 18),
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Bonjour ${Session.firstName} !', style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 6),
                      const Text('Prenez soin de vos proches,\nmême à distance.', style: TextStyle(color: Colors.white, fontSize: 14, height: 1.4)),
                    ]),
                  ),
                  const Column(children: [
                    TogoFlag(width: 40),
                    SizedBox(height: 4),
                    Text('Lomé, Togo', style: TextStyle(color: Colors.white, fontSize: 12)),
                  ]),
                ]),
              ]),
            ),
          ]),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Payer un service', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              const SizedBox(height: 10),
              GridView.count(
                crossAxisCount: 3,
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 9,
                crossAxisSpacing: 9,
                childAspectRatio: 1.05,
                children: [
                  for (final s in services) _Tile(s.tileLabel, s.icon, s.color, () => _open(context, s.id)),
                  _Tile('Plus', Icons.more_horiz, C.navy, () => toast(context, 'Bientôt disponible')),
                ],
              ),
              const SizedBox(height: 18),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const Text('Vos derniers paiements', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                GestureDetector(
                  onTap: () => Session.tab.value = 1,
                  child: const Text('Voir tout ›', style: TextStyle(color: C.blue, fontSize: 12, fontWeight: FontWeight.w700)),
                ),
              ]),
              const SizedBox(height: 10),
              FutureBuilder<List<Map<String, dynamic>>>(
                future: Api.payments(),
                builder: (context, snap) {
                  if (snap.hasError) return Text('${snap.error}', style: const TextStyle(color: Colors.red));
                  if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                  if (snap.data!.isEmpty) return const Text('Aucun paiement pour le moment.', style: TextStyle(color: C.muted));
                  return Column(children: [for (final p in snap.data!.take(2)) PaymentRow(p)]);
                },
              ),
            ]),
          ),
        ),
      ]);

  void _open(BuildContext context, String id) {
    Session.serviceId = id;
    Navigator.push(context, MaterialPageRoute(builder: (_) => ServiceScreen(initial: id)));
  }
}

class _Tile extends StatelessWidget {
  const _Tile(this.label, this.icon, this.color, this.onTap);
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(13),
        child: Ink(
          decoration: cardDecoration(),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 6),
            Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, height: 1.15)),
          ]),
        ),
      );
}

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Historique', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            Expanded(
              child: FutureBuilder<List<Map<String, dynamic>>>(
                future: Api.payments(),
                builder: (context, snap) {
                  if (snap.hasError) return Text('${snap.error}');
                  if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                  if (snap.data!.isEmpty) return const Text('Aucun paiement pour le moment.', style: TextStyle(color: C.muted));
                  return ListView(children: [for (final p in snap.data!) PaymentRow(p)]);
                },
              ),
            ),
          ]),
        ),
      );
}

class SupportPage extends StatelessWidget {
  const SupportPage({super.key});

  @override
  Widget build(BuildContext context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Support', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: cardDecoration(),
              child: const Row(children: [
                Icon(Icons.chat_bubble_outline, color: C.green),
                SizedBox(width: 12),
                Expanded(child: Text('Une question ou un problème de paiement ? Écrivez-nous sur WhatsApp : +228 XX XX XX XX')),
              ]),
            ),
          ]),
        ),
      );
}
