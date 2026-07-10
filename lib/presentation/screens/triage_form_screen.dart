import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/models/sync_state.dart';
import '../../domain/models/triage_record.dart';
import '../../domain/models/triage_status.dart';
import '../providers/app_providers.dart';
import '../validators/triage_form_validator.dart';
import '../widgets/connectivity_banner.dart';
import '../widgets/priority_selector.dart';

class TriageFormScreen extends ConsumerStatefulWidget {
  const TriageFormScreen({super.key});

  @override
  ConsumerState<TriageFormScreen> createState() => _TriageFormScreenState();
}

class _TriageFormScreenState extends ConsumerState<TriageFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _patientNameController = TextEditingController();
  final _conditionController = TextEditingController();

  int? _selectedPriority;
  TriageStatus _selectedStatus = TriageStatus.pending;
  String? _priorityError;
  bool _showCriticalBanner = false;

  @override
  void dispose() {
    _patientNameController.dispose();
    _conditionController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    final priorityError =
        TriageFormValidator.validatePriority(_selectedPriority);

    setState(() {
      _priorityError = priorityError;
    });

    if (!_formKey.currentState!.validate() || priorityError != null) {
      return;
    }

    final message = await ref.read(triageFormProvider.notifier).submit(
          patientName: _patientNameController.text,
          conditionDescription: _conditionController.text,
          priorityLevel: _selectedPriority!,
          status: _selectedStatus,
        );

    if (!mounted) return;

    if (message != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: message.contains('locally')
              ? AppColors.offlineAmber
              : AppColors.syncedGreen,
        ),
      );

      _patientNameController.clear();
      _conditionController.clear();
      setState(() {
        _selectedPriority = null;
        _selectedStatus = TriageStatus.pending;
        _showCriticalBanner = false;
        _priorityError = null;
      });
      _formKey.currentState!.reset();
    }
  }

  void _onPriorityChanged(int priority) {
    setState(() {
      _selectedPriority = priority;
      _priorityError = null;
      _showCriticalBanner = priority <= 2;
    });
  }

  @override
  Widget build(BuildContext context) {
    final submitState = ref.watch(triageFormProvider);
    final isSubmitting = submitState.isLoading;

    return Scaffold(
      body: Column(
        children: [
          SafeArea(
            bottom: false,
            child: Container(
              width: double.infinity,
              color: AppColors.headerBar,
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'TRIAGE INTAKE',
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(fontSize: 20),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'Field Paramedic — Rapid Patient Log',
                          style: TextStyle(color: Colors.white70, fontSize: 12.5),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  const PendingSyncBadge(),
                ],
              ),
            ),
          ),
          const ConnectivityBanner(),
          Expanded(
            child: CustomScrollView(
              slivers: [
                if (_showCriticalBanner)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                      child: _CriticalAlertBanner(priority: _selectedPriority!),
                    ),
                  ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          TextFormField(
                            controller: _patientNameController,
                            decoration: const InputDecoration(
                              labelText: 'Patient Name',
                              prefixIcon: Icon(Icons.person_outline),
                            ),
                            textInputAction: TextInputAction.next,
                            textCapitalization: TextCapitalization.words,
                            validator: TriageFormValidator.validatePatientName,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _conditionController,
                            decoration: const InputDecoration(
                              labelText: 'Condition Description',
                              prefixIcon: Icon(Icons.medical_information_outlined),
                              alignLabelWithHint: true,
                            ),
                            maxLines: 3,
                            textInputAction: TextInputAction.done,
                            textCapitalization: TextCapitalization.sentences,
                            validator: TriageFormValidator.validateCondition,
                          ),
                          const SizedBox(height: 22),
                          PrioritySelector(
                            selectedPriority: _selectedPriority,
                            onChanged: _onPriorityChanged,
                            errorText: _priorityError,
                          ),
                          const SizedBox(height: 22),
                          Text(
                            'STATUS',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.6,
                                  fontSize: 13,
                                ),
                          ),
                          const SizedBox(height: 10),
                          SegmentedButton<TriageStatus>(
                            segments: TriageStatus.values
                                .map(
                                  (status) => ButtonSegment(
                                    value: status,
                                    label: Text(status.label),
                                    icon: Icon(
                                      status == TriageStatus.pending
                                          ? Icons.hourglass_top
                                          : Icons.airport_shuttle,
                                    ),
                                  ),
                                )
                                .toList(),
                            selected: {_selectedStatus},
                            onSelectionChanged: (selection) {
                              setState(() => _selectedStatus = selection.first);
                            },
                          ),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: _RecentRecordsSection()),
                const SliverToBoxAdapter(child: SizedBox(height: 16)),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(top: BorderSide(color: AppColors.borderMuted)),
              ),
              child: ElevatedButton(
                onPressed: isSubmitting ? null : _handleSubmit,
                child: isSubmitting
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : const Text('LOG PATIENT'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CriticalAlertBanner extends StatelessWidget {
  const _CriticalAlertBanner({required this.priority});

  final int priority;

  @override
  Widget build(BuildContext context) {
    final color = AppTheme.priorityColor(priority);
    final label = priority == 1 ? 'LIFE-THREATENING' : 'URGENT RESPONSE REQUIRED';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.borderStrong, width: 1.4),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning_amber_rounded, color: Colors.white, size: 26),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppTheme.priorityLabel(priority),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RecentRecordsSection extends ConsumerWidget {
  const _RecentRecordsSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recordsAsync = ref.watch(allRecordsProvider);

    return recordsAsync.when(
      data: (records) {
        if (records.isEmpty) {
          return const SizedBox.shrink();
        }

        final recent = records.take(5).toList();

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Divider(height: 1),
              const SizedBox(height: 18),
              Text(
                'RECENT SUBMISSIONS',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.6,
                      fontSize: 13,
                    ),
              ),
              const SizedBox(height: 10),
              ...recent.map((record) => _RecordTile(record: record)),
            ],
          ),
        );
      },
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
    );
  }
}

class _RecordTile extends StatelessWidget {
  const _RecordTile({required this.record});

  final TriageRecord record;

  @override
  Widget build(BuildContext context) {
    final priorityColor = AppTheme.priorityColor(record.priorityLevel);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.borderMuted),
      ),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          children: [
            Container(width: 6, color: priorityColor),
            Expanded(
              child: ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                leading: Text(
                  'P${record.priorityLevel}',
                  style: TextStyle(
                    color: priorityColor,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
                title: Text(
                  record.patientName,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                subtitle: Text(
                  record.conditionDescription,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
                trailing: _SyncIcon(syncState: record.syncState),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SyncIcon extends StatelessWidget {
  const _SyncIcon({required this.syncState});

  final SyncState syncState;

  @override
  Widget build(BuildContext context) {
    return switch (syncState) {
      SyncState.synced =>
        const Icon(Icons.cloud_done, color: AppColors.syncedGreen, size: 20),
      SyncState.syncing => const SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      SyncState.failed =>
        const Icon(Icons.cloud_off, color: AppColors.criticalRed, size: 20),
      SyncState.pending =>
        const Icon(Icons.schedule, color: AppColors.offlineAmber, size: 20),
    };
  }
}
