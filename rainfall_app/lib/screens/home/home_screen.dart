// lib/screens/home/home_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../models/user.dart';
import '../../providers/auth_provider.dart';
import '../../providers/station_provider.dart';
import '../../providers/submission_provider.dart';
import '../../models/station.dart';
import '../../core/constants/mock_data.dart' as md;
import '../../widgets/status_badge.dart';
import '../../widgets/metric_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);
    if (user == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => context.go('/login'));
      return const SizedBox();
    }

    return switch (user.role) {
      UserRole.fieldOperator    => _OperatorHome(user: user),
      UserRole.blockOfficer     => _BlockHome(user: user),
      UserRole.districtOfficer  => _DistrictHome(user: user),
      UserRole.stateAdmin       => _StateHome(user: user),
    };
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// FIELD OPERATOR HOME
// ─────────────────────────────────────────────────────────────────────────────
class _OperatorHome extends ConsumerWidget {
  final AppUser user;
  const _OperatorHome({required this.user});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stations    = ref.watch(stationProvider);
    final submissions = ref.watch(submissionProvider);
    final offline     = ref.watch(offlineModeProvider);
    final station     = stations.firstWhere((s) => s.id == user.stationId,
        orElse: () => stations.first);
    final pending     = submissions.where((s) => !s.isSynced).length;
    final todaySubs   = ref.read(submissionProvider.notifier).hasSubmittedToday(station.id);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        title: const Text('My Station'),
        actions: [
          if (pending > 0)
            TextButton.icon(
              onPressed: () => context.push('/offline-queue'),
              icon: const Icon(Icons.sync, color: Colors.white, size: 18),
              label: Text('$pending Pending', style: const TextStyle(color: Colors.white, fontSize: 12)),
            ),
          IconButton(
            icon: const Icon(Icons.person_outline, color: Colors.white),
            onPressed: () => context.push('/profile'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => await Future.delayed(const Duration(milliseconds: 800)),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Greeting
            Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Good ${_greeting()},', style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 14)),
                Text(user.displayName.split('(').first.trim(),
                    style: const TextStyle(fontSize: 20,
                        fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
              ])),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: offline ? AppColors.yellowBg : AppColors.greenBg,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: offline ? AppColors.yellow : AppColors.green),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(offline ? Icons.wifi_off : Icons.wifi,
                      size: 14, color: offline ? AppColors.yellow : AppColors.green),
                  const SizedBox(width: 5),
                  Text(offline ? 'Offline' : 'Online',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600,
                          color: offline ? AppColors.yellow : AppColors.green)),
                ]),
              ),
            ]),
            const SizedBox(height: 20),

            // Station Card
            Card(
              child: InkWell(
                onTap: () => context.push('/station/${station.id}'),
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.water_drop, color: AppColors.primary, size: 24),
                      ),
                      const SizedBox(width: 14),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(station.id, style: const TextStyle(
                            fontSize: 11, color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500, letterSpacing: 0.5)),
                        Text(station.name, style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary)),
                      ])),
                      StatusBadge(status: station.status, large: true),
                    ]),
                    const Divider(height: 24),
                    Row(children: [
                      const Icon(Icons.location_on_outlined, size: 14, color: AppColors.textSecondary),
                      const SizedBox(width: 4),
                      Text('${md.villageForStation(station.id)?.name ?? ""} · ${md.blockForId(station.blockId)?.name ?? ""} Block',
                          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                    ]),
                    if (station.lastRainfallMm != null) ...[
                      const SizedBox(height: 10),
                      Row(children: [
                        const Icon(Icons.grain, size: 14, color: AppColors.accent),
                        const SizedBox(width: 4),
                        Text('Last: ${station.lastRainfallMm!.toStringAsFixed(1)} mm',
                            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                      ]),
                    ],
                    if (todaySubs) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.greenBg,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Row(children: [
                          Icon(Icons.check_circle, color: AppColors.green, size: 16),
                          SizedBox(width: 8),
                          Text("Today's report submitted ✓",
                              style: TextStyle(color: AppColors.green,
                                  fontWeight: FontWeight.w600, fontSize: 13)),
                        ]),
                      ),
                    ],
                  ]),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Action Buttons
            Row(children: [
              Expanded(
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.map_outlined),
                  label: const Text('GPS & Map'),
                  onPressed: () => context.push('/map/${station.id}'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: todaySubs ? AppColors.green : AppColors.primary,
                  ),
                  icon: const Icon(Icons.upload_outlined),
                  label: Text(todaySubs ? 'Re-Submit' : 'Submit Data'),
                  onPressed: () => context.push('/rainfall-entry/${station.id}'),
                ),
              ),
            ]),
            const SizedBox(height: 8),

            // Demo controls
            Card(
              color: AppColors.yellowBg,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(children: [
                  const Row(children: [
                    Icon(Icons.science_outlined, size: 16, color: AppColors.yellow),
                    SizedBox(width: 6),
                    Text('Demo Controls', style: TextStyle(
                        fontWeight: FontWeight.w700, color: AppColors.yellow, fontSize: 13)),
                  ]),
                  const SizedBox(height: 10),
                  Row(children: [
                    const Expanded(child: Text('Simulate Offline', style: TextStyle(fontSize: 13))),
                    Switch(
                      value: offline,
                      onChanged: (_) => ref.read(offlineModeProvider.notifier).toggle(),
                      activeColor: AppColors.yellow,
                    ),
                  ]),
                ]),
              ),
            ),
            const SizedBox(height: 16),

            // Recent Submissions
            const Text('Recent Submissions', style: TextStyle(
                fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
            const SizedBox(height: 10),
            ...submissions
                .where((s) => s.stationId == station.id)
                .take(5)
                .map((s) => _SubmissionTile(sub: s)),
            if (submissions.where((s) => s.stationId == station.id).isEmpty)
              const Center(child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text('No submissions yet', style: TextStyle(color: AppColors.textHint)))),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Morning';
    if (h < 17) return 'Afternoon';
    return 'Evening';
  }
}

class _SubmissionTile extends StatelessWidget {
  final dynamic sub;
  const _SubmissionTile({required this.sub});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.water_drop, color: AppColors.primary, size: 20),
        ),
        title: Text('${sub.rainfallMm.toStringAsFixed(1)} mm',
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
        subtitle: Text(_formatDate(sub.timestamp),
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
        trailing: sub.isSynced
            ? const Icon(Icons.cloud_done_outlined, color: AppColors.green)
            : const Icon(Icons.cloud_off_outlined, color: AppColors.yellow),
      ),
    );
  }

  String _formatDate(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inDays == 0) return 'Today ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    if (diff.inDays == 1) return 'Yesterday';
    return '${dt.day}/${dt.month}/${dt.year}';
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// BLOCK OFFICER HOME
// ─────────────────────────────────────────────────────────────────────────────
class _BlockHome extends ConsumerWidget {
  final AppUser user;
  const _BlockHome({required this.user});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stations = ref.watch(stationProvider)
        .where((s) => s.blockId == (user.blockId ?? 'abhanpur'))
        .toList();
    final reported = stations.where((s) => s.status == StationStatus.green).length;
    final missing  = stations.where((s) => s.status == StationStatus.red).length;
    final pending  = stations.where((s) => s.status == StationStatus.yellow).length;
    final allSubs  = ref.watch(submissionProvider);
    final todaySubs = allSubs.where((s) {
      final today = DateTime.now();
      return stations.any((st) => st.id == s.stationId) &&
          s.timestamp.day == today.day &&
          s.timestamp.month == today.month &&
          s.timestamp.year == today.year;
    }).toList();
    final avgRainfall = todaySubs.isEmpty
        ? 0.0
        : todaySubs.fold(0.0, (sum, s) => sum + s.rainfallMm) / todaySubs.length;
    final villages = md.villagesForBlock(user.blockId ?? 'abhanpur');
    final block    = md.blockForId(user.blockId ?? 'abhanpur');

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        title: Text('${block?.name ?? ""} Block Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline, color: Colors.white),
            onPressed: () => context.push('/profile'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Metrics
          GridView.count(
            crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12,
            shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 1.5,
            children: [
              MetricCard(label: 'Total Stations', value: '${stations.length}',
                  icon: Icons.sensors, color: AppColors.primary),
              MetricCard(label: 'Reported Today', value: '$reported',
                  icon: Icons.check_circle_outline, color: AppColors.green),
              MetricCard(label: 'Missing', value: '$missing',
                  icon: Icons.error_outline, color: AppColors.red),
              MetricCard(label: 'Avg Rainfall', value: '${avgRainfall.toStringAsFixed(1)} mm',
                  icon: Icons.water_drop_outlined, color: AppColors.accent),
            ],
          ),
          const SizedBox(height: 20),

          // Village Breakdown
          Row(children: [
            const Expanded(child: Text('Village-wise Status', style: TextStyle(
                fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary))),
            TextButton.icon(
              icon: const Icon(Icons.map_outlined, size: 16),
              label: const Text('View Map'),
              onPressed: () => context.push('/district-gis'),
            ),
          ]),
          const SizedBox(height: 8),
          ...villages.map((v) {
            final vStations = stations.where((s) => v.stationIds.contains(s.id)).toList();
            final vReported = vStations.where((s) => s.status == StationStatus.green).length;
            final vMissing  = vStations.where((s) => s.status == StationStatus.red).length;
            final vPending  = vStations.where((s) => s.status == StationStatus.yellow).length;
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ExpansionTile(
                leading: const Icon(Icons.location_city_outlined, color: AppColors.primary),
                title: Text(v.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text('${vStations.length} station(s)',
                    style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                  if (vReported > 0) _CountChip('$vReported', AppColors.green),
                  if (vPending > 0)  _CountChip('$vPending ⏳', AppColors.yellow),
                  if (vMissing > 0)  _CountChip('$vMissing ✗', AppColors.red),
                  const Icon(Icons.expand_more, size: 20),
                ]),
                children: vStations.map((st) => ListTile(
                  dense: true,
                  leading: StatusBadge(status: st.status),
                  title: Text(st.name, style: const TextStyle(fontSize: 13)),
                  subtitle: Text(st.id, style: const TextStyle(fontSize: 11,
                      color: AppColors.textHint, letterSpacing: 0.5)),
                  trailing: st.lastRainfallMm != null
                      ? Text('${st.lastRainfallMm!.toStringAsFixed(1)} mm',
                          style: const TextStyle(fontWeight: FontWeight.w600,
                              color: AppColors.primary))
                      : const Text('—', style: TextStyle(color: AppColors.textHint)),
                )).toList(),
              ),
            );
          }),
          const SizedBox(height: 8),

          // Pending sync warning
          if (pending > 0)
            Card(
              color: AppColors.yellowBg,
              child: ListTile(
                leading: const Icon(Icons.sync_problem, color: AppColors.yellow),
                title: Text('$pending station(s) have pending sync',
                    style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.yellow)),
                subtitle: const Text('Data entered but not yet uploaded',
                    style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              ),
            ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _CountChip extends StatelessWidget {
  final String label;
  final Color color;
  const _CountChip(this.label, this.color);
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 4),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(label, style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w700)),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// DISTRICT OFFICER HOME  (redirects to GIS)
// ─────────────────────────────────────────────────────────────────────────────
class _DistrictHome extends StatelessWidget {
  final AppUser user;
  const _DistrictHome({required this.user});
  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) => context.go('/district-gis'));
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// STATE ADMIN HOME  (redirects to state GIS)
// ─────────────────────────────────────────────────────────────────────────────
class _StateHome extends StatelessWidget {
  final AppUser user;
  const _StateHome({required this.user});
  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) => context.go('/state-gis'));
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
