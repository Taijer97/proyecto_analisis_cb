import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/credit_models.dart';
import '../providers/credit_providers.dart';
import '../../../auth/presentation/client_auth_screen.dart';

class ProfileTab extends ConsumerStatefulWidget {
  final List<CreditAccount> credits;

  const ProfileTab({super.key, required this.credits});

  @override
  ConsumerState<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends ConsumerState<ProfileTab> {
  bool _biometricsEnabled = true;

  @override
  void initState() {
    super.initState();
    _loadBiometricSetting();
  }

  Future<void> _loadBiometricSetting() async {
    final storage = ref.read(storageServiceProvider);
    final enabled = await storage.isBiometricEnabled();
    setState(() => _biometricsEnabled = enabled);
  }

  Future<void> _toggleBiometrics(bool val) async {
    final storage = ref.read(storageServiceProvider);
    await storage.setBiometricEnabled(val);
    setState(() => _biometricsEnabled = val);
  }

  Future<void> _handleLogout() async {
    final storage = ref.read(storageServiceProvider);
    await storage.clearSession();

    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const ClientAuthScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = widget.credits.isNotEmpty
        ? widget.credits.first.cliente
        : ClientProfile(id: 1, dni: '47557002', nombres: 'ALEX ROBERT', apellidos: 'VASQUEZ SANCHEZ');

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        // User Card Header
        Container(
          padding: const EdgeInsets.all(20),
          decoration: AppTheme.glassBoxDecoration(
            borderRadius: 20,
            borderColor: AppTheme.primaryCyan.withValues(alpha: 0.4),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: AppTheme.primaryCyan.withValues(alpha: 0.2),
                child: const Icon(Icons.person_rounded, color: AppTheme.primaryCyan, size: 36),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile.nombreCompleto,
                      style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'DNI: ${profile.dni}',
                      style: const TextStyle(color: AppTheme.primaryCyan, fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      profile.email ?? 'Socio Activo — MINEDU',
                      style: const TextStyle(color: Colors.white54, fontSize: 11),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        const Text('DATOS PERSONALES', style: TextStyle(color: AppTheme.primaryCyan, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.1)),
        const SizedBox(height: 10),

        _buildProfileItem(Icons.badge_outlined, 'Documento de Identidad', profile.dni),
        _buildProfileItem(Icons.phone_iphone_rounded, 'Teléfono Registrado', profile.telefono ?? '961 824 512'),
        _buildProfileItem(Icons.location_on_outlined, 'Dirección de Domicilio', profile.direccion ?? 'Jr. Progreso #412, Pucallpa'),

        const SizedBox(height: 20),

        const Text('SEGURIDAD Y PREFERENCIAS', style: TextStyle(color: AppTheme.primaryCyan, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.1)),
        const SizedBox(height: 10),

        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFF1E293B),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.fingerprint_rounded, color: AppTheme.emeraldGreen, size: 22),
                  SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Ingreso por Biometría', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
                      Text('Huella digital o rostro', style: TextStyle(color: Colors.white54, fontSize: 11)),
                    ],
                  ),
                ],
              ),
              Switch(
                value: _biometricsEnabled,
                activeTrackColor: AppTheme.emeraldGreen,
                onChanged: _toggleBiometrics,
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        const Text('ATENCIÓN AL SOCIO — COOPERATIVA CB', style: TextStyle(color: AppTheme.primaryCyan, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.1)),
        const SizedBox(height: 10),

        _buildProfileItem(Icons.storefront_rounded, 'Sede Pucallpa (Central)', 'Jr. Progreso #412 — Tel: (061) 57-1920'),
        _buildProfileItem(Icons.storefront_rounded, 'Sede Atalaya (UGELAT)', 'Av. San Martín Mz. 14 — Tel: 961 824 512'),

        const SizedBox(height: 28),

        // Botón Cerrar Sesión
        SizedBox(
          width: double.infinity,
          height: 48,
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.roseRed,
              side: BorderSide(color: AppTheme.roseRed.withValues(alpha: 0.5)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: _handleLogout,
            icon: const Icon(Icons.logout_rounded, size: 18),
            label: const Text('Cerrar Sesión de Socio', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ),

        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildProfileItem(IconData icon, String label, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.primaryCyan, size: 20),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(color: Colors.white54, fontSize: 11)),
                const SizedBox(height: 2),
                Text(value, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
