import 'package:flutter/material.dart';
import '../api.dart';
import '../theme.dart';
import 'recap.dart';
import 'service.dart';

class RecipientScreen extends StatefulWidget {
  const RecipientScreen({super.key});
  @override
  State<RecipientScreen> createState() => _RecipientScreenState();
}

class _RecipientScreenState extends State<RecipientScreen> {
  static const relationships = ['Mère', 'Père', 'Frère / Sœur', 'Autre'];
  static const languages = ['Français', 'Éwé', 'Kabiyè', 'Kotokoli'];

  final name = TextEditingController();
  final phone = TextEditingController();
  final city = TextEditingController(text: 'Lomé');
  final ref = TextEditingController();
  final details = TextEditingController();
  final amount = TextEditingController();
  String relationship = 'Mère';
  String language = 'Français';
  Map<String, dynamic>? picked; // a saved recipient chosen with a chip
  bool loading = false;
  late Future<List<Map<String, dynamic>>> saved = Api.recipients();
  final Service service = serviceById(Session.serviceId);

  void _pick(Map<String, dynamic>? r) {
    setState(() {
      picked = r;
      if (r == null) {
        name.clear();
        phone.clear();
        ref.clear();
        return;
      }
      name.text = '${r['name']}';
      phone.text = '${r['phone']}';
      city.text = '${r['city']}';
      relationship = relationships.contains(r['relationship']) ? r['relationship'] as String : 'Autre';
      language = languages.contains(r['language']) ? r['language'] as String : 'Français';
      if (service.id == 'electricity' && r['meter_number'] != null) ref.text = '${r['meter_number']}';
    });
  }

  Future<void> _continue() async {
    final typedAmount = double.tryParse(amount.text.trim().replaceAll(',', '.'));
    if (name.text.trim().isEmpty || phone.text.trim().isEmpty || city.text.trim().isEmpty || ref.text.trim().isEmpty) {
      return toast(context, 'Veuillez remplir tous les champs.');
    }
    if (service.detailsLabel != null && details.text.trim().isEmpty) return toast(context, 'Veuillez remplir tous les champs.');
    if (service.fixedAmount == null && (typedAmount == null || typedAmount < 1)) return toast(context, 'Entrez un montant valide (1 € minimum).');

    setState(() => loading = true);
    try {
      final recipient = picked ??
          await Api.createRecipient({
            'name': name.text.trim(),
            'phone': phone.text.trim(),
            'city': city.text.trim(),
            'relationship': relationship,
            'meter_number': service.id == 'electricity' ? ref.text.trim() : null,
            'language': language,
          });
      Session.recipient = recipient;
      Session.serviceRef = ref.text.trim();
      Session.serviceDetails = service.detailsLabel == null ? null : details.text.trim();
      Session.amount = service.fixedAmount == null ? typedAmount : null;
      if (mounted) Navigator.push(context, MaterialPageRoute(builder: (_) => const RecapScreen()));
    } on ApiException catch (e) {
      if (mounted) toast(context, e.message);
    }
    if (mounted) setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) => FlowScaffold(
        title: 'Destinataire',
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          FutureBuilder<List<Map<String, dynamic>>>(
            future: saved,
            builder: (context, snap) {
              final list = snap.data ?? [];
              if (list.isEmpty) return const SizedBox.shrink();
              return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Destinataires enregistrés', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                Wrap(spacing: 8, children: [
                  for (final r in list)
                    ChoiceChip(label: Text('${r['name']} • ${r['city']}'), selected: picked?['id'] == r['id'], onSelected: (_) => _pick(r)),
                  if (picked != null) ActionChip(label: const Text('+ Nouveau'), onPressed: () => _pick(null)),
                ]),
                const SizedBox(height: 14),
              ]);
            },
          ),
          const Text('Qui reçoit ce paiement ?', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          AhoeField(label: 'Nom complet', controller: name, hint: 'Maman'),
          AhoeField(label: 'Téléphone (pour le SMS)', controller: phone, hint: '+228 90 00 00 00', keyboard: TextInputType.phone),
          AhoeField(label: 'Ville', controller: city),
          AhoeDropdown(key: ValueKey('rel$relationship'), label: 'Lien avec vous', value: relationship, items: relationships, onChanged: (v) => relationship = v),
          AhoeDropdown(key: ValueKey('lang$language'), label: 'Langue du SMS', value: language, items: languages, onChanged: (v) => language = v),
          const Divider(height: 24),
          Text(service.billTitle, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          AhoeField(label: service.refLabel, controller: ref, hint: service.refHint),
          if (service.detailsLabel != null) AhoeField(label: service.detailsLabel!, controller: details, hint: service.detailsHint),
          if (service.fixedAmount == null)
            AhoeField(label: 'Montant à payer (€)', controller: amount, hint: 'Ex : 40', keyboard: const TextInputType.numberWithOptions(decimal: true)),
          const SizedBox(height: 6),
          PrimaryButton('Continuer vers le paiement →', onPressed: _continue, loading: loading),
        ]),
      );
}
