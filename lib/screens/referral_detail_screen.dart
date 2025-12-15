import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/associate_provider.dart';
import '../models/referral_model.dart';

class ReferralDetailScreen extends StatefulWidget {
  final String referralId;

  const ReferralDetailScreen({super.key, required this.referralId});

  @override
  State<ReferralDetailScreen> createState() => _ReferralDetailScreenState();
}

class _ReferralDetailScreenState extends State<ReferralDetailScreen> {
  final currencyFormat = NumberFormat.currency(symbol: '\$', decimalDigits: 2);
  Referral? referral;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadReferral();
  }

  Future<void> _loadReferral() async {
    setState(() => isLoading = true);
    final provider = Provider.of<AssociateProvider>(context, listen: false);
    final loaded = await provider.getReferralDetails(widget.referralId);
    setState(() {
      referral = loaded;
      isLoading = false;
    });
  }

  // ================= REFERIDOR (ASOCIADO) =================

  String _getReferrerName() {
    if (referral?.referrerId is Map) {
      return referral!.referrerId['fullName'] ?? 'N/A';
    }
    return 'N/A';
  }

  String _getReferrerNumber() {
    if (referral?.referrerId is Map) {
      return referral!.referrerId['associateNumber'] ?? 'N/A';
    }
    return 'N/A';
  }

  String _getReferrerEmail() {
    if (referral?.referrerId is Map) {
      return referral!.referrerId['email'] ?? 'N/A';
    }
    return 'N/A';
  }

  // ================= REFERIDO (NO ASOCIADO) =================

  

  String _formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.indigo,
        title: const Text(
          'Detalle de Referido',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadReferral,
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : referral == null
              ? const Center(child: Text('Referido no encontrado'))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _buildMainCard(),
                      const SizedBox(height: 20),
                      _buildReferrerCard(),
                      const SizedBox(height: 20),
                      _buildReferredCard(),
                      const SizedBox(height: 20),
                      _buildAdditionalInfoCard(),
                      if (referral!.bonus != null && referral!.bonus! > 0) ...[
                        const SizedBox(height: 20),
                        _buildBonusCard(),
                      ],
                    ],
                  ),
                ),
    );
  }

  // ================= UI =================

  Widget _buildMainCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.purple.shade700, Colors.purple.shade500],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          const Icon(Icons.person_add, size: 64, color: Colors.white),
          const SizedBox(height: 16),
          Text(
            referral!.fullName,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Chip(
            label: Text(
              referral!.status == 'active' ? 'Activo' : 'Inactivo',
              style: const TextStyle(color: Colors.white),
            ),
            backgroundColor:
                referral!.status == 'active' ? Colors.green : Colors.grey,
          ),
        ],
      ),
    );
  }

  Widget _buildReferrerCard() {
    return _buildCard(
      title: 'Referido por',
      icon: Icons.person,
      children: [
        _buildInfoRow('Nombre', _getReferrerName()),
        _buildInfoRow('Número', _getReferrerNumber()),
        _buildInfoRow('Email', _getReferrerEmail()),
      ],
    );
  }

  Widget _buildReferredCard() {
    return _buildCard(
      title: 'Información del Referido',
      icon: Icons.person_outline,
      children: [
        _buildInfoRow('Nombre', referral!.fullName)
      ],
    );
  }

  Widget _buildAdditionalInfoCard() {
    return _buildCard(
      title: 'Información Adicional',
      icon: Icons.info_outline,
      children: [
        _buildInfoRow('Fecha', _formatDate(referral!.date)),
        _buildInfoRow(
          'Estado',
          referral!.status == 'active' ? 'Activo' : 'Inactivo',
        ),
      ],
    );
  }

  Widget _buildBonusCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.green.shade700, Colors.green.shade500],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          const Icon(Icons.paid, size: 48, color: Colors.white),
          const SizedBox(height: 12),
          Text(
            currencyFormat.format(referral!.bonus),
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.indigo),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const Divider(height: 24),
          ...children,
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
          Text(
            value,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
