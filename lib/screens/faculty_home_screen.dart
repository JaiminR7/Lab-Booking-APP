import 'package:flutter/material.dart';
import '../models/booking.dart';
import '../services/booking_storage.dart';
import 'approval_screen.dart';
import 'role_selection_screen.dart';

class FacultyHomeScreen extends StatefulWidget {
  const FacultyHomeScreen({super.key});

  @override
  State<FacultyHomeScreen> createState() => _FacultyHomeScreenState();
}

class _FacultyHomeScreenState extends State<FacultyHomeScreen> {
  List<Booking> _bookings = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = await BookingStorage.load();
    setState(() {
      _bookings = data;
    });
  }

  Future<void> _updateBookingStatus(Booking booking, String newStatus) async {
    final index = _bookings.indexWhere((b) => b.id == booking.id);
    if (index != -1) {
      _bookings[index].status = newStatus;
      await BookingStorage.save(_bookings);
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Faculty - Booking Approval'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Switch Role',
            onPressed: () {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(
                  builder: (context) => const RoleSelectionScreen(),
                ),
                (route) => false,
              );
            },
          ),
        ],
      ),
      body: ApprovalScreen(
        bookings: _bookings,
        onStatusChange: _updateBookingStatus,
        onRefresh: _load,
      ),
    );
  }
}
