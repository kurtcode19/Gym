import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Bespoke geometric stroke icon set (24x24 grid, 1.75px uniform stroke)
/// designed specifically for Jay's Fitness Gym.
enum GymIconName {
  barbell,
  desk,
  members,
  floor,
  reports,
  directory,
  users,
  layers,
  calendar,
  calendarCheck,
  stopwatch,
  ticket,
  wallet,
  receipt,
  box,
  card,
  trendDown,
  wrench,
  settings,
  lock,
  info,
  checkIn,
  checkOut,
  userPlus,
  bagPlus,
  cloudUpload,
  restore,
  mail,
  bug,
  chevronRight,
  search,
  filter,
  plus,
  trash,
  edit,
  moreVert,
  close,
  clock,
  key,
  help,
}

class GymIcon extends StatelessWidget {
  final GymIconName icon;
  final double size;
  final Color color;
  final double strokeWidth;

  const GymIcon(
    this.icon, {
    super.key,
    this.size = 20,
    this.color = const Color(0xFF0D1117),
    this.strokeWidth = 1.75,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _GymIconPainter(
          icon: icon,
          color: color,
          strokeWidth: strokeWidth,
        ),
      ),
    );
  }
}

class _GymIconPainter extends CustomPainter {
  final GymIconName icon;
  final Color color;
  final double strokeWidth;

  _GymIconPainter({
    required this.icon,
    required this.color,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24.0;
    canvas.save();
    canvas.scale(s, s);

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    switch (icon) {
      case GymIconName.barbell:
        // Clean Olympic barbell with inner & outer plates
        canvas.drawLine(const Offset(2, 12), const Offset(22, 12), paint);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(4, 7, 2.8, 10),
            const Radius.circular(1),
          ),
          paint,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(17.2, 7, 2.8, 10),
            const Radius.circular(1),
          ),
          paint,
        );
        canvas.drawLine(const Offset(2, 9.5), const Offset(2, 14.5), paint);
        canvas.drawLine(const Offset(22, 9.5), const Offset(22, 14.5), paint);
        break;

      case GymIconName.desk:
        // Architectural 3-pane dashboard layout
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(3, 3, 18, 7.5),
            const Radius.circular(2),
          ),
          paint,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(3, 13.5, 7.5, 7.5),
            const Radius.circular(2),
          ),
          paint,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(13.5, 13.5, 7.5, 7.5),
            const Radius.circular(2),
          ),
          paint,
        );
        break;

      case GymIconName.members:
        // Membership pass card
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(2.5, 4.5, 19, 15),
            const Radius.circular(2.5),
          ),
          paint,
        );
        canvas.drawCircle(const Offset(8.5, 10.5), 2, paint);
        canvas.drawArc(
          const Rect.fromLTWH(5.5, 13.5, 6, 4),
          math.pi,
          math.pi,
          false,
          paint,
        );
        canvas.drawLine(const Offset(14, 10), const Offset(18.5, 10), paint);
        canvas.drawLine(const Offset(14, 14), const Offset(17, 14), paint);
        break;

      case GymIconName.floor:
      case GymIconName.checkIn:
        // Doorway + entry arrow
        final door = Path()
          ..moveTo(14, 4)
          ..lineTo(18.5, 4)
          ..quadraticBezierTo(20, 4, 20, 5.5)
          ..lineTo(20, 18.5)
          ..quadraticBezierTo(20, 20, 18.5, 20)
          ..lineTo(14, 20);
        canvas.drawPath(door, paint);
        canvas.drawLine(const Offset(3.5, 12), const Offset(14.5, 12), paint);
        final arrow = Path()
          ..moveTo(11, 8.5)
          ..lineTo(14.5, 12)
          ..lineTo(11, 15.5);
        canvas.drawPath(arrow, paint);
        break;

      case GymIconName.checkOut:
        final door = Path()
          ..moveTo(10, 4)
          ..lineTo(5.5, 4)
          ..quadraticBezierTo(4, 4, 4, 5.5)
          ..lineTo(4, 18.5)
          ..quadraticBezierTo(4, 20, 5.5, 20)
          ..lineTo(10, 20);
        canvas.drawPath(door, paint);
        canvas.drawLine(const Offset(9.5, 12), const Offset(20.5, 12), paint);
        final arrow = Path()
          ..moveTo(17, 8.5)
          ..lineTo(20.5, 12)
          ..lineTo(17, 15.5);
        canvas.drawPath(arrow, paint);
        break;

      case GymIconName.reports:
        canvas.drawLine(const Offset(3, 20), const Offset(21, 20), paint);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(5, 12, 3.2, 8),
            const Radius.circular(1),
          ),
          paint,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(10.4, 7.5, 3.2, 12.5),
            const Radius.circular(1),
          ),
          paint,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(15.8, 4, 3.2, 16),
            const Radius.circular(1),
          ),
          paint,
        );
        break;

      case GymIconName.directory:
        const coords = [6.0, 12.0, 18.0];
        final dotPaint = Paint()
          ..color = color
          ..style = PaintingStyle.fill;
        for (final x in coords) {
          for (final y in coords) {
            canvas.drawCircle(Offset(x, y), 1.35, dotPaint);
          }
        }
        break;

      case GymIconName.users:
        canvas.drawCircle(const Offset(9, 8), 3, paint);
        canvas.drawArc(
          const Rect.fromLTWH(3.5, 14, 11, 7),
          math.pi,
          math.pi,
          false,
          paint,
        );
        canvas.drawCircle(const Offset(16.5, 9), 2.2, paint);
        canvas.drawArc(
          const Rect.fromLTWH(14.5, 14.2, 6.5, 5.5),
          math.pi * 1.15,
          math.pi * 0.85,
          false,
          paint,
        );
        break;

      case GymIconName.layers:
        final top = Path()
          ..moveTo(12, 3.5)
          ..lineTo(20.5, 8)
          ..lineTo(12, 12.5)
          ..lineTo(3.5, 8)
          ..close();
        canvas.drawPath(top, paint);
        final mid = Path()
          ..moveTo(3.5, 12.2)
          ..lineTo(12, 16.7)
          ..lineTo(20.5, 12.2);
        canvas.drawPath(mid, paint);
        final bot = Path()
          ..moveTo(3.5, 16.4)
          ..lineTo(12, 20.9)
          ..lineTo(20.5, 16.4);
        canvas.drawPath(bot, paint);
        break;

      case GymIconName.calendar:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(3.5, 5, 17, 15.5),
            const Radius.circular(2.5),
          ),
          paint,
        );
        canvas.drawLine(const Offset(3.5, 10), const Offset(20.5, 10), paint);
        canvas.drawLine(const Offset(8, 3), const Offset(8, 6.5), paint);
        canvas.drawLine(const Offset(16, 3), const Offset(16, 6.5), paint);
        break;

      case GymIconName.calendarCheck:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(3.5, 5, 17, 15.5),
            const Radius.circular(2.5),
          ),
          paint,
        );
        canvas.drawLine(const Offset(3.5, 10), const Offset(20.5, 10), paint);
        canvas.drawLine(const Offset(8, 3), const Offset(8, 6.5), paint);
        canvas.drawLine(const Offset(16, 3), const Offset(16, 6.5), paint);
        final check = Path()
          ..moveTo(9, 15.2)
          ..lineTo(11.2, 17.4)
          ..lineTo(15.5, 13.2);
        canvas.drawPath(check, paint);
        break;

      case GymIconName.stopwatch:
        canvas.drawCircle(const Offset(12, 13.5), 7, paint);
        canvas.drawLine(const Offset(10, 3.5), const Offset(14, 3.5), paint);
        canvas.drawLine(const Offset(12, 3.5), const Offset(12, 6.5), paint);
        canvas.drawLine(const Offset(12, 13.5), const Offset(15, 10.5), paint);
        canvas.drawLine(const Offset(17.5, 7.5), const Offset(19, 6), paint);
        break;

      case GymIconName.ticket:
        final path = Path()
          ..moveTo(3, 8.5)
          ..lineTo(3, 6.5)
          ..quadraticBezierTo(3, 5.5, 4, 5.5)
          ..lineTo(20, 5.5)
          ..quadraticBezierTo(21, 5.5, 21, 6.5)
          ..lineTo(21, 8.5)
          ..arcToPoint(const Offset(21, 15.5),
              radius: const Radius.circular(3.5), clockwise: false)
          ..lineTo(21, 17.5)
          ..quadraticBezierTo(21, 18.5, 20, 18.5)
          ..lineTo(4, 18.5)
          ..quadraticBezierTo(3, 18.5, 3, 17.5)
          ..lineTo(3, 15.5)
          ..arcToPoint(const Offset(3, 8.5),
              radius: const Radius.circular(3.5), clockwise: false);
        canvas.drawPath(path, paint);
        canvas.drawLine(const Offset(12, 9.5), const Offset(12, 14.5), paint);
        break;

      case GymIconName.wallet:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(3, 5.5, 18, 13.5),
            const Radius.circular(2.5),
          ),
          paint,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(14.5, 10, 6.5, 4.5),
            const Radius.circular(1.5),
          ),
          paint,
        );
        break;

      case GymIconName.receipt:
        final r = Path()
          ..moveTo(5, 3.5)
          ..lineTo(19, 3.5)
          ..lineTo(19, 20.5)
          ..lineTo(16.2, 18.5)
          ..lineTo(13.5, 20.5)
          ..lineTo(10.5, 18.5)
          ..lineTo(7.8, 20.5)
          ..lineTo(5, 18.5)
          ..close();
        canvas.drawPath(r, paint);
        canvas.drawLine(const Offset(8.5, 8.5), const Offset(15.5, 8.5), paint);
        canvas.drawLine(const Offset(8.5, 12.5), const Offset(13.5, 12.5), paint);
        break;

      case GymIconName.box:
        final hex = Path()
          ..moveTo(12, 3)
          ..lineTo(20, 7.5)
          ..lineTo(20, 16.5)
          ..lineTo(12, 21)
          ..lineTo(4, 16.5)
          ..lineTo(4, 7.5)
          ..close();
        canvas.drawPath(hex, paint);
        canvas.drawLine(const Offset(4, 7.5), const Offset(12, 12), paint);
        canvas.drawLine(const Offset(20, 7.5), const Offset(12, 12), paint);
        canvas.drawLine(const Offset(12, 12), const Offset(12, 21), paint);
        break;

      case GymIconName.card:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(2.5, 5, 19, 14),
            const Radius.circular(2.5),
          ),
          paint,
        );
        canvas.drawLine(const Offset(2.5, 10), const Offset(21.5, 10), paint);
        canvas.drawLine(const Offset(6, 14.5), const Offset(10, 14.5), paint);
        break;

      case GymIconName.trendDown:
        final line = Path()
          ..moveTo(3.5, 7)
          ..lineTo(10, 13.5)
          ..lineTo(13.5, 10)
          ..lineTo(20.5, 17);
        canvas.drawPath(line, paint);
        final head = Path()
          ..moveTo(15.5, 17)
          ..lineTo(20.5, 17)
          ..lineTo(20.5, 12);
        canvas.drawPath(head, paint);
        break;

      case GymIconName.wrench:
        final w = Path()
          ..moveTo(14.7, 6.3)
          ..arcToPoint(const Offset(17.7, 9.3),
              radius: const Radius.circular(4.2), largeArc: true, clockwise: false)
          ..lineTo(7.5, 19.5)
          ..arcToPoint(const Offset(4.5, 16.5),
              radius: const Radius.circular(2.1))
          ..close();
        canvas.drawPath(w, paint);
        break;

      case GymIconName.settings:
        // Clean 3-slider control icon
        canvas.drawLine(const Offset(4, 7), const Offset(20, 7), paint);
        canvas.drawCircle(const Offset(9, 7), 2, paint..style = PaintingStyle.fill);
        paint.style = PaintingStyle.stroke;
        canvas.drawLine(const Offset(4, 12), const Offset(20, 12), paint);
        canvas.drawCircle(const Offset(15, 12), 2, paint..style = PaintingStyle.fill);
        paint.style = PaintingStyle.stroke;
        canvas.drawLine(const Offset(4, 17), const Offset(20, 17), paint);
        canvas.drawCircle(const Offset(10, 17), 2, paint..style = PaintingStyle.fill);
        break;

      case GymIconName.lock:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(5, 10.5, 14, 10),
            const Radius.circular(2.5),
          ),
          paint,
        );
        canvas.drawArc(
          const Rect.fromLTWH(8, 4, 8, 10),
          math.pi,
          math.pi,
          false,
          paint,
        );
        break;

      case GymIconName.info:
        canvas.drawCircle(const Offset(12, 12), 8.5, paint);
        canvas.drawLine(const Offset(12, 11.5), const Offset(12, 16), paint);
        canvas.drawCircle(
          const Offset(12, 8.3),
          0.9,
          Paint()..color = color,
        );
        break;

      case GymIconName.userPlus:
        canvas.drawCircle(const Offset(9.5, 8), 3.2, paint);
        canvas.drawArc(
          const Rect.fromLTWH(3.5, 14.2, 12, 6.5),
          math.pi,
          math.pi,
          false,
          paint,
        );
        canvas.drawLine(const Offset(18, 9), const Offset(18, 15), paint);
        canvas.drawLine(const Offset(15, 12), const Offset(21, 12), paint);
        break;

      case GymIconName.bagPlus:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(4.5, 7.5, 15, 13),
            const Radius.circular(2.5),
          ),
          paint,
        );
        canvas.drawArc(
          const Rect.fromLTWH(8.5, 3.5, 7, 8),
          math.pi,
          math.pi,
          false,
          paint,
        );
        canvas.drawLine(const Offset(12, 11.5), const Offset(12, 16.5), paint);
        canvas.drawLine(const Offset(9.5, 14), const Offset(14.5, 14), paint);
        break;

      case GymIconName.cloudUpload:
        final cloud = Path()
          ..moveTo(7.5, 17.5)
          ..lineTo(6.5, 17.5)
          ..arcToPoint(const Offset(7.2, 10),
              radius: const Radius.circular(3.8))
          ..arcToPoint(const Offset(16.8, 9.8),
              radius: const Radius.circular(5))
          ..arcToPoint(const Offset(17.5, 17.5),
              radius: const Radius.circular(3.8))
          ..lineTo(16.5, 17.5);
        canvas.drawPath(cloud, paint);
        canvas.drawLine(const Offset(12, 12.5), const Offset(12, 20), paint);
        final up = Path()
          ..moveTo(9.5, 15)
          ..lineTo(12, 12.5)
          ..lineTo(14.5, 15);
        canvas.drawPath(up, paint);
        break;

      case GymIconName.restore:
        canvas.drawArc(
          const Rect.fromLTWH(4.5, 4.5, 15, 15),
          -math.pi * 0.75,
          math.pi * 1.65,
          false,
          paint,
        );
        final back = Path()
          ..moveTo(4.5, 5.5)
          ..lineTo(4.5, 9.5)
          ..lineTo(8.5, 9.5);
        canvas.drawPath(back, paint);
        break;

      case GymIconName.mail:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(3, 5.5, 18, 13),
            const Radius.circular(2.5),
          ),
          paint,
        );
        final flap = Path()
          ..moveTo(4, 7)
          ..lineTo(12, 13)
          ..lineTo(20, 7);
        canvas.drawPath(flap, paint);
        break;

      case GymIconName.bug:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(7.5, 8, 9, 11.5),
            const Radius.circular(4.5),
          ),
          paint,
        );
        canvas.drawArc(
          const Rect.fromLTWH(9, 4.5, 6, 6),
          math.pi,
          math.pi,
          false,
          paint,
        );
        canvas.drawLine(const Offset(4, 11), const Offset(7.5, 11), paint);
        canvas.drawLine(const Offset(4, 15.5), const Offset(7.5, 15.5), paint);
        canvas.drawLine(const Offset(16.5, 11), const Offset(20, 11), paint);
        canvas.drawLine(const Offset(16.5, 15.5), const Offset(20, 15.5), paint);
        break;

      case GymIconName.chevronRight:
        final ch = Path()
          ..moveTo(9.5, 6.5)
          ..lineTo(15, 12)
          ..lineTo(9.5, 17.5);
        canvas.drawPath(ch, paint);
        break;

      case GymIconName.search:
        canvas.drawCircle(const Offset(10.5, 10.5), 6.5, paint);
        canvas.drawLine(const Offset(15.3, 15.3), const Offset(20, 20), paint);
        break;

      case GymIconName.filter:
        canvas.drawLine(const Offset(4, 6.5), const Offset(20, 6.5), paint);
        canvas.drawLine(const Offset(7, 12), const Offset(17, 12), paint);
        canvas.drawLine(const Offset(10, 17.5), const Offset(14, 17.5), paint);
        break;

      case GymIconName.plus:
        canvas.drawLine(const Offset(12, 5), const Offset(12, 19), paint);
        canvas.drawLine(const Offset(5, 12), const Offset(19, 12), paint);
        break;

      case GymIconName.trash:
        canvas.drawLine(const Offset(4, 6.5), const Offset(20, 6.5), paint);
        canvas.drawLine(const Offset(9.5, 4), const Offset(14.5, 4), paint);
        final body = Path()
          ..moveTo(6.5, 6.5)
          ..lineTo(7.5, 19)
          ..quadraticBezierTo(7.6, 20, 8.6, 20)
          ..lineTo(15.4, 20)
          ..quadraticBezierTo(16.4, 20, 16.5, 19)
          ..lineTo(17.5, 6.5);
        canvas.drawPath(body, paint);
        canvas.drawLine(const Offset(10.2, 10.5), const Offset(10.2, 16.5), paint);
        canvas.drawLine(const Offset(13.8, 10.5), const Offset(13.8, 16.5), paint);
        break;

      case GymIconName.edit:
        final pen = Path()
          ..moveTo(16.5, 4.5)
          ..lineTo(19.5, 7.5)
          ..lineTo(8.5, 18.5)
          ..lineTo(4.5, 19.5)
          ..lineTo(5.5, 15.5)
          ..close();
        canvas.drawPath(pen, paint);
        break;

      case GymIconName.moreVert:
        final dot = Paint()
          ..color = color
          ..style = PaintingStyle.fill;
        canvas.drawCircle(const Offset(12, 6.5), 1.3, dot);
        canvas.drawCircle(const Offset(12, 12), 1.3, dot);
        canvas.drawCircle(const Offset(12, 17.5), 1.3, dot);
        break;

      case GymIconName.close:
        canvas.drawLine(const Offset(6, 6), const Offset(18, 18), paint);
        canvas.drawLine(const Offset(18, 6), const Offset(6, 18), paint);
        break;

      case GymIconName.clock:
        canvas.drawCircle(const Offset(12, 12), 8.5, paint);
        canvas.drawLine(const Offset(12, 7.5), const Offset(12, 12), paint);
        canvas.drawLine(const Offset(12, 12), const Offset(15.5, 14), paint);
        break;

      case GymIconName.key:
        canvas.drawCircle(const Offset(8, 14.5), 4, paint);
        canvas.drawLine(const Offset(11, 11.5), const Offset(19.5, 4.5), paint);
        canvas.drawLine(const Offset(17, 6.5), const Offset(19, 8.5), paint);
        canvas.drawLine(const Offset(14.5, 8.5), const Offset(16.5, 10.5), paint);
        break;

      case GymIconName.help:
        canvas.drawCircle(const Offset(12, 12), 8.5, paint);
        final q = Path()
          ..moveTo(9.8, 9.6)
          ..arcToPoint(const Offset(14.2, 9.6),
              radius: const Radius.circular(2.3))
          ..quadraticBezierTo(14.2, 11.4, 12, 12.2)
          ..lineTo(12, 13.5);
        canvas.drawPath(q, paint);
        canvas.drawCircle(
            const Offset(12, 16.3), 0.9, Paint()..color = color);
        break;
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _GymIconPainter oldDelegate) =>
      oldDelegate.icon != icon ||
      oldDelegate.color != color ||
      oldDelegate.strokeWidth != strokeWidth;
}
