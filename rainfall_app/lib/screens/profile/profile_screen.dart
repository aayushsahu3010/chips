// lib/screens/profile/profile_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../models/user.dart';
import '../../providers/auth_provider.dart';
import '../../providers/submission_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider);
    if (user == null) return const SizedBox();
    final allSubs = ref.watch(submissionProvider);
    final userSubs = allSubs.where((s) => s.operatorId == user.username).toList();

    final roleLabel = switch (user.role) {
      UserRole.fieldOperator   => 'Field Operator',
      UserRole.blockOfficer    => 'Block Officer',
      UserRole.districtOfficer => 'District Officer',
      UserRole.stateAdmin      => 'State Administrator',
    };
    final roleColor = switch (user.role) {
      UserRole.fieldOperator   => const Color(0xFF1565C0),
      UserRole.blockOfficer    => const Color(0xFF00695C),
      UserRole.districtOfficer => const Color(0xFF6A1B9A),
      UserRole.stateAdmin      => const Color(0xFFBF360C),
    };

    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(
        title: const Text('Profile'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => context.pop(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Avatar + Info
          Center(
            child: Column(children: [
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  color: roleColor.withOpacity(0.12),
                  shape: BoxShape.circle,
                  border: Border.all(color: roleColor.withOpacity(0.4), width: 3),
                ),
                child: Icon(_roleIcon(user.role), size: 44, color: roleColor),
              ),
              const SizedBox(height: 16),
              Text(user.displayName.split('–').first.trim(),
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary)),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                decoration: BoxDecoration(
                  color: roleColor.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: roleColor.withOpacity(0.3)),
                ),
                child: Text(roleLabel,
                    style: TextStyle(color: roleColor, fontWeight: FontWeight.w700, fontSize: 13)),
              ),
            ]),
          ),
          const SizedBox(height: 28),

          // Details card
          Card(
            child: Column(children: [
              _ProfileRow(Icons.person_outline, 'Username', user.username),
              if (user.stationId != null)
                _ProfileRow(Icons.sensors, 'Assigned Station', user.stationId!),
              if (user.blockId != null)
                _ProfileRow(Icons.location_city_outlined, 'Block', user.blockId!.toUpperCase()),
              if (user.districtId != null)
                _ProfileRow(Icons.map_outlined, 'District', 'Raipur'),
              _ProfileRow(Icons.phone_android, 'Device ID', user.deviceId),
              _ProfileRow(Icons.shield_outlined, 'Access Level', roleLabel),
            ]),
          ),
          const SizedBox(height: 16),

          // Stats card (operator only)
          if (user.role == UserRole.fieldOperator && userSubs.isNotEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('My Statistics', style: TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 15, color: AppColors.textPrimary)),
                  const Divider(height: 20),
                  Row(children: [
                    Expanded(child: _StatBox('Total Submissions', '${userSubs.length}',
                        Icons.upload_outlined, AppColors.primary)),
                    const SizedBox(width: 12),
                    Expanded(child: _StatBox('Synced', '${userSubs.where((s) => s.isSynced).length}',
                        Icons.cloud_done_outlined, AppColors.green)),
                    const SizedBox(width: 12),
                    Expanded(child: _StatBox('Pending', '${userSubs.where((s) => !s.isSynced).length}',
                        Icons.cloud_off_outlined, AppColors.yellow)),
                  ]),
                ]),
              ),
            ),
          const SizedBox(height: 16),

          // Device binding (future)
          Card(
            color: AppColors.primary.withOpacity(0.04),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  const Icon(Icons.phone_android, color: AppColors.primary, size: 18),
                  const SizedBox(width: 8),
                  const Text('Device Registration',
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.yellowBg,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text('Simulated', style: TextStyle(
                        fontSize: 10, color: AppColors.yellow, fontWeight: FontWeight.w700)),
                  ),
                ]),
                const SizedBox(height: 8),
                Text('Device ID: ${user.deviceId}',
                    style: const TextStyle(fontFamily: 'monospace', fontSize: 12,
                        color: AppColors.textSecondary)),
                const SizedBox(height: 4),
                const Text('In production, each account is linked to one device to prevent unauthorized access.',
                    style: TextStyle(fontSize: 11, color: AppColors.textHint)),
              ]),
            ),
          ),
          const SizedBox(height: 24),

          // Logout
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              icon: const Icon(Icons.logout, color: AppColors.red),
              label: const Text('Logout', style: TextStyle(color: AppColors.red, fontWeight: FontWeight.w700)),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.red),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: () {
                ref.read(authProvider.notifier).logout();
                context.go('/login');
              },
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  IconData _roleIcon(UserRole role) => switch (role) {
    UserRole.fieldOperator   => Icons.person_pin_circle,
    UserRole.blockOfficer    => Icons.location_city,
    UserRole.districtOfficer => Icons.map,
    UserRole.stateAdmin      => Icons.admin_panel_settings,
  };
}

class _ProfileRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _ProfileRow(this.icon, this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      leading: Icon(icon, size: 18, color: AppColors.textSecondary),
      title: Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
      trailing: Text(value, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  const _StatBox(this.label, this.value, this.icon, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 6),
        Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: color)),
        Text(label, style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
            textAlign: TextAlign.center),
      ]),
    );
  }
}
