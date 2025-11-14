import 'package:flutter/material.dart';
import '../models/booking.dart';
import '../services/booking_storage.dart';
import 'booking_list_screen.dart';
import 'booking_form_screen.dart';
import 'calendar_view_screen.dart';
import 'role_selection_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;
  List<Booking> _bookings = [];
  String _currentUserId = 'STUDENT001'; // Default user ID

  final Map<String, List<String>> labs = {
    'Lab A': ['Equipment 1', 'Equipment 2', 'Equipment 3'],
    'Lab B': ['Equipment 1', 'Equipment 2'],
    'Lab C': ['Equipment 1', 'Equipment 2', 'Equipment 3', 'Equipment 4'],
    'Chem Lab': ['Equipment 1', 'Equipment 2'],
  };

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

  Future<void> _addBooking(Booking b) async {
    _bookings.add(b);
    await BookingStorage.save(_bookings);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      BookingListScreen(
        bookings: _bookings,
        onRefresh: _load,
        currentUserId: _currentUserId,
      ),
      BookingFormScreen(
        labs: labs,
        currentUserId: _currentUserId,
        onCreate: (b) async {
          // conflict detection
          final conflict = _bookings.any(
            (ex) =>
                ex.equipment == b.equipment &&
                ex.date.year == b.date.year &&
                ex.date.month == b.date.month &&
                ex.date.day == b.date.day &&
                _timeOverlap(ex.startTime, ex.endTime, b.startTime, b.endTime),
          );
          if (conflict) {
            await showDialog<void>(
              context: context,
              builder: (c) => AlertDialog(
                icon: const Icon(Icons.warning, color: Colors.orange, size: 48),
                title: const Text('Booking Conflict'),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'A booking for this equipment already exists at the requested time slot.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.orange.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.orange),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Please choose:',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          const Text('• A different time slot'),
                          const Text('• A different date'),
                          const Text('• Different equipment'),
                        ],
                      ),
                    ),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(c).pop(),
                    child: const Text('OK, I\'ll Change It'),
                  ),
                ],
              ),
            );
            return false;
          }
          await _addBooking(b);
          return true;
        },
      ),
      CalendarViewScreen(bookings: _bookings, onRefresh: _load),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Lab Booking System'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            tooltip: 'Change User ID',
            onPressed: () => _showUserIdDialog(),
          ),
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
      body: pages[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.list), label: 'Bookings'),
          NavigationDestination(icon: Icon(Icons.add), label: 'New Booking'),
          NavigationDestination(
            icon: Icon(Icons.calendar_month),
            label: 'Calendar',
          ),
        ],
      ),
    );
  }

  void _showUserIdDialog() {
    final controller = TextEditingController(text: _currentUserId);
    showDialog<void>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Set User ID'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Student ID',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(c).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              setState(() => _currentUserId = controller.text.trim());
              Navigator.of(c).pop();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  static bool _timeOverlap(
    TimeOfDay aStart,
    TimeOfDay aEnd,
    TimeOfDay bStart,
    TimeOfDay bEnd,
  ) {
    final aS = aStart.hour * 60 + aStart.minute;
    final aE = aEnd.hour * 60 + aEnd.minute;
    final bS = bStart.hour * 60 + bStart.minute;
    final bE = bEnd.hour * 60 + bEnd.minute;
    return aS < bE && bS < aE;
  }
}
