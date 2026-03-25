import 'package:flutter/material.dart';

import '../models/fault_model.dart';
import '../services/fault_service.dart';
import '../widgets/background_shell.dart';
import '../widgets/fault_status_chip.dart';
import '../widgets/glass_card.dart';

class FaultDetailsScreen extends StatelessWidget {
  final FaultModel fault;

  const FaultDetailsScreen({
    super.key,
    required this.fault,
  });

  @override
  Widget build(BuildContext context) {
    final FaultService faultService = FaultService();

    Future<void> updateStatus(String status) async {
      await faultService.updateFaultStatus(fault.id, status);

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Status updated to $status')),
      );

      Navigator.pop(context);
    }

    return BackgroundShell(
      title: 'Fault Details',
      showBack: true,
      child: GlassCard(
        width: 760,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    fault.type,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                FaultStatusChip(status: fault.status),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              fault.description,
              style: const TextStyle(color: Colors.white70, fontSize: 16),
            ),
            const SizedBox(height: 12),
            Text(
              'Location: ${fault.location}',
              style: const TextStyle(color: Colors.white, fontSize: 16),
            ),
            const SizedBox(height: 16),
            if (fault.photoUrl.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.network(
                  fault.photoUrl,
                  width: double.infinity,
                  height: 260,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    height: 160,
                    color: Colors.black26,
                    alignment: Alignment.center,
                    child: const Text(
                      'Image failed to load',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 20),
            const Text(
              'Update Status',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton(
                  onPressed: () => updateStatus('new'),
                  child: const Text('New'),
                ),
                FilledButton(
                  onPressed: () => updateStatus('in progress'),
                  child: const Text('In Progress'),
                ),
                FilledButton(
                  onPressed: () => updateStatus('resolved'),
                  child: const Text('Resolved'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}