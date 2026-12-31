import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/medicine_provider.dart';

/// Loading bar and error message shown above every screen.
class ServerStatus extends StatelessWidget {
  const ServerStatus({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MedicineProvider>();
    return Column(
      children: [
        Expanded(child: child),
        if (provider.isBusy) const LinearProgressIndicator(),
        if (provider.error != null)
          Material(
            color: Colors.red.shade700,
            child: SafeArea(
              top: false,
              child: ListTile(
                title: Text(
                  provider.error!,
                  style: const TextStyle(color: Colors.white),
                ),
                trailing: TextButton(
                  onPressed: provider.load,
                  child: const Text(
                    'Retry',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
