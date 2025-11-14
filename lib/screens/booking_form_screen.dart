import 'package:flutter/material.dart';
import '../models/booking.dart';

class BookingFormScreen extends StatefulWidget {
  final Map<String, List<String>> labs;
  final Future<bool> Function(Booking) onCreate;
  final String currentUserId;

  const BookingFormScreen({
    super.key,
    required this.labs,
    required this.onCreate,
    required this.currentUserId,
  });

  @override
  State<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends State<BookingFormScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _lab;
  String? _equipment;
  DateTime _date = DateTime.now();
  TimeOfDay _start = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _end = const TimeOfDay(hour: 10, minute: 0);
  final _purposeCtrl = TextEditingController();
  final _requesterCtrl = TextEditingController();
  final _docCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _requesterCtrl.text = widget.currentUserId;
  }

  @override
  void dispose() {
    _purposeCtrl.dispose();
    _requesterCtrl.dispose();
    _docCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final equipments = _lab == null ? <String>[] : widget.labs[_lab] ?? [];
    return Padding(
      padding: const EdgeInsets.all(12),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _lab,
                items: widget.labs.keys
                    .map((l) => DropdownMenuItem(value: l, child: Text(l)))
                    .toList(),
                onChanged: (v) => setState(() {
                  _lab = v;
                  _equipment = null;
                }),
                decoration: const InputDecoration(
                  labelText: 'Lab Name',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v == null ? 'Please select a lab' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _equipment,
                items: equipments
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (v) => setState(() => _equipment = v),
                decoration: const InputDecoration(
                  labelText: 'Equipment',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v == null ? 'Please select equipment' : null,
              ),
              const SizedBox(height: 16),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Date'),
                subtitle: Text(
                  '${_date.year}-${_date.month.toString().padLeft(2, '0')}-${_date.day.toString().padLeft(2, '0')}',
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.calendar_month),
                  onPressed: () async {
                    final d = await showDatePicker(
                      context: context,
                      initialDate: _date,
                      firstDate: DateTime.now().subtract(
                        const Duration(days: 365),
                      ),
                      lastDate: DateTime.now().add(
                        const Duration(days: 365 * 2),
                      ),
                    );
                    if (d != null) setState(() => _date = d);
                  },
                ),
              ),
              const Divider(),
              Row(
                children: [
                  Expanded(
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Start Time'),
                      subtitle: Text(_start.format(context)),
                      trailing: IconButton(
                        icon: const Icon(Icons.access_time),
                        onPressed: () async {
                          final t = await showTimePicker(
                            context: context,
                            initialTime: _start,
                          );
                          if (t != null) setState(() => _start = t);
                        },
                      ),
                    ),
                  ),
                  Expanded(
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('End Time'),
                      subtitle: Text(_end.format(context)),
                      trailing: IconButton(
                        icon: const Icon(Icons.access_time),
                        onPressed: () async {
                          final t = await showTimePicker(
                            context: context,
                            initialTime: _end,
                          );
                          if (t != null) setState(() => _end = t);
                        },
                      ),
                    ),
                  ),
                ],
              ),
              const Divider(),
              const SizedBox(height: 8),
              TextFormField(
                controller: _purposeCtrl,
                decoration: const InputDecoration(
                  labelText: 'Purpose',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Enter purpose' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _requesterCtrl,
                decoration: const InputDecoration(
                  labelText: 'Requester (student ID)',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Enter requester ID' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _docCtrl,
                decoration: const InputDecoration(
                  labelText: 'Supporting doc (optional URL or note)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _submitForm,
                  icon: const Icon(Icons.save),
                  label: const Text('Create Booking'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.all(16),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    // Check if date is in the past
    final today = DateTime.now();
    final selectedDate = DateTime(_date.year, _date.month, _date.day);
    final todayDate = DateTime(today.year, today.month, today.day);

    if (selectedDate.isBefore(todayDate)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cannot book for past dates')),
      );
      return;
    }

    final startMinutes = _start.hour * 60 + _start.minute;
    final endMinutes = _end.hour * 60 + _end.minute;
    if (endMinutes <= startMinutes) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('End time must be after start time')),
      );
      return;
    }

    final b = Booking(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      labName: _lab!,
      equipment: _equipment!,
      date: DateTime(_date.year, _date.month, _date.day),
      startTime: _start,
      endTime: _end,
      purpose: _purposeCtrl.text.trim(),
      requester: _requesterCtrl.text.trim(),
      supportingDoc: _docCtrl.text.trim(),
      status: 'Pending',
    );

    final ok = await widget.onCreate(b);
    if (ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Booking saved (Pending approval)')),
      );
      _formKey.currentState!.reset();
      setState(() {
        _lab = null;
        _equipment = null;
        _date = DateTime.now();
        _start = const TimeOfDay(hour: 9, minute: 0);
        _end = const TimeOfDay(hour: 10, minute: 0);
        _purposeCtrl.clear();
        _requesterCtrl.clear();
        _docCtrl.clear();
      });
    }
  }
}
