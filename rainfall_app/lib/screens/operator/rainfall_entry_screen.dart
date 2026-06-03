// lib/screens/operator/rainfall_entry_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/station_provider.dart';
import '../../providers/submission_provider.dart';
import '../../providers/auth_provider.dart';

class RainfallEntryScreen extends ConsumerStatefulWidget {
  final String stationId;
  const RainfallEntryScreen({super.key, required this.stationId});

  @override
  ConsumerState<RainfallEntryScreen> createState() => _RainfallEntryScreenState();
}

class _RainfallEntryScreenState extends ConsumerState<RainfallEntryScreen> {
  final _rainfallCtrl = TextEditingController();
  final _remarksCtrl  = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _submitting = false;
  bool _submitted  = false;

  @override
  void dispose() {
    _rainfallCtrl.dispose();
    _remarksCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);

    final stations = ref.read(stationProvider);
    final station  = stations.firstWhere((s) => s.id == widget.stationId);
    final offline  = ref.read(offlineModeProvider);
    final user     = ref.read(authProvider);

    // Simulate station coords as user position (GPS verified on previous screen)
    await Future.delayed(const Duration(milliseconds: 900));

    ref.read(submissionProvider.notifier).addSubmission(
      stationId:       widget.stationId,
      rainfallMm:      double.parse(_rainfallCtrl.text),
      latitude:        station.location.latitude,
      longitude:       station.location.longitude,
      operatorId:      user?.username ?? '',
      remarks:         _remarksCtrl.text.trim(),
      simulateOffline: offline,
    );

    if (mounted) setState(() { _submitting = false; _submitted = true; });
  }

  @override
  Widget build(BuildContext context) {
    final stations = ref.watch(stationProvider);
    final station  = stations.firstWhere((s) => s.id == widget.stationId);
    final offline  = ref.watch(offlineModeProvider);
    final now      = DateTime.now();

    if (_submitted) {
      return Scaffold(
        backgroundColor: AppColors.scaffoldBg,
        appBar: AppBar(title: const Text('Submission Result')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: offline ? AppColors.yellowBg : AppColors.greenBg,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  offline ? Icons.cloud_off : Icons.cloud_done,
                  size: 64,
                  color: offline ? AppColors.yellow : AppColors.green,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                offline ? 'Saved Offline' : 'Submitted Successfully',
                style: TextStyle(
                  fontSize: 24, fontWeight: FontWeight.w800,
                  color: offline ? AppColors.yellow : AppColors.green,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                offline
                    ? 'Entry saved locally. Will sync when internet is available.'
                    : 'Rainfall data uploaded to server. Station status → Green.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE0E0E0)),
                ),
                child: Column(children: [
                  _InfoRow('Station', station.id),
                  _InfoRow('Rainfall', '${_rainfallCtrl.text} mm'),
                  _InfoRow('Time', DateFormat('dd MMM yyyy HH:mm').format(now)),
                  _InfoRow('Status', offline ? '🟡 Pending Sync' : '🟢 Synced'),
                ]),
              ),
              const SizedBox(height: 28),
              Row(children: [
                Expanded(child: OutlinedButton.icon(
                  icon: const Icon(Icons.home_outlined),
                  label: const Text('Back to Home'),
                  onPressed: () => context.go('/home'),
                )),
                const SizedBox(width: 12),
                if (offline) Expanded(child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.yellow),
                  icon: const Icon(Icons.sync),
                  label: const Text('View Queue'),
                  onPressed: () => context.push('/offline-queue'),
                )),
              ]),
            ]),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        title: Text('Enter Rainfall · ${station.id}'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            // Station info header
            Card(
              color: AppColors.primary.withOpacity(0.05),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(children: [
                  const Icon(Icons.sensors, color: AppColors.primary, size: 28),
                  const SizedBox(width: 14),
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(station.id, style: const TextStyle(
                        fontSize: 12, color: AppColors.textSecondary,
                        letterSpacing: 0.5, fontWeight: FontWeight.w500)),
                    Text(station.name, style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                  ]),
                ]),
              ),
            ),
            const SizedBox(height: 20),

            // Timestamp (auto)
            const Text('Timestamp', style: TextStyle(
                fontWeight: FontWeight.w600, color: AppColors.textSecondary, fontSize: 13)),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFB0BEC5)),
              ),
              child: Row(children: [
                const Icon(Icons.access_time, color: AppColors.textHint, size: 18),
                const SizedBox(width: 10),
                Text(DateFormat('dd MMM yyyy  HH:mm').format(now),
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                const Spacer(),
                const Text('Auto', style: TextStyle(
                    fontSize: 11, color: AppColors.textHint, fontStyle: FontStyle.italic)),
              ]),
            ),
            const SizedBox(height: 16),

            // Rainfall input
            const Text('Rainfall (mm)', style: TextStyle(
                fontWeight: FontWeight.w600, color: AppColors.textSecondary, fontSize: 13)),
            const SizedBox(height: 6),
            TextFormField(
              controller: _rainfallCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
              decoration: InputDecoration(
                hintText: '0.0',
                suffixText: 'mm',
                suffixStyle: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600),
                prefixIcon: const Icon(Icons.water_drop, color: AppColors.primary),
                filled: true,
                fillColor: Colors.white,
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Please enter rainfall amount';
                final d = double.tryParse(v.trim());
                if (d == null || d < 0) return 'Enter a valid number ≥ 0';
                if (d > 999) return 'Value seems too high. Please verify.';
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Coordinates (auto from GPS)
            Row(children: [
              Expanded(child: _AutoField(
                  label: 'Latitude', value: station.location.latitude.toStringAsFixed(4))),
              const SizedBox(width: 12),
              Expanded(child: _AutoField(
                  label: 'Longitude', value: station.location.longitude.toStringAsFixed(4))),
            ]),
            const SizedBox(height: 16),

            // Remarks
            const Text('Remarks (optional)', style: TextStyle(
                fontWeight: FontWeight.w600, color: AppColors.textSecondary, fontSize: 13)),
            const SizedBox(height: 6),
            TextFormField(
              controller: _remarksCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'E.g. Heavy rain, gauge checked twice...',
                prefixIcon: Icon(Icons.comment_outlined),
              ),
            ),
            const SizedBox(height: 24),

            // Offline warning
            if (offline)
              Container(
                padding: const EdgeInsets.all(14),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: AppColors.yellowBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.yellow),
                ),
                child: const Row(children: [
                  Icon(Icons.wifi_off, color: AppColors.yellow, size: 20),
                  SizedBox(width: 10),
                  Expanded(child: Text(
                    'Offline mode — data will be stored locally and synced when connectivity returns.',
                    style: TextStyle(fontSize: 13, color: AppColors.yellow),
                  )),
                ]),
              ),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: _submitting
                    ? const SizedBox(width: 18, height: 18,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : Icon(offline ? Icons.save_outlined : Icons.upload_outlined),
                label: Text(_submitting
                    ? 'Submitting...'
                    : offline ? 'Save Offline' : 'Submit Rainfall Data'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: offline ? AppColors.yellow : AppColors.primary,
                ),
                onPressed: _submitting ? null : _submit,
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

class _AutoField extends StatelessWidget {
  final String label;
  final String value;
  const _AutoField({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(
          fontWeight: FontWeight.w600, color: AppColors.textSecondary, fontSize: 13)),
      const SizedBox(height: 6),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFDDDDDD)),
        ),
        child: Row(children: [
          Expanded(child: Text(value, style: const TextStyle(
              fontFamily: 'monospace', fontSize: 13))),
          const Icon(Icons.lock_outline, size: 14, color: AppColors.textHint),
        ]),
      ),
    ]);
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow(this.label, this.value);
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(children: [
        Expanded(child: Text(label, style: const TextStyle(
            color: AppColors.textSecondary, fontSize: 13))),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
      ]),
    );
  }
}
