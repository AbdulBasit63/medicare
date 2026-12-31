import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:medicare/core/constants/app_colors.dart';
import 'package:medicare/core/widgets/common_widgets.dart';
import 'package:medicare/features/medicine/domain/entities/medicine_entity.dart';
import 'package:medicare/features/medicine/presentation/providers/medicine_provider.dart';

class MedicineList extends StatelessWidget {
  const MedicineList({super.key});

  @override
  Widget build(BuildContext context) {
    final medicines = context.watch<MedicineProvider>().medicines;
    return ScreenShell(
      title: 'My Medicines',
      actions: [
        IconButton(
          tooltip: 'Search',
          onPressed: () =>
              showSearch(context: context, delegate: _MedicineSearch()),
          icon: const Icon(Icons.search),
        ),
      ],
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add medicine',
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        onPressed: () => Navigator.pushNamed(context, '/add-medicine'),
        child: const Icon(Icons.add),
      ),
      child: PageBody(
        children: [
          Text(
            medicines.isEmpty
                ? 'Keep track of all your medicines.'
                : '${medicines.length} medicine${medicines.length == 1 ? '' : 's'} added',
          ),
          const SizedBox(height: 18),
          if (medicines.isEmpty)
            EmptyState(
              icon: Icons.medication_outlined,
              title: 'No medicines added yet',
              message: 'Tap the button below to add your first medicine.',
              actionLabel: 'Add Medicine',
              onAction: () => Navigator.pushNamed(context, '/add-medicine'),
            )
          else
            ...medicines.map((medicine) => _tile(context, medicine)),
          const SizedBox(height: 70),
        ],
      ),
    );
  }
}

Widget _tile(BuildContext context, MedicineEntity medicine) => MedicineTile(
  name: medicine.name,
  dose: '${medicine.dose} - ${medicine.type}',
  time: medicine.time,
  status: medicine.isTaken ? 'Taken' : 'Upcoming',
  onTap: () => Navigator.pushNamed(context, '/details', arguments: medicine),
);

class _MedicineSearch extends SearchDelegate<void> {
  @override
  List<Widget>? buildActions(BuildContext context) => [
    IconButton(onPressed: () => query = '', icon: const Icon(Icons.clear)),
  ];

  @override
  Widget? buildLeading(BuildContext context) => IconButton(
    onPressed: () => close(context, null),
    icon: const Icon(Icons.arrow_back),
  );

  Widget _results(BuildContext context) {
    final all = context.read<MedicineProvider>().medicines;
    final text = query.trim().toLowerCase();
    final matches = text.isEmpty
        ? all
        : all
              .where(
                (m) =>
                    m.name.toLowerCase().contains(text) ||
                    m.type.toLowerCase().contains(text),
              )
              .toList();
    if (matches.isEmpty) {
      return EmptyState(
        icon: Icons.search_off,
        title: 'No medicines found',
        message: text.isEmpty
            ? 'You have not added any medicines yet.'
            : 'Nothing matches "$query".',
      );
    }
    return ListView(
      padding: const EdgeInsets.all(20),
      children: matches.map((m) => _tile(context, m)).toList(),
    );
  }

  @override
  Widget buildResults(BuildContext context) => _results(context);

  @override
  Widget buildSuggestions(BuildContext context) => _results(context);
}
