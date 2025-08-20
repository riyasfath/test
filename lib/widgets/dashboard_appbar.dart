// import 'dart:async';
// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import '../theme/app_theme.dart'; // uses AppColors
//
// /// App bar with curved bottom, date/time centered at the very bottom,
// /// and a settings icon tight to the bottom-right.
// class DashboardAppBar extends StatefulWidget implements PreferredSizeWidget {
//   const DashboardAppBar({
//     super.key,
//     this.height = 120,
//     required this.onSettings,
//   });
//
//   final double height;
//   final VoidCallback onSettings;
//
//   @override
//   Size get preferredSize => Size.fromHeight(height);
//
//   @override
//   State<DashboardAppBar> createState() => _DashboardAppBarState();
// }
//
// class _DashboardAppBarState extends State<DashboardAppBar> {
//   late Timer _ticker;
//   DateTime _now = DateTime.now();
//
//   @override
//   void initState() {
//     super.initState();
//     _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
//       setState(() => _now = DateTime.now());
//     });
//   }
//
//   @override
//   void dispose() {
//     _ticker.cancel();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final date = DateFormat('dd/MM/yyyy').format(_now);
//     final time = DateFormat('h:mma').format(_now).toLowerCase();
//
//     return Material(
//       color: Colors.transparent,
//       child: SizedBox(
//         height: widget.height,
//         width: double.infinity,
//         child: Stack(
//           children: [
//             // gradient curved background
//             Positioned.fill(child: CustomPaint(painter: _AppBarCurvePainter())),
//
//             // date + time at bottom-center of app bar
//             Positioned(
//               bottom: 6, // push right onto the curve edge
//               left: 0,
//               right: 0,
//               child: DefaultTextStyle(
//                 style: const TextStyle(
//                   color: Colors.white,
//                   fontWeight: FontWeight.w600,
//                   fontSize: 12,
//                 ),
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Text(date),
//                     const SizedBox(width: 12),
//                     Text(time),
//                   ],
//                 ),
//               ),
//             ),
//
//             // settings button at bottom-right (tight to the curve)
//             Positioned(
//               bottom: 2,
//               right: 8,
//               child: IconButton(
//                 padding: EdgeInsets.zero,
//                 iconSize: 22,
//                 style: IconButton.styleFrom(
//                   tapTargetSize: MaterialTapTargetSize.shrinkWrap,
//                 ),
//                 onPressed: widget.onSettings,
//                 icon: const Icon(Icons.settings, color: Colors.white),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// class _AppBarCurvePainter extends CustomPainter {
//   @override
//   void paint(Canvas canvas, Size size) {
//     final w = size.width;
//     final h = size.height;
//
//     // Your gradient: #0099FF -> #005C99
//     final shader = const LinearGradient(
//       colors: [AppColors.primaryLight, AppColors.primaryDark],
//       begin: Alignment.topLeft,
//       end: Alignment.bottomRight,
//     ).createShader(Rect.fromLTWH(0, 0, w, h));
//
//     final paint = Paint()..shader = shader;
//
//     // Curve matched to your frame-12 look (responsive)
//     final p = Path()
//       ..moveTo(0, h * 0.62)
//       ..quadraticBezierTo(w * 0.20, h * 0.25, w * 0.50, h * 0.45)
//       ..quadraticBezierTo(w * 0.86, h * 0.76, w, h * 0.38)
//       ..lineTo(w, 0)
//       ..lineTo(0, 0)
//       ..close();
//
//     canvas.drawPath(p, paint);
//
//     // subtle highlight band (optional)
//     final sheen = Paint()
//       ..shader = const LinearGradient(
//         colors: [Colors.white24, Colors.transparent],
//         begin: Alignment.topLeft,
//         end: Alignment.bottomRight,
//       ).createShader(Rect.fromLTWH(0, 0, w, h));
//     final p2 = Path()
//       ..moveTo(0, h * 0.48)
//       ..quadraticBezierTo(w * 0.22, h * 0.18, w * 0.58, h * 0.32)
//       ..quadraticBezierTo(w * 0.90, h * 0.50, w, h * 0.24)
//       ..lineTo(w, 0)
//       ..lineTo(0, 0)
//       ..close();
//     canvas.drawPath(p2, sheen);
//   }
//
//   @override
//   bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
// }
