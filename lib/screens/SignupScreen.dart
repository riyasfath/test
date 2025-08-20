// import 'dart:ui' show lerpDouble;
// import 'package:flutter/material.dart';
// import '../services/auth_service.dart';
// import '../utils/validators.dart';
// import '../theme/app_theme.dart';            // colors + theme
// import 'home_selector_screen.dart';
//
// class SignupScreen extends StatefulWidget {
//   const SignupScreen({super.key});
//   @override
//   State<SignupScreen> createState() => _SignupScreenState();
// }
//
// class _SignupScreenState extends State<SignupScreen> {
//   final _formKey    = GlobalKey<FormState>();
//   final _userName   = TextEditingController();
//   final _password   = TextEditingController();
//   final _email      = TextEditingController();
//   final _storeName  = TextEditingController();
//   final _tankModel  = TextEditingController();
//   final _deviceId   = TextEditingController();
//   final _extenderId = TextEditingController();
//
//   bool _hide = true;
//   bool _loading = false;
//
//   @override
//   void dispose() {
//     _userName.dispose();
//     _password.dispose();
//     _email.dispose();
//     _storeName.dispose();
//     _tankModel.dispose();
//     _deviceId.dispose();
//     _extenderId.dispose();
//     super.dispose();
//   }
//
//   void _snack(String m) =>
//       ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
//
//   Future<void> _doSignup() async {
//     if (!_formKey.currentState!.validate()) return;
//     setState(() => _loading = true);
//     final err = await AuthService.signup(_email.text.trim(), _password.text);
//     if (!mounted) return;
//     setState(() => _loading = false);
//     if (err != null) return _snack(err);
//     Navigator.of(context).pushAndRemoveUntil(
//         MaterialPageRoute(builder: (_) => const HomeSelectorScreen()), (r) => false);
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final mq = MediaQuery.of(context);
//     final kb = mq.viewInsets.bottom;
//     final kbOpen = kb > 0;
//
//     // Figma: Frame12 ~ height 120, offset top:-12 left:-14
//     // We reproduce the *shape* responsively; title offset is tuned.
//     const headerHeight = 120.0;
//     final titleTop = lerpDouble(74, 52, kbOpen ? 1 : 0)!;
//
//     return Scaffold(
//       backgroundColor: Colors.white,
//       resizeToAvoidBottomInset: true,
//       body: LayoutBuilder(
//         builder: (context, c) {
//           final w = c.maxWidth;
//           final h = c.maxHeight;
//           final formWidth = w.clamp(320, 430).toDouble();
//
//           return Stack(
//             children: [
//               // Top gradient curve (Figma Frame 12)
//               const SizedBox(
//                 height: headerHeight + 24, // small extra to account for -12 offset
//                 width: double.infinity,
//                 child: _TopGradientCurve(),
//               ),
//
//               // Bottom waves
//               const Align(
//                 alignment: Alignment.bottomCenter,
//                 child: SizedBox(
//                   height: 140,
//                   width: double.infinity,
//                   child: _BottomWavesPaint(),
//                 ),
//               ),
//
//               // Scrollable content
//               Positioned.fill(
//                 child: SingleChildScrollView(
//                   padding: EdgeInsets.only(bottom: kb),
//                   physics: const AlwaysScrollableScrollPhysics(),
//                   child: ConstrainedBox(
//                     constraints: BoxConstraints(minHeight: h),
//                     child: SafeArea(
//                       bottom: false,
//                       child: Center(
//                         child: SizedBox(
//                           width: formWidth,
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.stretch,
//                             children: [
//                               SizedBox(height: titleTop),
//                               const Align(
//                                 alignment: Alignment.center,
//                                 child: Text('Create Account',
//                                     style: TextStyle(
//                                       fontSize: 18,
//                                       fontWeight: FontWeight.w600,
//                                       color: AppColors.headline,
//                                     )),
//                               ),
//                               const SizedBox(height: 12),
//
//                               Card(
//                                 elevation: 2,
//                                 margin: const EdgeInsets.symmetric(horizontal: 16),
//                                 shape: RoundedRectangleBorder(
//                                   borderRadius: BorderRadius.circular(12),
//                                 ),
//                                 child: Padding(
//                                   padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
//                                   child: Form(
//                                     key: _formKey,
//                                     child: Column(
//                                       children: [
//                                         _label('User Name'),
//                                         _box(),
//                                         _field(
//                                           controller: _userName,
//                                           hint: 'Enter User Name',
//                                           validator: (v) => (v==null || v.trim().isEmpty)
//                                               ? 'Enter user name' : null,
//                                           prefix: const Icon(Icons.person_outline),
//                                         ),
//                                         _gap(),
//
//                                         _label('Password'),
//                                         _box(),
//                                         _field(
//                                           controller: _password,
//                                           hint: '••••••',
//                                           validator: Validators.password,
//                                           obscure: _hide,
//                                           prefix: const Icon(Icons.lock_outline),
//                                           suffix: IconButton(
//                                             icon: Icon(_hide
//                                                 ? Icons.visibility
//                                                 : Icons.visibility_off),
//                                             onPressed: () =>
//                                                 setState(() => _hide = !_hide),
//                                           ),
//                                         ),
//                                         _gap(),
//
//                                         _label('Email'),
//                                         _box(),
//                                         _field(
//                                           controller: _email,
//                                           hint: 'Enter',
//                                           keyboard: TextInputType.emailAddress,
//                                           validator: Validators.email,
//                                           prefix: const Icon(Icons.email_outlined),
//                                         ),
//                                         _gap(),
//
//                                         _label('Store Name'),
//                                         _box(),
//                                         _field(
//                                           controller: _storeName,
//                                           hint: 'Enter Store Name',
//                                           validator: (v) => (v==null||v.trim().isEmpty)
//                                               ? 'Enter store name' : null,
//                                           prefix: const Icon(Icons.storefront),
//                                         ),
//                                         _gap(),
//
//                                         _label('Water Tank Model'),
//                                         _box(),
//                                         _field(
//                                           controller: _tankModel,
//                                           hint: 'Enter Tank Model',
//                                           validator: (v) => (v==null||v.trim().isEmpty)
//                                               ? 'Enter tank model' : null,
//                                           prefix: const Icon(Icons.water_drop_outlined),
//                                         ),
//                                         _gap(),
//
//                                         _label('Device Id'),
//                                         _box(),
//                                         Row(
//                                           children: [
//                                             Expanded(
//                                               child: _field(
//                                                 controller: _deviceId,
//                                                 hint: 'Scan Qr Code',
//                                                 readOnly: true,
//                                                 prefix: const Icon(Icons.qr_code_scanner),
//                                                 onTap: () { /* TODO: open scanner */ },
//                                               ),
//                                             ),
//                                             const SizedBox(width: 8),
//                                             IconButton(
//                                               tooltip: 'Scan',
//                                               onPressed: () {},
//                                               icon: const Icon(Icons.qr_code_scanner),
//                                             ),
//                                             TextButton(
//                                               onPressed: () {},
//                                               child: const Text('AddDevice'),
//                                             ),
//                                           ],
//                                         ),
//                                         _gap(),
//
//                                         _label('Extender Id'),
//                                         _box(),
//                                         Row(
//                                           children: [
//                                             Expanded(
//                                               child: _field(
//                                                 controller: _extenderId,
//                                                 hint: 'Scan Qr Code',
//                                                 readOnly: true,
//                                                 prefix: const Icon(Icons.qr_code_scanner),
//                                                 onTap: () {},
//                                               ),
//                                             ),
//                                             const SizedBox(width: 8),
//                                             IconButton(
//                                               tooltip: 'Scan',
//                                               onPressed: () {},
//                                               icon: const Icon(Icons.qr_code_scanner),
//                                             ),
//                                             TextButton(
//                                               onPressed: () {},
//                                               child: const Text('AddDevice'),
//                                             ),
//                                           ],
//                                         ),
//
//                                         const SizedBox(height: 18),
//                                         SizedBox(
//                                           width: double.infinity,
//                                           height: 44,
//                                           child: ElevatedButton(
//                                             style: ElevatedButton.styleFrom(
//                                               backgroundColor: AppColors.primaryDark,
//                                               foregroundColor: Colors.white,
//                                               shape: RoundedRectangleBorder(
//                                                 borderRadius: BorderRadius.circular(8),
//                                               ),
//                                               elevation: 0,
//                                             ),
//                                             onPressed: _loading ? null : _doSignup,
//                                             child: _loading
//                                                 ? const SizedBox(
//                                               height: 18, width: 18,
//                                               child: CircularProgressIndicator(strokeWidth: 2),
//                                             )
//                                                 : const Text('Sign Up'),
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                                 ),
//                               ),
//                               SizedBox(height: kbOpen ? 16 : 160),
//                             ],
//                           ),
//                         ),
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
//
//   // helpers
//   static const _lblStyle = TextStyle(
//       fontSize: 12, color: AppColors.label, fontWeight: FontWeight.w600);
//   Widget _label(String s) => Align(
//       alignment: Alignment.centerLeft, child: Text(s, style: _lblStyle));
//   Widget _gap() => const SizedBox(height: 14);
//   Widget _box() => const SizedBox(height: 6);
//
//   Widget _field({
//     required TextEditingController controller,
//     String? hint,
//     String? Function(String?)? validator,
//     TextInputType? keyboard,
//     bool obscure = false,
//     Widget? prefix,
//     Widget? suffix,
//     bool readOnly = false,
//     VoidCallback? onTap,
//   }) {
//     return TextFormField(
//       controller: controller,
//       validator: validator,
//       keyboardType: keyboard,
//       obscureText: obscure,
//       readOnly: readOnly,
//       onTap: onTap,
//       decoration: InputDecoration(
//         hintText: hint,
//         prefixIcon: prefix,
//         suffixIcon: suffix,
//       ),
//     );
//   }
// }
//
// /// Top gradient curve painter (matches Frame 12 style + gradient)
// class _TopGradientCurve extends StatelessWidget {
//   const _TopGradientCurve();
//
//   @override
//   Widget build(BuildContext context) {
//     return CustomPaint(painter: _TopCurvePainter());
//   }
// }
//
// class _TopCurvePainter extends CustomPainter {
//   @override
//   void paint(Canvas canvas, Size size) {
//     final w = size.width;
//     final h = size.height;
//
//     // Gradient: #0099FF -> #005C99
//     final shader = const LinearGradient(
//       colors: [AppColors.primaryLight, AppColors.primaryDark],
//       begin: Alignment.topLeft,
//       end: Alignment.bottomRight,
//     ).createShader(Rect.fromLTWH(0, 0, w, h));
//
//     final paint = Paint()..shader = shader;
//
//     // Path approximates Figma "444x120, top:-12 left:-14" wave
//     final p = Path()
//       ..moveTo(0, h * 0.65)
//       ..quadraticBezierTo(w * 0.22, h * 0.30, w * 0.52, h * 0.45)
//       ..quadraticBezierTo(w * 0.85, h * 0.70, w, h * 0.35)
//       ..lineTo(w, 0)
//       ..lineTo(0, 0)
//       ..close();
//
//     canvas.drawPath(p, paint);
//
//     // Optional inner lighter sheen like the Figma highlight
//     final sheen = Paint()
//       ..shader = const LinearGradient(
//         colors: [Colors.white24, Colors.transparent],
//         begin: Alignment.topLeft,
//         end: Alignment.bottomRight,
//       ).createShader(Rect.fromLTWH(0, 0, w, h));
//     final p2 = Path()
//       ..moveTo(0, h * 0.52)
//       ..quadraticBezierTo(w * 0.25, h * 0.22, w * 0.58, h * 0.34)
//       ..quadraticBezierTo(w * 0.88, h * 0.50, w, h * 0.26)
//       ..lineTo(w, 0)
//       ..lineTo(0, 0)
//       ..close();
//     canvas.drawPath(p2, sheen);
//   }
//
//   @override
//   bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
// }
//
// /// Bottom waves painter (same style as login)
// class _BottomWavesPaint extends StatelessWidget {
//   const _BottomWavesPaint();
//   @override
//   Widget build(BuildContext context) =>
//       CustomPaint(painter: _BottomWavesPainter());
// }
//
// class _BottomWavesPainter extends CustomPainter {
//   @override
//   void paint(Canvas canvas, Size size) {
//     final w = size.width, h = size.height;
//
//     Path wave(double y, double amp, double shift) {
//       final p = Path()..moveTo(0, y);
//       for (int i = 0; i < 4; i++) {
//         final x1 = w * (i + 0.25) / 4, y1 = y - amp;
//         final x2 = w * (i + 0.75) / 4, y2 = y + amp;
//         final x  = w * (i + 1) / 4;
//         p.cubicTo(x1 + shift, y1, x2 + shift, y2, x, y);
//       }
//       p
//         ..lineTo(w, h)
//         ..lineTo(0, h)
//         ..close();           // ✅ cascade on p, not on the void result
//       return p;
//     }
//
//     canvas.drawPath(wave(h * 0.70, 14, 0),  Paint()..color = AppColors.waveLight);
//     canvas.drawPath(wave(h * 0.62, 18, 6),  Paint()..color = AppColors.waveMid.withOpacity(0.85));
//     canvas.drawPath(wave(h * 0.50, 22, 12), Paint()..color = AppColors.waveDeep);
//   }
//
//   @override
//   bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
// }
//
