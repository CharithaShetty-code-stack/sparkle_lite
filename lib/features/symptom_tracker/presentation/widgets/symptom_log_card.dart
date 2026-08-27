import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../data/models/symptom_log.dart';

class SymptomLogCard extends StatelessWidget {
  const SymptomLogCard({required this.log, this.onTap, this.title, super.key});

  final SymptomLog log;
  final VoidCallback? onTap;
  final String? title;

  @override
  Widget build(BuildContext context) {
    final symptomSummary = log.symptoms
        .take(3)
        .map((item) => item.label)
        .join(' • ');
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (title case final heading?) ...[
                Text(heading, style: Theme.of(context).textTheme.labelLarge),
                const SizedBox(height: 8),
              ],
              Row(
                children: [
                  Expanded(
                    child: Text(
                      DateFormat.MMMd().format(log.date),
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  if (onTap != null) const Icon(Icons.chevron_right),
                ],
              ),
              const SizedBox(height: 8),
              Text('Pain ${log.painLevel}/10  •  ${log.periodStatus.label}'),
              if (symptomSummary.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(symptomSummary),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
