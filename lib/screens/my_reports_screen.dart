import 'package:flutter/material.dart';

import '../models/fault_model.dart';
import '../services/auth_service.dart';
import '../services/fault_service.dart';
import '../widgets/background_shell.dart';
import '../widgets/fault_card.dart';
import '../widgets/glass_card.dart';

class MyReportsScreen extends StatelessWidget {
  const MyReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final faultService = FaultService();
    final authService = AuthService();

    return FutureBuilder<void>(
      future: authService.ensureAnonymousUser(),
      builder: (context, authSnapshot) {
        if (authSnapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        return BackgroundShell(
          title: 'My Reports',
          showBack: true,
          child: GlassCard(
            width: 760,
            child: StreamBuilder<List<FaultModel>>(
              stream: faultService.getFaults(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  );
                }

                if (snapshot.hasError) {
                  return Text(
                    'Error: ${snapshot.error}',
                    style: const TextStyle(color: Colors.white),
                  );
                }

                final faults = snapshot.data ?? [];

                if (faults.isEmpty) {
                  return const Text(
                    'You have not submitted any reports yet.',
                    style: TextStyle(color: Colors.white),
                  );
                }

                return ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: faults.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 14),
                  itemBuilder: (context, index) {
                    final fault = faults[index];

                    return FaultCard(
                      fault: fault,
                      bottomSection: Text(
                        fault.status == 'resolved'
                            ? 'Your report has been resolved.'
                            : fault.status == 'in progress'
                            ? 'Your report is currently in progress.'
                            : 'Your report has been received.',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        );
      },
    );
  }
}