// ignore_for_file: prefer_const_constructors
import 'package:flutter/material.dart';
import '../api.dart';
import '../theme.dart';
import 'famille_plus.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  String get initials {
    final parts = '${Session.user?['name'] ?? ''}'.trim().split(' ').where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    return parts.take(2).map((p) => p[0].toUpperCase()).join();
  }

  Future<void> _logout(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('Se déconnecter ?'),
        content: Text('Vous devrez vous reconnecter pour utiliser Ahoé.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text('Annuler')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: Text('Se déconnecter')),
        ],
      ),
    );
    if (ok == true) await Api.logout();
  }

  @override
  Widget build(BuildContext context) {
    final u = Session.user ?? {};
    return Column(children: [
      // ---- header ----
      Container(
        width: double.infinity,
        padding: EdgeInsets.fromLTRB(18, MediaQuery.of(context).padding.top + 18, 18, 24),
        decoration: BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF053366), Color(0xFF0A4A86)]),
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
        ),
        child: Column(children: [
          CircleAvatar(
            radius: 38,
            backgroundColor: C.yellow,
            child: Text(initials, style: TextStyle(color: C.navy, fontSize: 28, fontWeight: FontWeight.w800)),
          ),
          SizedBox(height: 12),
          Text('${u['name']}', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700)),
          SizedBox(height: 4),
          Text('${u['email']}', style: TextStyle(color: Colors.white70, fontSize: 13)),
          Text('${u['phone'] ?? ''}', style: TextStyle(color: Colors.white70, fontSize: 13)),
          if (Session.isPremium) ...[
            SizedBox(height: 10),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(color: C.yellow, borderRadius: BorderRadius.circular(14)),
              child: Text('★ Famille+', style: TextStyle(color: C.navy, fontWeight: FontWeight.w800, fontSize: 12)),
            ),
          ],
        ]),
      ),
      Expanded(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            // ---- stats ----
            FutureBuilder<List<dynamic>>(
              future: Future.wait<dynamic>([Api.payments(), Api.recipients()]),
              builder: (context, snap) {
                final payments = snap.hasData ? snap.data![0] as List : [];
                final recipients = snap.hasData ? snap.data![1] as List : [];
                final total = payments.fold<double>(0, (sum, p) => sum + toD((p as Map)['total_eur']));
                final ready = snap.hasData;
                return Row(children: [
                  _Stat(ready ? '${payments.length}' : '…', 'Paiements'),
                  SizedBox(width: 10),
                  _Stat(ready ? eur(total) : '…', 'Total envoyé'),
                  SizedBox(width: 10),
                  _Stat(ready ? '${recipients.length}' : '…', 'Proches'),
                ]);
              },
            ),
            SizedBox(height: 14),
            // ---- Famille+ ----
            if (Session.isPremium)
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(14),
                decoration: BoxDecoration(color: Color(0xFFE3F6E9), borderRadius: BorderRadius.circular(13)),
                child: Row(children: [
                  Icon(Icons.verified, color: C.green),
                  SizedBox(width: 10),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Famille+ actif', style: TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF08763A))),
                      Text('0 € de frais sur tous vos paiements', style: TextStyle(fontSize: 12, color: Color(0xFF08763A))),
                    ]),
                  ),
                ]),
              )
            else
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(14),
                decoration: BoxDecoration(color: Color(0xFFFFF8E1), border: Border.all(color: C.yellow, width: 2), borderRadius: BorderRadius.circular(13)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Passez à Famille+', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                  SizedBox(height: 2),
                  Text('0 € de frais de paiement • 3 € / mois', style: TextStyle(fontSize: 12, color: C.muted)),
                  SizedBox(height: 10),
                  PrimaryButton('Découvrir Famille+', onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => FamillePlusScreen(standalone: true)))),
                ]),
              ),
            SizedBox(height: 14),
            // ---- menu ----
            Container(
              decoration: cardDecoration(),
              child: Column(children: [
                _MenuRow(Icons.person_outline, 'Modifier mes informations', () => Navigator.push(context, MaterialPageRoute(builder: (_) => EditProfileScreen()))),
                Divider(height: 1),
                _MenuRow(Icons.people_outline, 'Mes destinataires', () => Navigator.push(context, MaterialPageRoute(builder: (_) => RecipientsScreen()))),
                Divider(height: 1),
                _MenuRow(Icons.headset_mic_outlined, 'Aide et support', () => Session.tab.value = 2),
                Divider(height: 1),
                _MenuRow(Icons.description_outlined, 'Conditions d’utilisation', () => toast(context, 'Bientôt disponible')),
              ]),
            ),
            SizedBox(height: 16),
            PrimaryButton('Se déconnecter', outlined: true, onPressed: () => _logout(context)),
            SizedBox(height: 10),
            Center(child: Text('Ahoé • version démo 0.1', style: TextStyle(color: C.muted, fontSize: 11))),
          ]),
        ),
      ),
    ]);
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.value, this.label);
  final String value, label;

  @override
  Widget build(BuildContext context) => Expanded(
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 12),
          decoration: cardDecoration(),
          child: Column(children: [
            Text(value, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: C.navy)),
            SizedBox(height: 2),
            Text(label, style: TextStyle(fontSize: 11, color: C.muted)),
          ]),
        ),
      );
}

class _MenuRow extends StatelessWidget {
  const _MenuRow(this.icon, this.label, this.onTap);
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
        onTap: onTap,
        leading: Icon(icon, color: C.navy),
        title: Text(label, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        trailing: Icon(Icons.chevron_right, color: C.muted),
      );
}

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});
  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final name = TextEditingController(text: '${Session.user?['name'] ?? ''}');
  late final phone = TextEditingController(text: '${Session.user?['phone'] ?? ''}');
  bool loading = false;

  Future<void> _save() async {
    if (name.text.trim().isEmpty || phone.text.trim().isEmpty) return toast(context, 'Veuillez remplir tous les champs.');
    setState(() => loading = true);
    try {
      await Api.updateProfile(name.text.trim(), phone.text.trim());
      if (mounted) {
        toast(context, 'Informations enregistrées');
        Navigator.pop(context);
      }
      return;
    } on ApiException catch (e) {
      if (mounted) toast(context, e.message);
    }
    if (mounted) setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) => FlowScaffold(
        title: 'Mes informations',
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          AhoeField(label: 'Nom complet', controller: name),
          AhoeField(label: 'Téléphone', controller: phone, keyboard: TextInputType.phone),
          Text('E-mail', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
          SizedBox(height: 4),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(13),
            decoration: BoxDecoration(color: C.bg, borderRadius: BorderRadius.circular(10)),
            child: Text('${Session.user?['email']}', style: TextStyle(color: C.muted)),
          ),
          SizedBox(height: 4),
          Text('L’e-mail ne peut pas être modifié.', style: TextStyle(fontSize: 11, color: C.muted)),
          SizedBox(height: 18),
          PrimaryButton('Enregistrer', onPressed: _save, loading: loading),
        ]),
      );
}

class RecipientsScreen extends StatelessWidget {
  const RecipientsScreen({super.key});

  @override
  Widget build(BuildContext context) => FlowScaffold(
        title: 'Mes destinataires',
        child: FutureBuilder<List<Map<String, dynamic>>>(
          future: Api.recipients(),
          builder: (context, snap) {
            if (snap.hasError) return Text('${snap.error}', style: TextStyle(color: Colors.red));
            if (!snap.hasData) return Center(child: CircularProgressIndicator());
            if (snap.data!.isEmpty) return Text('Aucun destinataire pour le moment. Ils sont enregistrés lors de votre premier paiement.', style: TextStyle(color: C.muted));
            return Column(children: [
              for (final r in snap.data!)
                Container(
                  width: double.infinity,
                  margin: EdgeInsets.only(bottom: 8),
                  padding: EdgeInsets.all(12),
                  decoration: cardDecoration(),
                  child: Row(children: [
                    CircleAvatar(backgroundColor: C.bg, child: Text('${r['name']}'.isEmpty ? '?' : '${r['name']}'[0].toUpperCase(), style: TextStyle(color: C.navy, fontWeight: FontWeight.w800))),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('${r['name']}', style: TextStyle(fontWeight: FontWeight.w700)),
                        Text('${r['city']} • ${r['phone']}', style: TextStyle(color: C.muted, fontSize: 12)),
                        Text('${r['relationship'] ?? ''} • SMS en ${r['language'] ?? 'Français'}', style: TextStyle(color: C.muted, fontSize: 12)),
                      ]),
                    ),
                  ]),
                ),
            ]);
          },
        ),
      );
}
