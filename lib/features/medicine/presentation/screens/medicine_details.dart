import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:medicare/core/constants/app_colors.dart';
import 'package:medicare/core/widgets/common_widgets.dart';
import 'package:medicare/features/medicine/domain/entities/medicine_entity.dart';
import 'package:medicare/features/medicine/presentation/providers/medicine_provider.dart';

class MedicineDetails extends StatelessWidget {
  const MedicineDetails({super.key});

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    final provider = context.watch<MedicineProvider>();
    // Always read the latest copy so changes (taken/refill/edit) show instantly.
    final medicine = args is MedicineEntity ? provider.byId(args.id) : null;

    if (medicine == null) {
      return const ScreenShell(
        title: 'Medicine Details',
        child: PageBody(
          children: [
            EmptyState(
              icon: Icons.help_outline,
              title: 'No medicine selected',
              message: 'Go back and choose a medicine from the list.',
            ),
          ],
        ),
      );
    }

    return ScreenShell(
      title: 'Medicine Details',
      actions: [
        IconButton(
          tooltip: 'Edit',
          onPressed: () => Navigator.pushNamed(
            context,
            '/add-medicine',
            arguments: medicine,
          ),
          icon: const Icon(Icons.edit_outlined),
        ),
      ],
      child: PageBody(
        children: [
          InfoCard(
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 38,
                  backgroundColor: AppColors.softBlue,
                  child: Icon(
                    Icons.medication,
                    size: 42,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  medicine.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text('${medicine.type} - ${medicine.dose}'),
                const SizedBox(height: 10),
                Chip(
                  avatar: Icon(
                    medicine.isTaken ? Icons.check_circle : Icons.schedule,
                    size: 18,
                    color: medicine.isTaken
                        ? AppColors.success
                        : AppColors.primary,
                  ),
                  label: Text(medicine.isTaken ? 'Taken today' : 'Upcoming'),
                ),
                const Divider(),
                ListTile(
                  title: const Text('Dosage'),
                  subtitle: Text(medicine.dose),
                  leading: const Icon(Icons.medication_liquid),
                ),
                ListTile(
                  title: const Text('Schedule'),
                  subtitle: Text(medicine.time),
                  leading: const Icon(Icons.schedule),
                ),
                ListTile(
                  title: const Text('Stock remaining'),
                  subtitle: Text(
                    medicine.needsRefill
                        ? '${medicine.stock} left - refill needed'
                        : '${medicine.stock} left',
                  ),
                  leading: Icon(
                    Icons.inventory_2_outlined,
                    color: medicine.needsRefill ? AppColors.warning : null,
                  ),
                ),
                ListTile(
                  title: const Text('Instructions'),
                  subtitle: Text(
                    medicine.instructions.isEmpty
                        ? 'No instructions provided'
                        : medicine.instructions,
                  ),
                  leading: const Icon(Icons.info_outline),
                ),
              ],
            ),
          ),
          primaryButton(medicine.isTaken ? 'Undo Taken' : 'Mark as Taken', () {
            provider.setTaken(medicine.id, !medicine.isTaken);
            showFeedback(
              context,
              medicine.isTaken
                  ? 'Marked as not taken'
                  : '${medicine.name} marked as taken',
            );
          }),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.danger,
                side: const BorderSide(color: AppColors.danger),
              ),
              icon: const Icon(Icons.delete_outline),
              label: const Text('Delete Medicine'),
              onPressed: () async {
                final messenger = ScaffoldMessenger.of(context);
                final navigator = Navigator.of(context);
                final ok = await confirmDialog(
                  context,
                  title: 'Delete medicine?',
                  message: 'This will remove ${medicine.name} from your list.',
                  confirmLabel: 'Delete',
                );
                if (!ok) return;
                provider.deleteMedicine(medicine.id);
                navigator.pop();
                messenger
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    SnackBar(
                      content: Text('${medicine.name} deleted'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
              },
            ),
          ),
        ],
      ),
    );
  }
}
