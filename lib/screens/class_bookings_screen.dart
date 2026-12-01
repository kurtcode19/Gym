import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:gym/models/class_booking.dart';
import 'package:gym/providers/class_booking_provider.dart';
import 'package:gym/screens/add_class_booking_screen.dart';
import 'package:gym/theme/app_theme.dart';
import 'package:gym/utils/app_refresher.dart';
import 'package:gym/widgets/gym_ui.dart';

class ClassBookingsScreen extends StatefulWidget {
  const ClassBookingsScreen({super.key});

  @override
  State<ClassBookingsScreen> createState() => _ClassBookingsScreenState();
}

class _ClassBookingsScreenState extends State<ClassBookingsScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  Map<String, int> _currentMonthStats = {};
  List<DetailedClassBooking> _selectedDayBookings = [];
  CalendarFormat _calendarFormat = CalendarFormat.week;

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _updateStatsAndBookings(context);
    });
  }

  GymStatusBadge _statusBadge(String status) {
    switch (status.toLowerCase()) {
      case 'confirmed':
        return GymStatusBadge(
          label: status,
          foreground: AppColors.positive,
          background: AppColors.positiveSoft,
        );
      case 'attended':
        return GymStatusBadge(
          label: status,
          foreground: AppColors.accent,
          background: AppColors.accentSoft,
        );
      case 'no show':
        return GymStatusBadge(
          label: status,
          foreground: AppColors.warning,
          background: AppColors.warningSoft,
        );
      case 'cancelled':
        return GymStatusBadge(
          label: status,
          foreground: AppColors.danger,
          background: AppColors.dangerSoft,
        );
      default:
        return GymStatusBadge.forStatus(status);
    }
  }

  void _updateStatsAndBookings(BuildContext context) {
    final bookingProvider =
        Provider.of<ClassBookingProvider>(context, listen: false);
    setState(() {
      _currentMonthStats = bookingProvider.getBookingCountsForMonth(_focusedDay);
      _selectedDayBookings = bookingProvider.getBookingsForDay(_selectedDay!);
    });
  }

  void _onDaySelected(DateTime selectedDay, DateTime focusedDay) {
    if (!isSameDay(_selectedDay, selectedDay)) {
      final bookingProvider =
          Provider.of<ClassBookingProvider>(context, listen: false);
      setState(() {
        _selectedDay = selectedDay;
        _focusedDay = focusedDay;
        _selectedDayBookings = bookingProvider.getBookingsForDay(_selectedDay!);
      });
    }
  }

  void _onPageChanged(DateTime focusedDay) {
    _focusedDay = focusedDay;
    _updateStatsAndBookings(context);
  }

  @override
  Widget build(BuildContext context) {
    final bookingProvider = Provider.of<ClassBookingProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Class bookings')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildMonthStatsCard(),
            const SizedBox(height: 14),
            _buildCalendar(bookingProvider),
            const SizedBox(height: 22),
            GymSectionHeader(
              title: 'Bookings',
              trailing: Text(
                DateFormat('MMMM d').format(_selectedDay!),
                style: AppTheme.bodyStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.slate,
                ),
              ),
            ),
            const SizedBox(height: 12),
            _buildBookingsList(bookingProvider),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        label: const Text('Book class'),
        icon: const Icon(Icons.add_rounded),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddClassBookingScreen()),
          );
        },
      ),
    );
  }

  Widget _buildMonthStatsCard() {
    return GymCard(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      child: Row(
        children: [
          _statItem('Confirmed', _currentMonthStats['Confirmed'] ?? 0,
              AppColors.positive),
          Container(height: 26, width: 1, color: AppColors.border),
          _statItem('Attended', _currentMonthStats['Attended'] ?? 0,
              AppColors.accent),
          Container(height: 26, width: 1, color: AppColors.border),
          _statItem('No show', _currentMonthStats['No Show'] ?? 0,
              AppColors.warning),
          Container(height: 26, width: 1, color: AppColors.border),
          _statItem('Cancelled', _currentMonthStats['Cancelled'] ?? 0,
              AppColors.danger),
        ],
      ),
    );
  }

  Widget _statItem(String label, int count, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(
            '$count',
            style: AppTheme.displayStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: color,
              tabular: true,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTheme.bodyStyle(fontSize: 11, color: AppColors.slate),
          ),
        ],
      ),
    );
  }

  Widget _buildCalendar(ClassBookingProvider bookingProvider) {
    return GymCard(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      child: TableCalendar(
        firstDay: DateTime.utc(2020, 1, 1),
        lastDay: DateTime.utc(2030, 12, 31),
        focusedDay: _focusedDay,
        calendarFormat: _calendarFormat,
        availableCalendarFormats: const {
          CalendarFormat.week: 'Week',
          CalendarFormat.month: 'Month',
        },
        selectedDayPredicate: (d) => isSameDay(_selectedDay, d),
        onDaySelected: _onDaySelected,
        onPageChanged: _onPageChanged,
        onFormatChanged: (format) {
          if (_calendarFormat != format) {
            setState(() => _calendarFormat = format);
          }
        },
        eventLoader: (day) {
          final normalized = DateTime.utc(day.year, day.month, day.day);
          return bookingProvider.bookingDates.contains(normalized)
              ? [true]
              : [];
        },
        calendarStyle: CalendarStyle(
          todayDecoration: const BoxDecoration(
            color: AppColors.accentSoft,
            shape: BoxShape.circle,
          ),
          todayTextStyle: AppTheme.bodyStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.accent,
          ),
          selectedDecoration: const BoxDecoration(
            color: AppColors.obsidian,
            shape: BoxShape.circle,
          ),
          markerDecoration: const BoxDecoration(
            color: AppColors.accent,
            shape: BoxShape.circle,
          ),
          markersMaxCount: 1,
        ),
        headerStyle: HeaderStyle(
          titleCentered: true,
          formatButtonVisible: true,
          titleTextStyle: AppTheme.displayStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
          formatButtonDecoration: BoxDecoration(
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          formatButtonTextStyle: AppTheme.bodyStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.obsidian,
          ),
        ),
      ),
    );
  }

  Widget _buildBookingsList(ClassBookingProvider bookingProvider) {
    if (_selectedDayBookings.isEmpty) {
      return GymEmptyState(
        icon: Icons.event_available_outlined,
        title: 'No bookings on this day',
        message: 'Select another date or book a member into a class.',
        actionLabel: 'Book class',
        onAction: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddClassBookingScreen()),
        ),
      );
    }

    return ListView.separated(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: _selectedDayBookings.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, i) {
        final db = _selectedDayBookings[i];
        final booking = db.booking;

        return GymCard(
          padding: const EdgeInsets.all(14),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => AddClassBookingScreen(booking: booking),
              ),
            );
          },
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 52,
                child: Column(
                  children: [
                    Text(
                      DateFormat('h:mm').format(db.classScheduleTime),
                      style: AppTheme.displayStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        tabular: true,
                      ),
                    ),
                    Text(
                      DateFormat('a').format(db.classScheduleTime),
                      style: AppTheme.bodyStyle(
                        fontSize: 11,
                        color: AppColors.slate,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 1,
                height: 44,
                margin: const EdgeInsets.symmetric(horizontal: 12),
                color: AppColors.border,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      db.className,
                      style: AppTheme.bodyStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      db.customerFullName,
                      style: AppTheme.bodyStyle(
                        fontSize: 13,
                        color: AppColors.obsidian,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Trainer: ${db.trainerFullName}',
                      style: AppTheme.bodyStyle(
                        fontSize: 12,
                        color: AppColors.slate,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  _statusBadge(booking.status),
                  const SizedBox(height: 8),
                  InkWell(
                    onTap: () =>
                        _confirmDelete(context, bookingProvider, booking),
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                    child: const Padding(
                      padding: EdgeInsets.all(4),
                      child: Icon(
                        Icons.delete_outline_rounded,
                        color: AppColors.danger,
                        size: 18,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  void _confirmDelete(
    BuildContext context,
    ClassBookingProvider bookingProvider,
    ClassBooking booking,
  ) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Delete booking?'),
        content: const Text('This class booking will be permanently removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              bookingProvider.deleteClassBooking(booking.bookingId);
              Navigator.pop(dialogCtx);
              if (context.mounted) {
                await AppRefresher.refreshAll(context);
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Booking deleted.')),
                );
              }
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
