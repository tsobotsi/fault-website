import 'package:flutter/material.dart';

import '../models/fault_model.dart';
import '../services/fault_service.dart';
import '../widgets/background_shell.dart';
import '../widgets/fault_card.dart';
import '../widgets/glass_card.dart';
import 'fault_details_screen.dart';

class FaultListScreen extends StatefulWidget {
  final String initialFilter;

  const FaultListScreen({
    super.key,
    this.initialFilter = 'all',
  });

  @override
  State<FaultListScreen> createState() => _FaultListScreenState();
}

class _FaultListScreenState extends State<FaultListScreen> {
  final FaultService faultService = FaultService();
  late String selectedFilter;

  @override
  void initState() {
    super.initState();
    selectedFilter = widget.initialFilter;
  }

  @override
  Widget build(BuildContext context) {
    return BackgroundShell(
      title: 'Submitted Faults',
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

            final allFaults = snapshot.data ?? [];
            final faults = selectedFilter == 'all'
                ? allFaults
                : allFaults.where((f) => f.status == selectedFilter).toList();

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DropdownButtonFormField<String>(
                  value: selectedFilter,
                  dropdownColor: Colors.grey.shade900,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Filter by Status',
                    labelStyle: const TextStyle(color: Colors.white70),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.10),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: BorderSide(
                        color: Colors.white.withOpacity(0.20),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: const BorderSide(color: Colors.greenAccent),
                    ),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'all', child: Text('All')),
                    DropdownMenuItem(value: 'new', child: Text('New')),
                    DropdownMenuItem(
                      value: 'in progress',
                      child: Text('In Progress'),
                    ),
                    DropdownMenuItem(
                      value: 'resolved',
                      child: Text('Resolved'),
                    ),
                  ],
                  onChanged: (value) {
                    setState(() {
                      selectedFilter = value ?? 'all';
                    });
                  },
                ),
                const SizedBox(height: 16),
                if (faults.isEmpty)
                  const Text(
                    'No faults found.',
                    style: TextStyle(color: Colors.white),
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: faults.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 14),
                    itemBuilder: (context, index) {
                      final fault = faults[index];

                      return FaultCard(
                        fault: fault,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => FaultDetailsScreen(fault: fault),
                            ),
                          );
                        },
                        bottomSection: Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.white,
                                  side: const BorderSide(color: Colors.white70),
                                ),
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          FaultDetailsScreen(fault: fault),
                                    ),
                                  );
                                },
                                child: const Text('View Details'),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}