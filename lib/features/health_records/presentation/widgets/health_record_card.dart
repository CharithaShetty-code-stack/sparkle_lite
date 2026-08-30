import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../data/models/health_record.dart';
import '../../../../core/widgets/sparkle_ui.dart';

class HealthRecordCard extends StatelessWidget {
  const HealthRecordCard({
    required this.record,
    required this.onTap,
    super.key,
  });

  final HealthRecord record;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SparkleCard(
      onTap: onTap,
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          SparkleIconTile(icon: _iconFor(record.recordType)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  record.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 5),
                Text(
                  '${record.recordType.label} • ${DateFormat.yMMMd().format(record.recordDate)}',
                ),
                if (record.doctorOrClinicName case final name?) ...[
                  const SizedBox(height: 4),
                  Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
                ],
              ],
            ),
          ),
          const Icon(Icons.chevron_right),
        ],
      ),
    );
  }

  IconData _iconFor(HealthRecordType type) => switch (type) {
    HealthRecordType.labReport => Icons.science_outlined,
    HealthRecordType.prescription => Icons.receipt_long_outlined,
    HealthRecordType.scanReport => Icons.image_outlined,
    HealthRecordType.doctorVisitNote => Icons.note_alt_outlined,
    HealthRecordType.vaccinationRecord => Icons.vaccines_outlined,
    HealthRecordType.other => Icons.description_outlined,
  };
}
