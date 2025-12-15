import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/associate_provider.dart';
import '../providers/auth_provider.dart';
import '../utils/currency_formatter.dart';
import 'credit_detail_screen.dart';

class CreditsScreen extends StatefulWidget {
  const CreditsScreen({super.key});

  @override
  State<CreditsScreen> createState() => _CreditsScreenState();
}

class _CreditsScreenState extends State<CreditsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AssociateProvider>(context, listen: false).loadCredits();
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final isAdmin = authProvider.isAdmin;

    return Scaffold(
      appBar: AppBar(
        title: Text(isAdmin ? 'Créditos' : 'Mis Créditos'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: Consumer<AssociateProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.credits.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.credits.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.credit_card_outlined,
                    size: 80,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No hay créditos registrados',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => provider.loadCredits(),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: provider.credits.length,
              itemBuilder: (context, index) {
                final credit = provider.credits[index];
                final associateName = credit.getAssociateName();
                final associateNumber = credit.getAssociateNumber();

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.orange.shade100,
                      child: Icon(
                        Icons.credit_card,
                        color: Colors.orange.shade700,
                      ),
                    ),
                    title: Text(
                      CurrencyFormatter.format(credit.amount),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Mostrar nombre del asociado si es admin
                        if (isAdmin && associateName != 'N/A') ...[
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(Icons.person, size: 14, color: Colors.grey),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  associateName,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: Colors.grey[800],
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            'Asociado: $associateNumber',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                        const SizedBox(height: 2),
                        Text('Tasa: ${credit.interestRate}%'),
                        Text('Plazo: ${credit.term} meses'),
                        Text('Saldo: ${CurrencyFormatter.format(credit.balance)}'),
                      ],
                    ),
                    trailing: Chip(
                      label: Text(
                        credit.status == 'active' ? 'Activo' : 'Inactivo',
                        style: const TextStyle(fontSize: 12),
                      ),
                      backgroundColor: credit.status == 'active'
                          ? Colors.green.shade100
                          : Colors.grey.shade100,
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => CreditDetailScreen(
                            creditId: credit.id,
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}