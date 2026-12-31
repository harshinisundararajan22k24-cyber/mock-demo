import 'package:material_ui/material_ui.dart';

import '../models/pet_models.dart';

class VetAppointment {
  VetAppointment({
    required this.clinicName,
    required this.vetName,
    required this.date,
    required this.time,
    required this.reason,
    required this.completed,
  });

  final String clinicName;
  final String vetName;
  final String date;
  final String time;
  final String reason;
  bool completed;
}

class VetAppointmentScreen extends StatefulWidget {
  const VetAppointmentScreen({super.key, required this.pet});

  final PetProfile pet;

  @override
  State<VetAppointmentScreen> createState() => _VetAppointmentScreenState();
}

class _VetAppointmentScreenState extends State<VetAppointmentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _clinicController = TextEditingController();
  final _vetController = TextEditingController();
  final _dateController = TextEditingController();
  final _timeController = TextEditingController();
  final _reasonController = TextEditingController();

  final List<VetAppointment> _appointments = [
    VetAppointment(
      clinicName: 'Happy Paws Vet Clinic',
      vetName: 'Dr. Ananya Rao',
      date: 'Jan 22, 2027',
      time: '10:30 AM',
      reason: 'Annual wellness checkup & vaccination',
      completed: false,
    ),
    VetAppointment(
      clinicName: 'CareVet Animal Hospital',
      vetName: 'Dr. Vikram Nair',
      date: 'Nov 14, 2026',
      time: '4:00 PM',
      reason: 'Dental cleaning & weight review',
      completed: true,
    ),
  ];

  @override
  void dispose() {
    _clinicController.dispose();
    _vetController.dispose();
    _dateController.dispose();
    _timeController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  void _bookAppointment() {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _appointments.insert(
        0,
        VetAppointment(
          clinicName: _clinicController.text.trim(),
          vetName: _vetController.text.trim(),
          date: _dateController.text.trim(),
          time: _timeController.text.trim(),
          reason: _reasonController.text.trim(),
          completed: false,
        ),
      );
      _clinicController.clear();
      _vetController.clear();
      _dateController.clear();
      _timeController.clear();
      _reasonController.clear();
    });
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Appointment booked for ${widget.pet.name}!'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Veterinary Appointments'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Book Appointment for ${widget.pet.name}',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _clinicController,
                      decoration: const InputDecoration(
                        labelText: 'Clinic Name',
                        hintText: 'Happy Paws Vet Clinic',
                        prefixIcon: Icon(Icons.local_hospital_outlined),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(12)),
                        ),
                        isDense: true,
                      ),
                      validator: (v) =>
                          (v?.trim() ?? '').isEmpty ? 'Enter clinic name' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _vetController,
                      decoration: const InputDecoration(
                        labelText: 'Veterinarian Name',
                        hintText: 'Dr. Ananya Rao',
                        prefixIcon: Icon(Icons.person_outline_rounded),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(12)),
                        ),
                        isDense: true,
                      ),
                      validator: (v) =>
                          (v?.trim() ?? '').isEmpty ? 'Enter vet name' : null,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _dateController,
                            decoration: const InputDecoration(
                              labelText: 'Date',
                              hintText: 'Feb 12, 2027',
                              prefixIcon: Icon(Icons.calendar_today_outlined),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.all(
                                  Radius.circular(12),
                                ),
                              ),
                              isDense: true,
                            ),
                            validator: (v) => (v?.trim() ?? '').isEmpty
                                ? 'Enter date'
                                : null,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextFormField(
                            controller: _timeController,
                            decoration: const InputDecoration(
                              labelText: 'Time',
                              hintText: '10:30 AM',
                              prefixIcon: Icon(Icons.access_time_rounded),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.all(
                                  Radius.circular(12),
                                ),
                              ),
                              isDense: true,
                            ),
                            validator: (v) => (v?.trim() ?? '').isEmpty
                                ? 'Enter time'
                                : null,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _reasonController,
                      decoration: const InputDecoration(
                        labelText: 'Reason / Notes',
                        hintText: 'Checkup, vaccination, grooming...',
                        prefixIcon: Icon(Icons.notes_rounded),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(12)),
                        ),
                        isDense: true,
                      ),
                      validator: (v) =>
                          (v?.trim() ?? '').isEmpty ? 'Enter reason' : null,
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: _bookAppointment,
                      icon: const Icon(Icons.event_available_rounded),
                      label: const Text('Book Appointment'),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Appointment History',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          ..._appointments.map(
            (a) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: ListTile(
                  onTap: () => setState(() => a.completed = !a.completed),
                  leading: CircleAvatar(
                    backgroundColor: a.completed
                        ? const Color(0xFFE8F5E9)
                        : scheme.primaryContainer,
                    child: Icon(
                      a.completed
                          ? Icons.check_circle_rounded
                          : Icons.event_rounded,
                      color: a.completed
                          ? const Color(0xFF2E7D32)
                          : scheme.primary,
                    ),
                  ),
                  title: Text(
                    a.clinicName,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    '${a.vetName} • ${a.date} at ${a.time}\n${a.reason}',
                  ),
                  isThreeLine: true,
                  trailing: Chip(
                    label: Text(
                      a.completed ? 'Done' : 'Upcoming',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: a.completed
                            ? const Color(0xFF2E7D32)
                            : scheme.primary,
                      ),
                    ),
                    backgroundColor: a.completed
                        ? const Color(0xFFE8F5E9)
                        : scheme.primaryContainer,
                    side: BorderSide.none,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
