import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/associate_provider.dart';
import '../providers/auth_provider.dart';
import '../utils/currency_formatter.dart';
import 'saving_detail_screen.dart';
import 'create_saving_screen.dart';

class SavingsScreen extends StatefulWidget {
  const SavingsScreen({super.key});

  @override
  State<SavingsScreen> createState() => _SavingsScreenState();
}

class _SavingsScreenState extends State<SavingsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AssociateProvider>(context, listen: false).loadSavings();
    });
  }

  // Método auxiliar para obtener el nombre del asociado
  String _getAssociateName(dynamic associateId) {
    if (associateId == null) return 'N/A';
    
    if (associateId is Map) {
      // Si tiene userId poblado
      if (associateId['userId'] != null && associateId['userId'] is Map) {
        final user = associateId['userId'] as Map<String, dynamic>;
        final firstName = user['firstName'] ?? '';
        final lastName = user['lastName'] ?? '';
        final fullName = '$firstName $lastName'.trim();
        if (fullName.isNotEmpty) return fullName;
      }
      // Fallback al número de asociado
      return associateId['associateNumber'] ?? 'N/A';
    }
    
    return 'N/A';
  }

  // Método auxiliar para obtener el número de asociado
  String _getAssociateNumber(dynamic associateId) {
    if (associateId == null) return 'N/A';
    
    if (associateId is Map) {
      return associateId['associateNumber'] ?? 'N/A';
    }
    
    return 'N/A';
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final isAdmin = authProvider.isAdmin;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(isAdmin ? 'Ahorros Permanentes' : 'Mis Ahorros'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: Consumer<AssociateProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.savings.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.errorMessage != null && provider.savings.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(provider.errorMessage!),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => provider.loadSavings(),
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            );
          }

          if (provider.savings.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.savings_outlined,
                    size: 80,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No hay ahorros registrados',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (isAdmin)
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const CreateSavingScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.add),
                      label: const Text('Registrar Ahorro'),
                    ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => provider.loadSavings(),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: provider.savings.length,
              itemBuilder: (context, index) {
                final saving = provider.savings[index];
                final associateName = _getAssociateName(saving.associateId);
                final associateNumber = _getAssociateNumber(saving.associateId);

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.green.shade100,
                      child: Icon(
                        Icons.savings,
                        color: Colors.green.shade700,
                      ),
                    ),
                    title: Text(
                      CurrencyFormatter.format(saving.amount),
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
                        const SizedBox(height: 4),
                        Text(saving.description ?? 'Sin descripción'),
                        const SizedBox(height: 2),
                        Text(
                          'Tipo: ${saving.type}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                        Text(
                          _formatDate(saving.date),
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text(
                          'Balance',
                          style: TextStyle(fontSize: 12),
                        ),
                        Text(
                          CurrencyFormatter.format(saving.balance),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.green.shade700,
                          ),
                        ),
                      ],
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => SavingDetailScreen(
                            savingId: saving.id,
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
      floatingActionButton: isAdmin
          ? FloatingActionButton.extended(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const CreateSavingScreen(),
                  ),
                ).then((_) {
                  Provider.of<AssociateProvider>(context, listen: false).loadSavings();
                });
              },
              icon: const Icon(Icons.add),
              label: const Text('Nuevo Ahorro'),
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Colors.white,
            )
          : null,
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}