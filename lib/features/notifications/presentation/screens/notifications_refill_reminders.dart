import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:medicare/core/constants/app_colors.dart';
import 'package:medicare/core/widgets/common_widgets.dart';
import 'package:medicare/features/medicine/presentation/providers/medicine_provider.dart';

class NotificationsRefillReminders extends StatelessWidget {
  const NotificationsRefillReminders({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MedicineProvider>();
    final reminders = provider.pending;
    final refills = provider.needingRefill;

    return ScreenShell(
      title: 'Notifications & Reminders',
      child: PageBody(
        children: [
          const Text(
            'Stay updated with your medicine routine.',
            style: TextStyle(fontSize: 16),
          ),
          const SectionTitle('Refill Reminders'),
          if (refills.isEmpty)
            const InfoCard(
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.check_circle, color: AppColors.success),
                title: Text('No refills needed'),
                subtitle: Text('All your medicines are well stocked.'),
              ),
            )
          else
            ...refills.map(
              (medicine) => InfoCard(
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const CircleAvatar(
                    backgroundColor: AppColors.softBlue,
                    child: Icon(
                      Icons.inventory_2_outlined,
                      color: AppColors.warning,
                    ),
                  ),
                  title: Text(medicine.name),
                  subtitle: Text(
                    'Only ${medicine.stock} left. Time to refill.',
                  ),
                  trailing: TextButton(
                    onPressed: () {
                      provider.refill(medicine.id);
                      showFeedback(
                        context,
                        '${medicine.name} marked as refilled',
                      );
                    },
                    child: const Text('Refilled'),
                  ),
                  onTap: () => Navigator.pushNamed(
                    context,
                    '/details',
                    arguments: medicine,
                  ),
                ),
              ),
            ),
          const SectionTitle('Today'),
          if (reminders.isEmpty)
            const EmptyState(
              icon: Icons.notifications_off_outlined,
              title: 'No medicine reminders',
              message: 'Pending medicines will appear here.',
            )
          else
            ...reminders.map(
              (medicine) => InfoCard(
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const CircleAvatar(
                    backgroundColor: AppColors.softBlue,
                    child: Icon(Icons.alarm, color: AppColors.primary),
                  ),
                  title: Text(medicine.name),
                  subtitle: Text('Scheduled for ${medicine.time}.'),
                  onTap: () => Navigator.pushNamed(
                    context,
                    '/details',
                    arguments: medicine,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
