import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:medicare/core/widgets/common_widgets.dart';
import 'package:medicare/features/medicine/presentation/providers/medicine_provider.dart';

class MedicineHistory extends StatefulWidget {
  const MedicineHistory({super.key});
  @override
  State<MedicineHistory> createState() => _MedicineHistoryState();
}

class _MedicineHistoryState extends State<MedicineHistory> {
  String _filter = 'All';

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MedicineProvider>();
    final all = provider.sortedByTime;
    final items = switch (_filter) {
      'Taken' => all.where((m) => m.isTaken).toList(),
      'Pending' => all.where((m) => !m.isTaken).toList(),
      _ => all,
    };

    return ScreenShell(
      title: 'Medicine History',
      child: PageBody(
        children: [
          const Text(
            'Your recent medicine activity',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: ['All', 'Taken', 'Pending']
                .map(
                  (label) => ChoiceChip(
                    label: Text(label),
                    selected: _filter == label,
                    onSelected: (_) => setState(() => _filter = label),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 12),
          if (items.isEmpty)
            EmptyState(
              icon: Icons.history,
              title: all.isEmpty
                  ? 'No medicine history yet'
                  : 'Nothing under "$_filter"',
              message: all.isEmpty
                  ? 'Add and take medicines to build your history.'
                  : 'Try a different filter.',
            )
          else
            ...items.map(
              (medicine) => MedicineTile(
                name: medicine.name,
                dose: medicine.dose,
                time: medicine.time,
                status: medicine.isTaken ? 'Taken' : 'Pending',
                onTap: () => Navigator.pushNamed(
                  context,
                  '/details',
                  arguments: medicine,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
