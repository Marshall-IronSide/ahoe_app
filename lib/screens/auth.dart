import 'package:flutter/material.dart';
import '../api.dart';
import '../theme.dart';

class AuthHeader extends StatelessWidget {
  const AuthHeader({super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 28, 20, 30),
        child: const Column(children: [
          AhoeLogo(),
          SizedBox(height: 8),
          Text('Ahoé', style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w700)),
          SizedBox(height: 4),
          Text('Prenez soin de vos proches, même à distance.', style: TextStyle(color: Colors.white, fontSize: 12), textAlign: TextAlign.center),
        ]),
      );
}

Widget _sheet(Widget child) => Expanded(
      child: Container(
        width: double.infinity,
        decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
        child: SafeArea(top: false, child: SingleChildScrollView(padding: const EdgeInsets.all(20), child: child)),
      ),
    );

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final email = TextEditingController();
  final password = TextEditingController();
  bool loading = false;

  Future<void> _login() async {
    setState(() => loading = true);
    try {
      await Api.login(email.text.trim(), password.text);
    } on ApiException catch (e) {
      if (mounted) toast(context, e.message);
    }
    if (mounted) setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: C.navy,
        resizeToAvoidBottomInset: true,
        body: Column(children: [
          const AuthHeader(),
          _sheet(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Se connecter', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 14),
            AhoeField(label: 'E-mail', controller: email, hint: 'nom@exemple.com', keyboard: TextInputType.emailAddress),
            AhoeField(label: 'Mot de passe', controller: password, hint: 'Votre mot de passe', obscure: true),
            const Text('Mot de passe oublié ?', style: TextStyle(color: C.blue, fontWeight: FontWeight.w700, fontSize: 13)),
            const SizedBox(height: 14),
            PrimaryButton('Se connecter', onPressed: _login, loading: loading),
            const SizedBox(height: 14),
            Center(
              child: GestureDetector(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SignupScreen())),
                child: const Text.rich(TextSpan(text: 'Pas encore de compte ? ', children: [
                  TextSpan(text: 'Créer un compte', style: TextStyle(color: C.blue, fontWeight: FontWeight.w700)),
                ])),
              ),
            ),
            const SizedBox(height: 26),
            const Center(child: Text('ou continuer avec', style: TextStyle(color: C.muted, fontSize: 12))),
            const SizedBox(height: 10),
            // TODO: add the official Google logo + real Google sign-in later
            PrimaryButton('Compte Google', outlined: true, onPressed: () => toast(context, 'Bientôt disponible')),
          ])),
        ]),
      );
}

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});
  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final name = TextEditingController();
  final email = TextEditingController();
  final phone = TextEditingController();
  final password = TextEditingController();
  final confirm = TextEditingController();
  bool loading = false;

  Future<void> _signup() async {
    if (name.text.trim().isEmpty || email.text.trim().isEmpty || phone.text.trim().isEmpty) {
      return toast(context, 'Veuillez remplir tous les champs.');
    }
    if (password.text != confirm.text) return toast(context, 'Les mots de passe ne correspondent pas.');
    setState(() => loading = true);
    try {
      await Api.register(name.text.trim(), email.text.trim(), phone.text.trim(), password.text);
      if (mounted) Navigator.pop(context); // the Gate already switched to the app underneath
      return;
    } on ApiException catch (e) {
      if (mounted) toast(context, e.message);
    }
    if (mounted) setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: C.navy,
        body: Column(children: [
          const AuthHeader(),
          _sheet(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Créer un compte', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 14),
            AhoeField(label: 'Nom complet', controller: name, hint: 'Votre nom'),
            AhoeField(label: 'E-mail', controller: email, hint: 'nom@exemple.com', keyboard: TextInputType.emailAddress),
            AhoeField(label: 'Téléphone', controller: phone, hint: 'Avec l’indicatif du pays', keyboard: TextInputType.phone),
            AhoeField(label: 'Mot de passe', controller: password, hint: '8 caractères minimum', obscure: true),
            AhoeField(label: 'Confirmer le mot de passe', controller: confirm, obscure: true),
            const SizedBox(height: 6),
            PrimaryButton('Créer mon compte', onPressed: _signup, loading: loading),
            const SizedBox(height: 14),
            Center(
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: const Text.rich(TextSpan(text: 'Déjà inscrit ? ', children: [
                  TextSpan(text: 'Se connecter', style: TextStyle(color: C.blue, fontWeight: FontWeight.w700)),
                ])),
              ),
            ),
          ])),
        ]),
      );
}
