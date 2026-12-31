import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:medicare/core/utils/validators.dart';
import 'package:medicare/core/widgets/common_widgets.dart';
import 'package:medicare/features/medicine/domain/entities/medicine_entity.dart';
import 'package:medicare/features/medicine/presentation/providers/medicine_provider.dart';

/// Used for both adding a new medicine and editing an existing one.
/// To edit, pass a [MedicineEntity] as the route argument.
class AddMedicine extends StatefulWidget {
  const AddMedicine({super.key});
  @override
  State<AddMedicine> createState() => _AddMedicineState();
}

class _AddMedicineState extends State<AddMedicine> {
  final _formKey = GlobalKey<FormState>();
  final name = TextEditingController();
  final dose = TextEditingController();
  final notes = TextEditingController();
  final stock = TextEditingController(text: '30');
  String medicineType = 'Tablet';
  TimeOfDay time = const TimeOfDay(hour: 8, minute: 0);
  MedicineEntity? _editing;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is MedicineEntity) {
      _editing = args;
      name.text = args.name;
      dose.text = args.dose;
      notes.text = args.instructions;
      stock.text = '${args.stock}';
      medicineType = args.type;
      final minutes = args.minutesOfDay;
      time = TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60);
    }
  }

  @override
  void dispose() {
    name.dispose();
    dose.dispose();
    notes.dispose();
    stock.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      showFeedback(context, 'Please fix the errors in the form', error: true);
      return;
    }
    final provider = context.read<MedicineProvider>();
    final medicine = MedicineEntity(
      id: _editing?.id ?? '',
      name: name.text.trim(),
      dose: dose.text.trim(),
      type: medicineType,
      time: time.format(context),
      instructions: notes.text.trim(),
      stock: int.parse(stock.text.trim()),
      isTaken: _editing?.isTaken ?? false,
    );
    final messenger = ScaffoldMessenger.of(context);
    if (provider.isBusy) return;
    final success = _editing == null
        ? await provider.addMedicine(medicine)
        : await provider.updateMedicine(medicine);
    if (!mounted) return;
    if (!success) {
      showFeedback(context, 'Save failed. Check the server.', error: true);
      return;
    }
    Navigator.pop(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            _editing == null ? 'Medicine saved' : 'Medicine updated',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = _editing != null;
    return ScreenShell(
      title: isEditing ? 'Edit Medicine' : 'Add Medicine',
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: PageBody(
          children: [
            const Text(
              'Medicine information',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: name,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.words,
              validator: Validators.medicineName,
              decoration: const InputDecoration(
                labelText: 'Medicine Name',
                prefixIcon: Icon(Icons.medication),
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: dose,
              textInputAction: TextInputAction.next,
              validator: Validators.dosage,
              decoration: const InputDecoration(
                labelText: 'Dosage',
                hintText: 'e.g. 1 tablet',
              ),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: medicineType,
              decoration: const InputDecoration(labelText: 'Medicine Type'),
              items: ['Tablet', 'Capsule', 'Syrup', 'Drops', 'Other']
                  .map(
                    (value) =>
                        DropdownMenuItem(value: value, child: Text(value)),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => medicineType = value);
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: stock,
              keyboardType: TextInputType.number,
              validator: Validators.stock,
              decoration: const InputDecoration(
                labelText: 'Quantity in stock',
                prefixIcon: Icon(Icons.inventory_2_outlined),
                helperText: 'You get a refill reminder when 10 or fewer remain',
              ),
            ),
            const SizedBox(height: 14),
            InfoCard(
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Reminder time'),
                subtitle: Text(time.format(context)),
                trailing: const Icon(Icons.access_time),
                onTap: () async {
                  final selected = await showTimePicker(
                    context: context,
                    initialTime: time,
                  );
                  if (selected != null) setState(() => time = selected);
                },
              ),
            ),
            TextFormField(
              controller: notes,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Instructions',
                hintText: 'Before or after food',
              ),
            ),
            const SizedBox(height: 20),
            primaryButton(
              isEditing ? 'Update Medicine' : 'Save Medicine',
              _save,
            ),
          ],
        ),
      ),
    );
  }
}
