import 'package:flutter/material.dart';
import '../models/booking.dart';

class BookingListScreen extends StatefulWidget {
  final List<Booking> bookings;
  final Future<void> Function() onRefresh;
  final String currentUserId;

  const BookingListScreen({
    super.key,
    required this.bookings,
    required this.onRefresh,
    required this.currentUserId,
  });

  @override
  State<BookingListScreen> createState() => _BookingListScreenState();
}

class _BookingListScreenState extends State<BookingListScreen> {
  String _searchQuery = '';
  String? _statusFilter;
  DateTime? _dateFilter;

  @override
  Widget build(BuildContext context) {
    var filtered = widget.bookings.where((b) {
      final matchesSearch =
          _searchQuery.isEmpty ||
          b.equipment.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          b.labName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          b.requester.toLowerCase().contains(_searchQuery.toLowerCase());

      final matchesStatus = _statusFilter == null || b.status == _statusFilter;

      final matchesDate =
          _dateFilter == null ||
          (b.date.year == _dateFilter!.year &&
              b.date.month == _dateFilter!.month &&
              b.date.day == _dateFilter!.day);

      return matchesSearch && matchesStatus && matchesDate;
    }).toList();

    final sorted = [...filtered]
      ..sort((a, b) {
        final d = a.date.compareTo(b.date);
        if (d != 0) return d;
        final aS = a.startTime.hour * 60 + a.startTime.minute;
        final bS = b.startTime.hour * 60 + b.startTime.minute;
        return aS.compareTo(bS);
      });

    return Column(
      children: [
        _buildSearchAndFilters(),
        _buildNextBookingCountdown(),
        Expanded(
          child: RefreshIndicator(
            onRefresh: widget.onRefresh,
            child: ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: sorted.length + (sorted.isEmpty ? 1 : 0),
              itemBuilder: (context, index) {
                if (sorted.isEmpty) {
                  return const SizedBox(
                    height: 400,
                    child: Center(child: Text('No bookings found')),
                  );
                }
                final b = sorted[index];
                return Card(
                  elevation: b.status == 'Approved' ? 4 : 2,
                  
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
                      size: 32,
                    ),
                    title: Text(
                      '${b.equipment} — ${b.labName}',
                      style: TextStyle(
                        fontWeight: b.status == 'Approved'
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                    subtitle: Text(
                      '${_dateOnly(b.date)}  ${_formatTime(b.startTime)} - ${_formatTime(b.endTime)}\n${b.purpose}',
                    ),
                    isThreeLine: true,
                    trailing: _statusChip(b.status),
                    onTap: () => _showDetails(context, b),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchAndFilters() {
    return Container(
      padding: const EdgeInsets.all(8),
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Column(
        children: [
          TextField(
            decoration: InputDecoration(
              hintText: 'Search by equipment, lab, or requester',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () => setState(() => _searchQuery = ''),
                    )
                  : null,
              border: const OutlineInputBorder(),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            ),
            onChanged: (v) => setState(() => _searchQuery = v),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _statusFilter,
                  decoration: const InputDecoration(
                    labelText: 'Status',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12),
                  ),
                  items: [
                    const DropdownMenuItem(value: null, child: Text('All')),
                    ...[
                      'Pending',
                      'Approved',
                      'Rejected',
                    ].map((s) => DropdownMenuItem(value: s, child: Text(s))),
                  ],
                  onChanged: (v) => setState(() => _statusFilter = v),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final d = await showDatePicker(
                      context: context,
                      initialDate: _dateFilter ?? DateTime.now(),
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2030),
                    );
                    setState(() => _dateFilter = d);
                  },
                  icon: const Icon(Icons.calendar_today),
                  label: Text(
                    _dateFilter == null ? 'All Dates' : _dateOnly(_dateFilter!),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              if (_dateFilter != null)
                IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () => setState(() => _dateFilter = null),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNextBookingCountdown() {
    final now = DateTime.now();
    final userBookings = widget.bookings
        .where(
          (b) => b.requester == widget.currentUserId && b.status == 'Approved',
        )
        .toList();

    final upcomingBookings =
        userBookings.where((b) {
          final bookingDateTime = DateTime(
            b.date.year,
            b.date.month,
            b.date.day,
            b.startTime.hour,
            b.startTime.minute,
          );
          // Only show bookings that are upcoming and within the next 30 days
          return bookingDateTime.isAfter(now) &&
              bookingDateTime.isBefore(now.add(const Duration(days: 30)));
        }).toList()..sort((a, b) {
          final aDateTime = DateTime(
            a.date.year,
            a.date.month,
            a.date.day,
            a.startTime.hour,
            a.startTime.minute,
          );
          final bDateTime = DateTime(
            b.date.year,
            b.date.month,
            b.date.day,
            b.startTime.hour,
            b.startTime.minute,
          );
          return aDateTime.compareTo(bDateTime);
        });

    if (upcomingBookings.isEmpty) {
      return const SizedBox.shrink();
    }

    final nextBooking = upcomingBookings.first;
    final bookingDateTime = DateTime(
      nextBooking.date.year,
      nextBooking.date.month,
      nextBooking.date.day,
      nextBooking.startTime.hour,
      nextBooking.startTime.minute,
    );

    return StreamBuilder(
      stream: Stream.periodic(const Duration(seconds: 1)),
      builder: (context, snapshot) {
        final diff = bookingDateTime.difference(DateTime.now());
        if (diff.isNegative) {
          return const SizedBox.shrink();
        }

        final days = diff.inDays;
        final hours = diff.inHours % 24;
        final minutes = diff.inMinutes % 60;
        final seconds = diff.inSeconds % 60;

        return Container(
          margin: const EdgeInsets.all(8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.blue.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.blue),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Your Next Booking',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 4),
              Text('${nextBooking.equipment} — ${nextBooking.labName}'),
              Text(
                '${_dateOnly(nextBooking.date)} at ${_formatTime(nextBooking.startTime)}',
                style: const TextStyle(fontSize: 12),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _countdownItem('Days', days),
                  _countdownItem('Hours', hours),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _countdownItem(String label, int value) {
    return Column(
      children: [
        Text(
          value.toString().padLeft(2, '0'),
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.blue,
          ),
        ),
        Text(label, style: const TextStyle(fontSize: 10)),
      ],
    );
  }

  void _showDetails(BuildContext context, Booking b) {
    showDialog<void>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('${b.equipment} (${b.labName})'),
        content: SingleChildScrollView(
          child: ListBody(
            children: [
              Text('Date: ${_dateOnly(b.date)}'),
              Text(
                'Time: ${_formatTime(b.startTime)} - ${_formatTime(b.endTime)}',
              ),
              Text('Purpose: ${b.purpose}'),
              Text('Requester: ${b.requester}'),
              Text('Status: ${b.status}'),
              if (b.supportingDoc != null && b.supportingDoc!.isNotEmpty)
                Text('Supporting doc: ${b.supportingDoc}'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(c).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _statusChip(String status) {
    final color = status == 'Approved'
        ? Colors.green
        : status == 'Rejected'
        ? Colors.red
        : Colors.orange;
    final icon = status == 'Approved'
        ? Icons.check_circle
        : status == 'Rejected'
        ? Icons.cancel
        : Icons.pending;
    return Chip(
      avatar: Icon(icon, color: color, size: 18),
      label: Text(
        status,
        style: TextStyle(color: color, fontWeight: FontWeight.bold),
      ),
      backgroundColor: color.withOpacity(0.15),
      side: BorderSide(color: color, width: 1.5),
    );
  }

  static String _dateOnly(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  static String _formatTime(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
}
