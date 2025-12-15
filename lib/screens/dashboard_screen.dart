import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/dashboard_provider.dart';
import '../utils/currency_formatter.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DashboardProvider>().loadDashboard();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<DashboardProvider>(
      builder: (_, provider, __) {
        if (provider.isLoading && provider.dashboardData == null) {
          return const _LoadingView();
        }

        if (provider.errorMessage != null) {
          return _ErrorView(
            message: provider.errorMessage!,
            onRetry: provider.loadDashboard,
          );
        }

        final data = provider.dashboardData;
        if (data == null) {
          return const Center(child: Text('No hay datos disponibles'));
        }

        return RefreshIndicator(
          onRefresh: provider.loadDashboard,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const _Header(),
              const SizedBox(height: 16),
              _MetricsGrid(data: data),
              const SizedBox(height: 24),
              _FinancialSummary(data: data),
              const SizedBox(height: 24),
              if (data.recentSales.isNotEmpty)
                _RecentSales(sales: data.recentSales),
            ],
          ),
        );
      },
    );
  }
}

/* =========================
 *  VISTAS DE ESTADO
 * ========================= */

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return const Center(child: CircularProgressIndicator());
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: Colors.red),
          const SizedBox(height: 16),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          ElevatedButton(onPressed: onRetry, child: const Text('Reintentar')),
        ],
      ),
    );
  }
}

/* =========================
 *  HEADER
 * ========================= */

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: Theme.of(context).colorScheme.primary,
              child: const Icon(Icons.dashboard, color: Colors.white),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Panel de Control',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Text(
                  'Resumen general del sistema',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}



/* =========================
 *  MÉTRICAS
 * ========================= */

class _MetricsGrid extends StatelessWidget {
  final dynamic data; 

  const _MetricsGrid({required this.data});

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      children: [
        _MetricCard(
          title: 'Total Asociados',
          value: data.totalAssociates.toString(),
          icon: Icons.people,
          color: Colors.blue,
        ),
        _MetricCard(
          title: 'Total Ahorros',
          value: CurrencyFormatter.format(data.totalSavings),
          icon: Icons.savings,
          color: Colors.green,
        ),
        _MetricCard(
          title: 'Créditos Activos',
          value: data.activeCredits.toString(),
          icon: Icons.credit_card,
          color: Colors.orange,
        ),
        _MetricCard(
          title: 'Total Ventas',
          value: CurrencyFormatter.format(data.totalSales),
          icon: Icons.shopping_cart,
          color: Colors.purple,
        ),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _MetricCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: color),
            const SizedBox(height: 12),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(title, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

/* =========================
 *  RESUMEN FINANCIERO
 * ========================= */

class _FinancialSummary extends StatelessWidget {
  final dynamic data; 

  const _FinancialSummary({required this.data});

  @override
  Widget build(BuildContext context) {
    final balance = data.totalSavings - data.totalCredits;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Resumen Financiero',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const Icon(Icons.trending_up),
              ],
            ),
            const SizedBox(height: 16),
            _FinancialRow('Total Ahorros', CurrencyFormatter.format(data.totalSavings), Colors.green),
            const Divider(),
            _FinancialRow('Total Créditos', CurrencyFormatter.format(data.totalCredits), Colors.orange),
            const Divider(),
            _FinancialRow('Total Ventas', CurrencyFormatter.format(data.totalSales), Colors.purple),
            const Divider(),
            _FinancialRow(
              'Balance Neto',
              CurrencyFormatter.format(balance),
              balance >= 0 ? Colors.green : Colors.red,
            ),
          ],
        ),
      ),
    );
  }
}

class _FinancialRow extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _FinancialRow(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 16)),
          Text(
            value,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color),
          ),
        ],
      ),
    );
  }
}

/* =========================
 *  VENTAS RECIENTES
 * ========================= */

class _RecentSales extends StatelessWidget {
  final List sales; 

  const _RecentSales({required this.sales});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Ventas Recientes',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        ...sales.map((sale) => _SaleTile(sale: sale)),
      ],
    );
  }
}

class _SaleTile extends StatelessWidget {
  final dynamic sale; // Usa tu modelo real aquí

  const _SaleTile({required this.sale});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.purple.shade100,
          child: Icon(Icons.shopping_bag, color: Colors.purple.shade700),
        ),
        title: Text(
          CurrencyFormatter.format(sale.total),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text('${sale.products.length} producto(s) · ${_formatDate(sale.date)}'),
        trailing: Chip(
          label: Text(sale.status, style: const TextStyle(fontSize: 12)),
          backgroundColor: _statusColor(sale.status),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) => '${date.day}/${date.month}/${date.year}';

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return Colors.green.shade100;
      case 'pending':
        return Colors.orange.shade100;
      case 'cancelled':
        return Colors.red.shade100;
      default:
        return Colors.grey.shade100;
    }
  }
}
