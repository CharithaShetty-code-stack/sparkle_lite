import 'symptom_log.dart';

List<FlowLevel> allowedFlowLevels(PeriodStatus? status) {
  return switch (status) {
    PeriodStatus.noPeriod => const [FlowLevel.none],
    PeriodStatus.periodStarted || PeriodStatus.periodOngoing => const [
      FlowLevel.light,
      FlowLevel.medium,
      FlowLevel.heavy,
    ],
    PeriodStatus.periodEnded => const [FlowLevel.none, FlowLevel.light],
    null => const [],
  };
}

FlowLevel? resolveFlowForStatus(PeriodStatus status, FlowLevel? current) {
  final allowed = allowedFlowLevels(status);
  if (status == PeriodStatus.noPeriod) return FlowLevel.none;
  return allowed.contains(current) ? current : null;
}

String? validatePeriodStatus(PeriodStatus? status) {
  return status == null ? 'Select a period status.' : null;
}

String? validateMood(Mood? mood) {
  return mood == null ? 'Select a mood.' : null;
}

String? validateFlow(PeriodStatus? status, FlowLevel? flow) {
  if (flow == null) return 'Select a flow level.';
  if (!allowedFlowLevels(status).contains(flow)) {
    return 'Choose a flow level that matches the period status.';
  }
  return null;
}
