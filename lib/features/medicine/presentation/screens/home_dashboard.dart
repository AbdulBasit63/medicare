import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:medicare/core/constants/app_colors.dart';
import 'package:medicare/core/widgets/common_widgets.dart';
import 'package:medicare/features/auth/presentation/providers/auth_provider.dart';
import 'package:medicare/features/medicine/presentation/providers/medicine_provider.dart';

class HomeDashboard extends StatelessWidget {
  const HomeDashboard({super.key});

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  Widget _drawerItem(
    BuildContext context,
    IconData icon,
    String title,
    String route,
  ) => ListTile(
    leading: Icon(icon),
    title: Text(title),
    onTap: () {
      Navigator.pop(context); // close the drawer
      if (route != '/home') Navigator.pushNamed(context, route);
    },
  );

  Future<void> _logout(BuildContext context) async {
    final auth = context.read<AuthProvider>();
    final navigator = Navigator.of(context);
    final ok = await confirmDialog(
      context,
      title: 'Log out?',
      message: 'You will return to the login screen.',
      confirmLabel: 'Log out',
    );
    if (!ok) return;
    auth.logout();
    navigator.pushNamedAndRemoveUntil('/login', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MedicineProvider>();
    final auth = context.watch<AuthProvider>();
    final medicines = provider.medicines;
    final upcoming = provider.pending;
    final takenCount = provider.taken.length;
    final progress = medicines.isEmpty ? 0.0 : takenCount / medicines.length;
    final refillCount = provider.needingRefill.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'MediCare',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Notifications',
            onPressed: () => Navigator.pushNamed(context, '/notifications'),
            icon: Badge(
              isLabelVisible: refillCount > 0,
              label: Text('$refillCount'),
              child: const Icon(Icons.notifications_none),
            ),
          ),
          IconButton(
            tooltip: 'Profile',
            onPressed: () => Navigator.pushNamed(context, '/profile'),
            icon: const Icon(Icons.person_outline),
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: AppColors.primary),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  const Text(
                    'MediCare',
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    auth.displayName,
                    style: const TextStyle(color: Colors.white),
                  ),
                  if (auth.email.isNotEmpty)
                    Text(
                      auth.email,
                      style: const TextStyle(color: Colors.white70),
                    ),
                ],
              ),
            ),
            _drawerItem(context, Icons.home, 'Home', '/home'),
            _drawerItem(context, Icons.medication, 'Medicines', '/medicines'),
            _drawerItem(context, Icons.today, 'Daily Schedule', '/schedule'),
            _drawerItem(context, Icons.calendar_month, 'Calendar', '/calendar'),
            _drawerItem(context, Icons.history, 'History', '/history'),
            _drawerItem(
              context,
              Icons.notifications_active_outlined,
              'Notifications',
              '/notifications',
            ),
            _drawerItem(context, Icons.person, 'Profile', '/profile'),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: AppColors.danger),
              title: const Text('Log out'),
              onTap: () {
                Navigator.pop(context); // close the drawer first
                _logout(context);
              },
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        onPressed: () => Navigator.pushNamed(context, '/add-medicine'),
        icon: const Icon(Icons.add),
        label: const Text('Add Medicine'),
      ),
      body: PageBody(
        children: [
          Text(
            '${_greeting()}, ${auth.displayName}!',
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
          ),
          const Text('Stay on track with your health today.'),
          const SizedBox(height: 18),
          InfoCard(
            color: AppColors.navy,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Today's Progress",
                  style: TextStyle(color: Colors.white, fontSize: 18),
                ),
                const SizedBox(height: 12),
                Text(
                  medicines.isEmpty
                      ? 'No medicines added yet'
                      : '$takenCount of ${medicines.length} medicines taken',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: const BorderRadius.all(Radius.circular(8)),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 9,
                    color: AppColors.mint,
                    backgroundColor: Colors.white24,
                  ),
                ),
              ],
            ),
          ),
          if (refillCount > 0)
            InfoCard(
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(
                  Icons.warning_amber_rounded,
                  color: AppColors.warning,
                ),
                title: Text(
                  '$refillCount medicine${refillCount == 1 ? '' : 's'} running low',
                ),
                subtitle: const Text('Tap to view refill reminders'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.pushNamed(context, '/notifications'),
              ),
            ),
          const SectionTitle('Quick Actions'),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.pushNamed(context, '/medicines'),
                  icon: const Icon(Icons.medication),
                  label: const Text('Medicines'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.pushNamed(context, '/calendar'),
                  icon: const Icon(Icons.calendar_month),
                  label: const Text('Calendar'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.pushNamed(context, '/history'),
                  icon: const Icon(Icons.history),
                  label: const Text('History'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.pushNamed(context, '/schedule'),
                  icon: const Icon(Icons.today),
                  label: const Text('Schedule'),
                ),
              ),
            ],
          ),
          const SectionTitle('Upcoming Medicines'),
          if (medicines.isEmpty)
            EmptyState(
              icon: Icons.medication_outlined,
              title: 'No upcoming medicines',
              message: 'Add your first medicine to start tracking.',
              actionLabel: 'Add Medicine',
              onAction: () => Navigator.pushNamed(context, '/add-medicine'),
            )
          else if (upcoming.isEmpty)
            const EmptyState(
              icon: Icons.check_circle_outline,
              title: 'All done for today!',
              message: 'You have taken all your medicines.',
            )
          else
            ...upcoming.map(
              (medicine) => MedicineTile(
                name: medicine.name,
                dose: medicine.dose,
                time: medicine.time,
                onTap: () => Navigator.pushNamed(
                  context,
                  '/details',
                  arguments: medicine,
                ),
              ),
            ),
          const SizedBox(height: 6),
          primaryButton(
            'View Daily Schedule',
            () => Navigator.pushNamed(context, '/schedule'),
          ),
          const SizedBox(height: 70),
        ],
      ),
    );
  }
}
