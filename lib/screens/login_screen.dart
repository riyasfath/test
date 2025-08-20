// import 'dart:ui' show lerpDouble;
// import 'package:flutter/material.dart';
//
// import '../services/auth_service.dart';
// import '../utils/validators.dart';
// import 'SignupScreen.dart';
// import 'home_selector_screen.dart';
//
// class AppColours {
//   static const Color primary = Color(0xFF0F4C81);
//   static const Color waveLight = Color(0xFFB9E1FF);
//   static const Color waveMid = Color(0xFF6DB7FF);
//   static const Color waveDeep = Color(0xFF1D6ED1);
//   static const Color fieldBorder = Color(0xFFE5E7EB);
//   static const Color label = Color(0xFF6B7280);
//   static const Color headline = Color(0xFF111827);
// }
//
// class LoginScreen extends StatefulWidget {
//   const LoginScreen({super.key});
//   @override
//   State<LoginScreen> createState() => _LoginScreenState();
// }
//
// class _LoginScreenState extends State<LoginScreen>
//     with SingleTickerProviderStateMixin {
//   final _formKey = GlobalKey<FormState>();
//   final _email = TextEditingController();
//   final _pw = TextEditingController();
//   bool _hide = true;
//   bool _loading = false;
//
//   @override
//   void dispose() {
//     _email.dispose();
//     _pw.dispose();
//     super.dispose();
//   }
//
//   void _snack(String m) =>
//       ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
//
//   Future<void> _doLogin() async {
//     if (!_formKey.currentState!.validate()) return;
//     setState(() => _loading = true);
//     final err = await AuthService.login(_email.text.trim(), _pw.text);
//     if (!mounted) return;
//     setState(() => _loading = false);
//     if (err != null) {
//       _snack(err);
//       return;
//     }
//     Navigator.of(context).pushAndRemoveUntil(
//       MaterialPageRoute(builder: (_) => const HomeSelectorScreen()),
//           (r) => false,
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final mq = MediaQuery.of(context);
//     final kbOpen = mq.viewInsets.bottom > 0;
//
//     return Scaffold(
//       backgroundColor: Colors.white,
//       // allow layout to adjust when keyboard opens
//       resizeToAvoidBottomInset: true,
//       body: LayoutBuilder(
//         builder: (context, c) {
//           final w = c.maxWidth;
//           final h = c.maxHeight;
//
//           // Responsive sizes/offsets (smoothly animate when keyboard opens)
//           final headerHeight = 260.0; // top curved painter height
//           final contentTopY = lerpDouble(138, 88, kbOpen ? 1 : 0)!; // “Hello…”
//           final tankHeight =
//           lerpDouble(180, 120, kbOpen ? 1 : 0)!; // shrink on keyboard
//           final cardWidth = w.clamp(320, 430).toDouble();
//
//           return Stack(
//             children: [
//               // Top curved header
//               SizedBox(
//                 height: headerHeight,
//                 width: double.infinity,
//                 child: CustomPaint(painter: _TopCurvePainter()),
//               ),
//
//               // Bottom waves (stay put; keyboard may cover them, that’s ok)
//               Align(
//                 alignment: Alignment.bottomCenter,
//                 child: SizedBox(
//                   height: 140,
//                   width: double.infinity,
//                   child: CustomPaint(painter: _BottomWavesPainter()),
//                 ),
//               ),
//
//               // Scroll view only when keyboard is open (prevents overflow but
//               // keeps the non-scrollable Figma feel otherwise)
//               Positioned.fill(
//                 child: SingleChildScrollView(
//                   physics:
//                   kbOpen ? const AlwaysScrollableScrollPhysics() : const NeverScrollableScrollPhysics(),
//                   padding: EdgeInsets.only(bottom: mq.viewInsets.bottom),
//                   child: ConstrainedBox(
//                     constraints: BoxConstraints(minHeight: h),
//                     child: SafeArea(
//                       bottom: false,
//                       child: Column(
//                         children: [
//                           // “Hello / Welcome Back” at an exact visual offset
//                           SizedBox(height: contentTopY),
//                           const Text(
//                             'Hello',
//                             style: TextStyle(
//                               fontSize: 20,
//                               fontWeight: FontWeight.w700,
//                               color: AppColours.headline,
//                             ),
//                           ),
//                           const SizedBox(height: 6),
//                           const Text(
//                             'Welcome Back',
//                             style: TextStyle(
//                               fontSize: 12,
//                               fontWeight: FontWeight.w500,
//                               color: AppColours.label,
//                             ),
//                           ),
//
//                           // Tank image (shrinks with keyboard)
//                           AnimatedContainer(
//                             duration: const Duration(milliseconds: 220),
//                             curve: Curves.easeOut,
//                             padding:
//                             const EdgeInsets.only(top: 16.0, bottom: 8.0),
//                             child: Image.asset(
//                               'assets/images/tank.png',
//                               height: tankHeight,
//                               fit: BoxFit.contain,
//                             ),
//                           ),
//
//                           // Card with fields + button
//                           SizedBox(
//                             width: cardWidth,
//                             child: Padding(
//                               padding:
//                               const EdgeInsets.symmetric(horizontal: 16.0),
//                               child: _LoginCard(
//                                 formKey: _formKey,
//                                 email: _email,
//                                 pw: _pw,
//                                 hide: _hide,
//                                 loading: _loading,
//                                 onToggleHide: () =>
//                                     setState(() => _hide = !_hide),
//                                 onSubmit: _doLogin,
//                               ),
//                             ),
//                           ),
//
//                           // spacer to keep bottom waves visible when no keyboard
//                           SizedBox(height: kbOpen ? 16 : 160),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ),
//               ),
//             ],
//           );
//         },
//       ),
//     );
//   }
// }
//
// class _LoginCard extends StatelessWidget {
//   const _LoginCard({
//     required GlobalKey<FormState> formKey,
//     required TextEditingController email,
//     required TextEditingController pw,
//     required bool hide,
//     required bool loading,
//     required VoidCallback onToggleHide,
//     required VoidCallback onSubmit,
//   })  : _formKey = formKey,
//         _email = email,
//         _pw = pw,
//         _hide = hide,
//         _loading = loading,
//         _onToggleHide = onToggleHide,
//         _onSubmit = onSubmit;
//
//   final GlobalKey<FormState> _formKey;
//   final TextEditingController _email;
//   final TextEditingController _pw;
//   final bool _hide;
//   final bool _loading;
//   final VoidCallback _onToggleHide;
//   final VoidCallback _onSubmit;
//
//   InputDecoration _field(String label, {Widget? prefix, Widget? suffix}) {
//     return InputDecoration(
//       labelText: label,
//       labelStyle: const TextStyle(color: AppColours.label, fontSize: 12),
//       prefixIcon: prefix,
//       suffixIcon: suffix,
//       filled: true,
//       fillColor: Colors.white,
//       contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
//       enabledBorder: OutlineInputBorder(
//         borderSide: const BorderSide(color: AppColours.fieldBorder),
//         borderRadius: BorderRadius.circular(8),
//       ),
//       focusedBorder: OutlineInputBorder(
//         borderSide: const BorderSide(color: AppColours.primary),
//         borderRadius: BorderRadius.circular(8),
//       ),
//       errorBorder: OutlineInputBorder(
//         borderSide: BorderSide(color: Colors.redAccent),
//         borderRadius: BorderRadius.circular(8),
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Card(
//       elevation: 2,
//       surfaceTintColor: Colors.white,
//       shadowColor: Colors.black12,
//       margin: EdgeInsets.zero,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       child: Padding(
//         padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
//         child: Form(
//           key: _formKey,
//           child: Column(
//             children: [
//               Align(
//                 alignment: Alignment.centerLeft,
//                 child: Text(
//                   'User Name',
//                   style: const TextStyle(
//                     fontSize: 12,
//                     color: AppColours.label,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 6),
//               TextFormField(
//                 controller: _email,
//                 validator: Validators.email,
//                 keyboardType: TextInputType.emailAddress,
//                 decoration: _field(
//                   'Enter User Name',
//                   prefix: const Icon(Icons.person_outline),
//                 ),
//               ),
//               const SizedBox(height: 14),
//               Align(
//                 alignment: Alignment.centerLeft,
//                 child: Text(
//                   'Password',
//                   style: const TextStyle(
//                     fontSize: 12,
//                     color: AppColours.label,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 6),
//               TextFormField(
//                 controller: _pw,
//                 validator: Validators.password,
//                 obscureText: _hide,
//                 decoration: _field(
//                   '••••••',
//                   prefix: const Icon(Icons.lock_outline),
//                   suffix: IconButton(
//                     tooltip: _hide ? 'Show' : 'Hide',
//                     icon: Icon(_hide ? Icons.visibility : Icons.visibility_off),
//                     onPressed: _onToggleHide,
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 18),
//               SizedBox(
//                 width: double.infinity,
//                 height: 44,
//                 child: ElevatedButton(
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: AppColours.primary,
//                     foregroundColor: Colors.white,
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(8),
//                     ),
//                     elevation: 0,
//                   ),
//                   onPressed: _loading ? null : _onSubmit,
//                   child: _loading
//                       ? const SizedBox(
//                     width: 18,
//                     height: 18,
//                     child: CircularProgressIndicator(strokeWidth: 2),
//                   )
//                       : const Text('Login', style: TextStyle(fontSize: 15)),
//                 ),
//               ),
//               const SizedBox(height: 8),
//               TextButton(
//                 onPressed: () {
//                   Navigator.of(context).push(
//                     MaterialPageRoute(builder: (_) => const SignupScreen()),
//                   );
//                 },
//                 child: const Text("Don't have an account? Sign up"),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// /// Painter for the top curved header matching your Figma
// class _TopCurvePainter extends CustomPainter {
//   @override
//   void paint(Canvas canvas, Size size) {
//     final h = size.height, w = size.width;
//     final bg = Paint()..color = Colors.white;
//     canvas.drawRect(Rect.fromLTWH(0, 0, w, h), bg);
//
//     final deep = Paint()..color = AppColours.waveDeep;
//     final mid = Paint()..color = AppColours.waveMid.withOpacity(0.9);
//
//     final p = Path()
//       ..moveTo(0, h * 0.70)
//       ..quadraticBezierTo(w * 0.25, h * 0.48, w * 0.52, h * 0.58)
//       ..quadraticBezierTo(w * 0.78, h * 0.70, w, h * 0.46)
//       ..lineTo(w, 0)
//       ..lineTo(0, 0)
//       ..close();
//     canvas.drawPath(p, deep);
//
//     final p2 = Path()
//       ..moveTo(0, h * 0.52)
//       ..quadraticBezierTo(w * 0.22, h * 0.34, w * 0.52, h * 0.40)
//       ..quadraticBezierTo(w * 0.78, h * 0.48, w, h * 0.30)
//       ..lineTo(w, 0)
//       ..lineTo(0, 0)
//       ..close();
//     canvas.drawPath(p2, mid);
//   }
//
//   @override
//   bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
// }
//
// /// Painter for layered bottom waves
// class _BottomWavesPainter extends CustomPainter {
//   @override
//   void paint(Canvas canvas, Size size) {
//     final w = size.width, h = size.height;
//
//     Path wave(double y, double amp, double shift) {
//       final p = Path()..moveTo(0, y);
//       for (int i = 0; i < 4; i++) {
//         final x1 = w * (i + 0.25) / 4;
//         final y1 = y - amp;
//         final x2 = w * (i + 0.75) / 4;
//         final y2 = y + amp;
//         final x = w * (i + 1) / 4;
//         p.cubicTo(x1 + shift, y1, x2 + shift, y2, x, y);
//       }
//       p.lineTo(w, h);
//       p.lineTo(0, h);
//       p.close();
//       return p;
//     }
//
//     canvas.drawPath(wave(h * 0.70, 14, 0), Paint()..color = AppColours.waveLight);
//     canvas.drawPath(
//         wave(h * 0.62, 18, 6), Paint()..color = AppColours.waveMid.withOpacity(0.85));
//     canvas.drawPath(wave(h * 0.50, 22, 12), Paint()..color = AppColours.waveDeep);
//   }
//
//   @override
//   bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
// }
//
