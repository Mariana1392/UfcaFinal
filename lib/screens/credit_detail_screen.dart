import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/associate_provider.dart';
import '../providers/auth_provider.dart';
import '../models/credit_model.dart';
import '../utils/currency_formatter.dart';

class CreditDetailScreen extends StatefulWidget {
  final String creditId;

  const CreditDetailScreen({super.key, required this.creditId});

  @override
  State<CreditDetailScreen> createState() => _CreditDetailScreenState();
}

class _CreditDetailScreenState extends State<CreditDetailScreen> {
  Credit? credit;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCredit();
  }

  Future<void> _loadCredit() async {
    setState(() => isLoading = true);
    final provider = Provider.of<AssociateProvider>(context, listen: false);
    final loadedCredit = await provider.getCreditDetails(widget.creditId);
    setState(() {
      credit = loadedCredit;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final isAdmin = authProvider.isAdmin;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle de Crédito'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : credit == null
              ? const Center(child: Text('Crédito no encontrado'))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Icon(
                        Icons.credit_card,
                        size: 80,
                        color: Colors.orange.shade700,
                      ),
                      const SizedBox(height: 24),
                      
                      // Información del asociado (solo para admin)
                      if (isAdmin) ...[
                        Card(
                          color: Colors.blue.shade50,
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(Icons.person, color: Colors.blue.shade700),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Información del Asociado',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.blue.shade700,
                                      ),
                                    ),
                                  ],
                                ),
                                const Divider(),
                                _buildInfoRow('Nombre', credit!.getAssociateName()),
                                _buildInfoRow('Número', credit!.getAssociateNumber()),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],

                      // Información del crédito
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Detalles del Crédito',
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 16),
                              _buildDetailRow(
                                'Monto Original',
                                CurrencyFormatter.format(credit!.amount),
                                isHighlight: true,
                              ),
                              const Divider(),
                              _buildDetailRow(
                                'Saldo Pendiente',
                                CurrencyFormatter.format(credit!.balance),
                                valueColor: Colors.orange.shade700,
                              ),
                              const Divider(),
                              _buildDetailRow(
                                'Tasa de Interés',
                                '${credit!.interestRate}%',
                              ),
                              const Divider(),
                              _buildDetailRow('Plazo', '${credit!.term} meses'),
                              const Divider(),
                              _buildDetailRow(
                                'Pago Mensual',
                                CurrencyFormatter.format(credit!.monthlyPayment),
                              ),
                              const Divider(),
                              _buildDetailRow('Estado', _getStatusText(credit!.status)),
                              if (credit!.approvalDate != null) ...[
                                const Divider(),
                                _buildDetailRow(
                                  'Fecha de Aprobación',
                                  _formatDate(credit!.approvalDate!),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Progreso de pago
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Progreso de Pago',
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 16),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: LinearProgressIndicator(
                                  value: credit!.getPaymentProgress(),
                                  backgroundColor: Colors.grey[200],
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.orange.shade700,
                                  ),
                                  minHeight: 12,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Pagado: ${((1 - credit!.getPaymentProgress()) * 100).toStringAsFixed(1)}%',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[700],
                                    ),
                                  ),
                                  Text(
                                    'Pendiente: ${(credit!.getPaymentProgress() * 100).toStringAsFixed(1)}%',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[700],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isHighlight = false, Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 16)),
          Text(
            value,
            style: TextStyle(
              fontSize: isHighlight ? 20 : 16,
              fontWeight: isHighlight ? FontWeight.bold : FontWeight.normal,
              color: valueColor ?? (isHighlight ? Colors.orange.shade700 : null),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 14),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  String _getStatusText(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return 'Activo';
      case 'paid':
        return 'Pagado';
      case 'cancelled':
        return 'Cancelado';
      default:
        return status;
    }
  }
}