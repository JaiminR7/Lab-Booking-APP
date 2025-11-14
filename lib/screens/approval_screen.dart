import 'package:flutter/material.dart';
import '../models/booking.dart';

class ApprovalScreen extends StatefulWidget {
  final List<Booking> bookings;
  final Future<void> Function(Booking, String) onStatusChange;
  final Future<void> Function() onRefresh;

  const ApprovalScreen({
    super.key,
    required this.bookings,
    required this.onStatusChange,
    required this.onRefresh,
  });

  @override
  State<ApprovalScreen> createState() => _ApprovalScreenState();
}

class _ApprovalScreenState extends State<ApprovalScreen> {
  String _filterStatus = 'Pending';

  @override
  Widget build(BuildContext context) {
    final filtered =
        widget.bookings.where((b) => b.status == _filterStatus).toList()
          ..sort((a, b) {
            final dateCompare = a.date.compareTo(b.date);
            if (dateCompare != 0) return dateCompare;
            final aTime = a.startTime.hour * 60 + a.startTime.minute;
            final bTime = b.startTime.hour * 60 + b.startTime.minute;
            return aTime.compareTo(bTime);
          });

    return Column(
      children: [
        _buildFilterBar(),
        Expanded(
          child: RefreshIndicator(
            onRefresh: widget.onRefresh,
            child: filtered.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _filterStatus == 'Pending'
                              ? Icons.check_circle_outline
                              : _filterStatus == 'Approved'
                              ? Icons.approval
                              : Icons.cancel_outlined,
                          size: 64,
                          color: Colors.grey,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No $_filterStatus Bookings',
                          style: const TextStyle(
                            fontSize: 18,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(8),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final b = filtered[index];
                      return _buildBookingCard(b);
                    },
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildFilterBar() {
    return Container(
      padding: const EdgeInsets.all(8),
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Row(
        children: [
          const Text(
            'Filter by:',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: SegmentedButton<String>(
              segments: const [
                ButtonSegment(
                  value: 'Pending',
                  label: Text('Pending'),
                  icon: Icon(Icons.pending, size: 16),
                ),
                ButtonSegment(
                  value: 'Approved',
                  label: Text('Approved'),
                  icon: Icon(Icons.check_circle, size: 16),
                ),
                ButtonSegment(
                  value: 'Rejected',
                  label: Text('Rejected'),
                  icon: Icon(Icons.cancel, size: 16),
                ),
              ],
              selected: {_filterStatus},
              onSelectionChanged: (Set<String> newSelection) {
                setState(() {
                  _filterStatus = newSelection.first;
                });
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBookingCard(Booking b) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 3,
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor: _getStatusColor(b.status).withOpacity(0.2),
          child: Icon(
            _getStatusIcon(b.status),
            color: _getStatusColor(b.status),
          ),
        ),
        title: Text(
          '${b.equipment} — ${b.labName}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.calendar_today, size: 14),
                const SizedBox(width: 4),
                Text(_formatDate(b.date)),
              ],
            ),
            Row(
              children: [
                const Icon(Icons.access_time, size: 14),
                const SizedBox(width: 4),
                Text('${_formatTime(b.startTime)} - ${_formatTime(b.endTime)}'),
              ],
            ),
            Row(
              children: [
                const Icon(Icons.person, size: 14),
                const SizedBox(width: 4),
                Text(b.requester),
              ],
            ),
          ],
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDetailRow('Purpose', b.purpose),
                if (b.supportingDoc != null && b.supportingDoc!.isNotEmpty)
                  _buildDetailRow('Supporting Doc', b.supportingDoc!),
                const Divider(height: 24),
                if (b.status == 'Pending') ...[
                  const Text(
                    'Actions:',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _handleApproval(b, 'Approved'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                          ),
                          icon: const Icon(Icons.check_circle),
                          label: const Text('Approve'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _handleApproval(b, 'Rejected'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                          ),
                          icon: const Icon(Icons.cancel),
                          label: const Text('Reject'),
                        ),
                      ),
                    ],
                  ),
                ] else ...[
                  Center(
                    child: Chip(
                      avatar: Icon(
                        _getStatusIcon(b.status),
                        color: _getStatusColor(b.status),
                        size: 18,
                      ),
                      label: Text(
                        b.status,
                        style: TextStyle(
                          color: _getStatusColor(b.status),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      backgroundColor: _getStatusColor(
                        b.status,
                      ).withOpacity(0.15),
                      side: BorderSide(
                        color: _getStatusColor(b.status),
                        width: 1.5,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Future<void> _handleApproval(Booking booking, String newStatus) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(
          '${newStatus == 'Approved' ? 'Approve' : 'Reject'} Booking?',
        ),
        content: Text(
          'Are you sure you want to ${newStatus.toLowerCase()} this booking for ${booking.equipment}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(c).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(c).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: newStatus == 'Approved'
                  ? Colors.green
                  : Colors.red,
              foregroundColor: Colors.white,
            ),
            child: Text(newStatus == 'Approved' ? 'Approve' : 'Reject'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await widget.onStatusChange(booking, newStatus);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Booking ${newStatus.toLowerCase()} successfully'),
            backgroundColor: newStatus == 'Approved'
                ? Colors.green
                : Colors.red,
          ),
        );
      }
    }
  }

  Color _getStatusColor(String status) {
    return status == 'Approved'
        ? Colors.green
        : status == 'Rejected'
        ? Colors.red
        : Colors.orange;
  }

  IconData _getStatusIcon(String status) {
    return status == 'Approved'
        ? Icons.check_circle
        : status == 'Rejected'
        ? Icons.cancel
        : Icons.pending;
  }

  String _formatDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}-${d.month.toString().padLeft(2, '0')}-${d.year}';

  String _formatTime(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
}
