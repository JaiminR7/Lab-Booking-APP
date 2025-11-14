import 'package:flutter/material.dart';
import '../models/booking.dart';

class CalendarViewScreen extends StatefulWidget {
  final List<Booking> bookings;
  final Future<void> Function() onRefresh;

  const CalendarViewScreen({
    super.key,
    required this.bookings,
    required this.onRefresh,
  });

  @override
  State<CalendarViewScreen> createState() => _CalendarViewScreenState();
}

class _CalendarViewScreenState extends State<CalendarViewScreen> {
  late DateTime _selectedMonth;
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    _selectedMonth = DateTime.now();
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: widget.onRefresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          children: [
            _buildMonthNavigator(),
            _buildCalendar(),
            if (_selectedDate != null) _buildDayBookings(),
          ],
        ),
      ),
    );
  }

  Widget _buildMonthNavigator() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Theme.of(context).colorScheme.primaryContainer,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: () => setState(() {
              _selectedMonth = DateTime(
                _selectedMonth.year,
                _selectedMonth.month - 1,
              );
            }),
          ),
          Text(
            _formatMonthYear(_selectedMonth),
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: () => setState(() {
              _selectedMonth = DateTime(
                _selectedMonth.year,
                _selectedMonth.month + 1,
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildCalendar() {
    final firstDay = DateTime(_selectedMonth.year, _selectedMonth.month, 1);
    final lastDay = DateTime(_selectedMonth.year, _selectedMonth.month + 1, 0);
    final startDayOfWeek = firstDay.weekday % 7;

    return Container(
      padding: const EdgeInsets.all(8),
      child: Column(
        children: [
          _buildWeekHeaders(),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              childAspectRatio: 1,
            ),
            itemCount: startDayOfWeek + lastDay.day,
            itemBuilder: (context, index) {
              if (index < startDayOfWeek) {
                return const SizedBox();
              }
              final day = index - startDayOfWeek + 1;
              final date = DateTime(
                _selectedMonth.year,
                _selectedMonth.month,
                day,
              );
              final dayBookings = _getBookingsForDate(date);
              final isSelected =
                  _selectedDate != null &&
                  _selectedDate!.year == date.year &&
                  _selectedDate!.month == date.month &&
                  _selectedDate!.day == date.day;
              final isToday = _isToday(date);

              return GestureDetector(
                onTap: () => setState(() => _selectedDate = date),
                child: Container(
                  margin: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? Theme.of(context).colorScheme.primary
                        : isToday
                        ? Theme.of(context).colorScheme.primaryContainer
                        : null,
                    border: isToday && !isSelected
                        ? Border.all(
                            color: Theme.of(context).colorScheme.primary,
                            width: 2,
                          )
                        : null,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '$day',
                        style: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : isToday
                              ? Theme.of(context).colorScheme.primary
                              : null,
                          fontWeight: isToday ? FontWeight.bold : null,
                        ),
                      ),
                      if (dayBookings.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (dayBookings.any((b) => b.status == 'Approved'))
                              _buildStatusDot(Colors.green),
                            if (dayBookings.any((b) => b.status == 'Pending'))
                              _buildStatusDot(Colors.orange),
                            if (dayBookings.any((b) => b.status == 'Rejected'))
                              _buildStatusDot(Colors.red),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildWeekHeaders() {
    const days = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    return Row(
      children: days
          .map(
            (day) => Expanded(
              child: Center(
                child: Text(
                  day,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _buildStatusDot(Color color) {
    return Container(
      width: 6,
      height: 6,
      margin: const EdgeInsets.symmetric(horizontal: 1),
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }

  Widget _buildDayBookings() {
    final bookings = _getBookingsForDate(_selectedDate!);
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Bookings for ${_formatDate(_selectedDate!)}',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          if (bookings.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('No bookings on this date'),
              ),
            )
          else
            ...bookings.map(
              (b) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: Icon(
                    b.status == 'Approved'
                        ? Icons.check_circle
                        : b.status == 'Rejected'
                        ? Icons.cancel
                        : Icons.pending,
                    color: b.status == 'Approved'
                        ? Colors.green
                        : b.status == 'Rejected'
                        ? Colors.red
                        : Colors.orange,
                  ),
                  title: Text('${b.equipment} — ${b.labName}'),
                  subtitle: Text(
                    '${_formatTime(b.startTime)} - ${_formatTime(b.endTime)}\n${b.requester}',
                  ),
                  trailing: Chip(
                    label: Text(b.status, style: const TextStyle(fontSize: 10)),
                    backgroundColor:
                        (b.status == 'Approved'
                                ? Colors.green
                                : b.status == 'Rejected'
                                ? Colors.red
                                : Colors.orange)
                            .withOpacity(0.15),
                    side: BorderSide(
                      color: b.status == 'Approved'
                          ? Colors.green
                          : b.status == 'Rejected'
                          ? Colors.red
                          : Colors.orange,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  List<Booking> _getBookingsForDate(DateTime date) {
    return widget.bookings
        .where(
          (b) =>
              b.date.year == date.year &&
              b.date.month == date.month &&
              b.date.day == date.day,
        )
        .toList()
      ..sort((a, b) {
        final aTime = a.startTime.hour * 60 + a.startTime.minute;
        final bTime = b.startTime.hour * 60 + b.startTime.minute;
        return aTime.compareTo(bTime);
      });
  }

  bool _isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  String _formatMonthYear(DateTime date) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${months[date.month - 1]} ${date.year}';
  }

  String _formatDate(DateTime d) =>
      '${d.day} ${_formatMonthYear(d).split(' ')[0]} ${d.year}';

  String _formatTime(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
}
