import 'package:flutter/material.dart';
import '../api.dart';
import '../theme.dart';
import 'recipient.dart';

class Service {
  const Service(
    this.id,
    this.tileLabel,
    this.title,
    this.subtitle,
    this.icon,
    this.color, {
    required this.billTitle, // title shown on the recap, card payment and receipt
    required this.refLabel, // label of the main reference field
    required this.refShort, // short label used on recap and receipt
    required this.refHint,
    this.detailsLabel, // optional second field (school name, pharmacy name...)
    this.detailsHint,
    this.fixedAmount, // demo bill; null = the user types the amount
  });
  final String id, tileLabel, title, subtitle, billTitle, refLabel, refShort, refHint;
  final String? detailsLabel, detailsHint;
  final double? fixedAmount;
  final IconData icon;
  final Color color;
}

const services = [
  Service('electricity', 'Électricité', 'Payer l’électricité', 'Facture CEET', Icons.bolt, Color(0xFFFFBF00),
      billTitle: 'Facture CEET', refLabel: 'Numéro de compteur CEET', refShort: 'N° compteur', refHint: '12345678', fixedAmount: 25),
  Service('water', 'Eau', 'Payer l’eau', '(Société togolaise des eaux)', Icons.water_drop, Color(0xFF0877DF),
      billTitle: 'Facture TdE', refLabel: 'Numéro d’abonné TdE', refShort: 'N° abonné', refHint: '123456789', fixedAmount: 12),
  Service('school', 'Scolarité', 'Payer la scolarité', '(École / Université)', Icons.school, Color(0xFF06356B),
      billTitle: 'Scolarité',
      refLabel: 'Matricule de l’élève ou étudiant',
      refShort: 'Matricule',
      refHint: '2026-0451',
      detailsLabel: 'École ou université',
      detailsHint: 'Ex : Collège Saint-Joseph'),
  Service('pharmacy', 'Pharmacie', 'Payer la pharmacie', '(Pharmacie locale)', Icons.local_hospital, Color(0xFFEE4458),
      billTitle: 'Pharmacie',
      refLabel: 'Référence de l’ordonnance ou facture',
      refShort: 'Référence',
      refHint: 'ORD-1024',
      detailsLabel: 'Nom de la pharmacie',
      detailsHint: 'Ex : Pharmacie du Marché'),
  Service('basket', 'Panier\nalimentaire', 'Payer un panier', '(Commerçant)', Icons.shopping_cart, Color(0xFFF7931E),
      billTitle: 'Panier alimentaire',
      refLabel: 'Référence de la commande',
      refShort: 'Commande',
      refHint: 'CMD-2048',
      detailsLabel: 'Nom du commerçant',
      detailsHint: 'Ex : Supermarché de Tokoin'),
];

Service serviceById(String? id) => services.firstWhere((s) => s.id == id, orElse: () => services.first);

class ServiceScreen extends StatefulWidget {
  const ServiceScreen({super.key, required this.initial});
  final String initial;
  @override
  State<ServiceScreen> createState() => _ServiceScreenState();
}

class _ServiceScreenState extends State<ServiceScreen> {
  late String selected = widget.initial;

  void _continue() {
    Session.serviceId = selected;
    Session.serviceRef = '';
    Session.serviceDetails = null;
    Session.amount = null;
    Navigator.push(context, MaterialPageRoute(builder: (_) => const RecipientScreen()));
  }

  @override
  Widget build(BuildContext context) => FlowScaffold(
        title: 'Choisir un service',
        actions: const [Padding(padding: EdgeInsets.only(right: 16), child: TogoFlag())],
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Quel service voulez-vous payer ?', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          for (final s in services)
            GestureDetector(
              onTap: () => setState(() => selected = s.id),
              child: Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: cardDecoration(
                  color: selected == s.id ? const Color(0xFFEAF3FF) : Colors.white,
                  borderColor: selected == s.id ? C.blue : null,
                ),
                child: Row(children: [
                  Icon(s.icon, color: s.color, size: 30),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(s.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                      Text(s.subtitle, style: const TextStyle(color: C.muted, fontSize: 12)),
                    ]),
                  ),
                  Icon(selected == s.id ? Icons.radio_button_checked : Icons.radio_button_off, color: selected == s.id ? C.blue : const Color(0xFF9AA8BD)),
                ]),
              ),
            ),
          const SizedBox(height: 10),
          PrimaryButton('Continuer →', onPressed: _continue),
        ]),
      );
}
