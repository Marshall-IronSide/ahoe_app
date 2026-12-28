import 'package:flutter/material.dart';
import 'api.dart';
import 'theme.dart';
import 'screens/auth.dart';
import 'screens/home.dart';

void main() => runApp(const AhoeApp());

class AhoeApp extends StatelessWidget {
  const AhoeApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Ahoé',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: const Gate(),
      );
}

/// Decides what to show first: login screen or the app.
class Gate extends StatefulWidget {
  const Gate({super.key});
  @override
  State<Gate> createState() => _GateState();
}

class _GateState extends State<Gate> {
  bool loading = true;

  @override
  void initState() {
    super.initState();
    Api.restore().whenComplete(() {
      if (mounted) setState(() => loading = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(backgroundColor: C.navy, body: Center(child: AhoeLogo()));
    }
    return ValueListenableBuilder<bool>(
      valueListenable: Session.loggedIn,
      builder: (context, loggedIn, _) => loggedIn ? const Shell() : const LoginScreen(),
    );
  }
}
