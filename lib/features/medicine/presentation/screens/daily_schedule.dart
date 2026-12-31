import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:medicare/core/constants/app_colors.dart';
import 'package:medicare/core/widgets/common_widgets.dart';
import 'package:medicare/features/medicine/domain/entities/medicine_entity.dart';
import 'package:medicare/features/medicine/presentation/providers/medicine_provider.dart';

class DailySchedule extends StatelessWidget {
  const DailySchedule({super.key});

  Widget _group(
    BuildContext context,
    String title,
    IconData icon,
    List<MedicineEntity> items,
  ) {
    if (items.isEmpty) return const SizedBox.shrink();
    final provider = context.read<MedicineProvider>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 16, bottom: 10),
          child: Row(
            children: [
              Icon(icon, color: AppColors.primary, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        ...items.map(
          (medicine) => Dismissible(
            key: ValueKey('schedule_${medicine.id}'),
            direction: DismissDirection.startToEnd,
            confirmDismiss: (_) async {
              provider.setTaken(medicine.id, !medicine.isTaken);
              showFeedback(
                context,
                medicine.isTaken
                    ? '${medicine.name} marked as not taken'
                    : '${medicine.name} marked as taken',
              );
              return false; // keep the tile, only update its status
            },
            background: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.only(left: 20),
              alignment: Alignment.centerLeft,
              decoration: BoxDecoration(
                color: AppColors.success,
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Icon(Icons.check, color: Colors.white),
            ),
            child: MedicineTile(
              name: medicine.name,
              dose: medicine.dose,
              time: medicine.time,
              status: medicine.isTaken ? 'Taken' : 'Upcoming',
              onTap: () =>
                  Navigator.pushNamed(context, '/details', arguments: medicine),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MedicineProvider>();
    final all = provider.sortedByTime;
    final morning = all.where((m) => m.minutesOfDay < 12 * 60).toList();
    final afternoon = all
        .where((m) => m.minutesOfDay >= 12 * 60 && m.minutesOfDay < 17 * 60)
        .toList();
    final evening = all.where((m) => m.minutesOfDay >= 17 * 60).toList();

    return ScreenShell(
      title: 'Daily Schedule',
      child: PageBody(
        children: all.isEmpty
            ? [
                EmptyState(
                  icon: Icons.event_available_outlined,
                  title: 'No medicines scheduled',
                  message: 'Add a medicine to see it in your daily schedule.',
                  actionLabel: 'Add Medicine',
                  onAction: () => Navigator.pushNamed(context, '/add-medicine'),
                ),
              ]
            : [
                Text(
                  '${provider.taken.length} of ${all.length} taken - '
                  'swipe a medicine right to mark it as taken.',
                ),
                _group(context, 'Morning', Icons.wb_sunny_outlined, morning),
                _group(
                  context,
                  'Afternoon',
                  Icons.wb_cloudy_outlined,
                  afternoon,
                ),
                _group(context, 'Evening', Icons.nights_stay_outlined, evening),
              ],
      ),
    );
  }
}
