import 'package:flutter/material.dart';
import 'api.dart';
import 'art.dart';

/// Colors taken from the mockup.
class C {
  static const navy = Color(0xFF053366);
  static const blue = Color(0xFF0866C6);
  static const green = Color(0xFF0B8A43);
  static const yellow = Color(0xFFF7B928);
  static const bg = Color(0xFFF4F7FC);
  static const text = Color(0xFF0B1F3F);
  static const muted = Color(0xFF56657C);
  static const border = Color(0xFFE6EBF3);
}

ThemeData buildTheme() => ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: C.navy, primary: C.navy),
      scaffoldBackgroundColor: Colors.white,
      textTheme: ThemeData.light().textTheme.apply(bodyColor: C.text, displayColor: C.text),
    );

// ---------- small helpers ----------

double toD(dynamic v) => double.parse(v.toString()); // Laravel sends decimals as text ("25.00")

String eur(dynamic v) {
  final d = toD(v);
  final s = d == d.roundToDouble() ? d.toInt().toString() : d.toStringAsFixed(2).replaceAll('.', ',');
  return '$s €';
}

String fcfa(num v) {
  final s = v.round().toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write('\u00A0');
    b.write(s[i]);
  }
  return '$b FCFA';
}

String fmtDate(String iso, {bool time = false}) {
  final d = DateTime.parse(iso).toLocal();
  const m = ['janv.', 'févr.', 'mars', 'avr.', 'mai', 'juin', 'juil.', 'août', 'sept.', 'oct.', 'nov.', 'déc.'];
  final base = '${d.day} ${m[d.month - 1]} ${d.year}';
  if (!time) return base;
  return '$base – ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
}

void toast(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

BoxDecoration cardDecoration({Color color = Colors.white, Color? borderColor}) => BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(13),
      border: Border.all(color: borderColor ?? C.border),
      boxShadow: const [BoxShadow(color: Color(0x0F0B1F3F), blurRadius: 8, offset: Offset(0, 2))],
    );

// ---------- shared widgets ----------

class TogoFlag extends StatelessWidget {
  const TogoFlag({super.key, this.width = 36});
  final double width;

  @override
  Widget build(BuildContext context) {
    final h = width * 0.6;
    final stripe = h / 5;
    return ClipRRect(
      borderRadius: BorderRadius.circular(3),
      child: SizedBox(
        width: width,
        height: h,
        child: Stack(children: [
          Column(children: [
            for (final c in const [C.green, C.yellow, C.green, C.yellow, C.green]) Container(height: stripe, color: c),
          ]),
          Container(
            width: stripe * 3,
            height: stripe * 3,
            color: const Color(0xFFD21034),
            child: Icon(Icons.star, color: Colors.white, size: stripe * 2),
          ),
        ]),
      ),
    );
  }
}

class AhoeLogo extends StatelessWidget {
  const AhoeLogo({super.key});

  @override
  Widget build(BuildContext context) => const AhoeMark(size: 44);
}

class PrimaryButton extends StatelessWidget {
  const PrimaryButton(this.label, {super.key, required this.onPressed, this.loading = false, this.color = C.green, this.outlined = false});
  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final Color color;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(13));
    final child = loading
        ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
        : Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700));
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: outlined
          ? OutlinedButton(
              onPressed: loading ? null : onPressed,
              style: OutlinedButton.styleFrom(shape: shape, foregroundColor: C.navy, side: const BorderSide(color: C.border)),
              child: Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
            )
          : ElevatedButton(
              onPressed: loading ? null : onPressed,
              style: ElevatedButton.styleFrom(backgroundColor: color, foregroundColor: Colors.white, shape: shape, elevation: 0),
              child: child,
            ),
    );
  }
}

class AhoeField extends StatelessWidget {
  const AhoeField({super.key, required this.label, required this.controller, this.hint, this.obscure = false, this.keyboard});
  final String label;
  final TextEditingController controller;
  final String? hint;
  final bool obscure;
  final TextInputType? keyboard;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          TextField(
            controller: controller,
            obscureText: obscure,
            keyboardType: keyboard,
            decoration: InputDecoration(
              hintText: hint,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFCBD5E4))),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFCBD5E4))),
            ),
          ),
        ]),
      );
}

class AhoeDropdown extends StatelessWidget {
  const AhoeDropdown({super.key, required this.label, required this.value, required this.items, required this.onChanged});
  final String label;
  final String value;
  final List<String> items;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          DropdownButtonFormField<String>(
            initialValue: value,
            items: [for (final i in items) DropdownMenuItem(value: i, child: Text(i))],
            onChanged: (v) => onChanged(v ?? value),
            decoration: InputDecoration(
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFCBD5E4))),
            ),
          ),
        ]),
      );
}

/// Bottom bar shown on every screen after login.
class AhoeNav extends StatelessWidget {
  const AhoeNav({super.key});

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
        valueListenable: Session.tab,
        builder: (context, index, _) => NavigationBar(
          backgroundColor: Colors.white,
          indicatorColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          height: 66,
          selectedIndex: index,
          onDestinationSelected: (i) {
            Session.tab.value = i;
            Navigator.of(context).popUntil((r) => r.isFirst); // back to the main screen
          },
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home, color: C.blue), label: 'Accueil'),
            NavigationDestination(icon: Icon(Icons.schedule), selectedIcon: Icon(Icons.schedule, color: C.blue), label: 'Historique'),
            NavigationDestination(icon: Icon(Icons.headset_mic_outlined), selectedIcon: Icon(Icons.headset_mic, color: C.blue), label: 'Support'),
            NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person, color: C.blue), label: 'Profil'),
          ],
        ),
      );
}

/// Navy bar + white rounded sheet + bottom bar. Used by every payment screen.
class FlowScaffold extends StatelessWidget {
  const FlowScaffold({super.key, required this.title, required this.child, this.actions});
  final String title;
  final Widget child;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    final typing = MediaQuery.of(context).viewInsets.bottom > 0; // keyboard is open
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: C.navy,
        foregroundColor: Colors.white,
        surfaceTintColor: C.navy,
        centerTitle: true,
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
        actions: actions,
      ),
      // Navy sits only behind the rounded top corners; the white sheet fills everything else.
      body: Container(
        color: C.navy,
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
          child: SingleChildScrollView(padding: const EdgeInsets.all(18), child: child),
        ),
      ),
      bottomNavigationBar: typing ? null : const AhoeNav(),
    );
  }
}
