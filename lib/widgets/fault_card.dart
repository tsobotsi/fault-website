import 'package:flutter/material.dart';
import '../models/fault_model.dart';
import 'fault_status_chip.dart';

class FaultCard extends StatelessWidget {
  final FaultModel fault;
  final Widget? bottomSection;
  final VoidCallback? onTap;

  const FaultCard({
    super.key,
    required this.fault,
    this.bottomSection,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.14),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white.withOpacity(0.14)),
        ),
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
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                FaultStatusChip(status: fault.status),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              fault.description,
              style: const TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 8),
            Text(
              'Location: ${fault.location}',
              style: const TextStyle(color: Colors.white),
            ),
            if (fault.photoUrl.isNotEmpty) ...[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.network(
                  fault.photoUrl,
                  height: 220,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    height: 120,
                    color: Colors.black26,
                    alignment: Alignment.center,
                    child: const Text(
                      'Image failed to load',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ),
            ],
            if (bottomSection != null) ...[
              const SizedBox(height: 12),
              bottomSection!,
            ],
          ],
        ),
      ),
    );
  }
}