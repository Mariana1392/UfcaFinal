// screens/referrals_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/associate_provider.dart';
import 'package:cooperativa_app/screens/referral_detail_screen.dart';

class ReferralsScreen extends StatefulWidget {
  const ReferralsScreen({super.key});

  @override
  State<ReferralsScreen> createState() => _ReferralsScreenState();
}

class _ReferralsScreenState extends State<ReferralsScreen> {
  final currencyFormat = NumberFormat.currency(symbol: '\$', decimalDigits: 2);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AssociateProvider>(context, listen: false).loadReferrals();
    });
  }

  // Se corrige la obtención del nombre del referido.
  // El campo 'fullName' en el modelo *Referral* ahora contiene el nombre del referido (Juan Rodríguez).
  String _getReferredName(dynamic referredId, String referredFullName) {
    // Si 'referredId' es un Map, significa que los datos completos están anidados.
    if (referredId is Map) {
      return referredId['fullName'] ?? referredId['name'] ?? 'N/A';
    }
    // Si no es un Map, pero recibiste 'fullName' directamente en el modelo (como en tu definición),
    // se usa ese valor. Si ambos fallan, usamos 'N/A'.
    return referredFullName.isNotEmpty && referredFullName != 'N/A' ? referredFullName : 'N/A';
  }

  String _getReferredNumber(dynamic referredId) {
    if (referredId == null) return 'N/A';
    if (referredId is Map) {
      // Usamos 'identification' (del JSON inicial) o 'associateNumber'/'number' como fallback
      return referredId['identification'] ?? referredId['associateNumber'] ?? referredId['number'] ?? 'N/A';
    }
    return 'N/A';
  }

  String _formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.indigo,
        title: const Text(
          'Mis Referidos',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Consumer<AssociateProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.referrals.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.referrals.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.people_outline, size: 80, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    'No hay referidos registrados',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            );
          }

          // Calcular estadísticas
          final activeReferrals = provider.referrals.where((r) => r.status == 'active').length;
          final totalBonus = provider.referrals.fold<double>(
            0.0, 
            (sum, r) => sum + (r.bonus ?? 0.0)
          );

          return RefreshIndicator(
            onRefresh: () => provider.loadReferrals(),
            child: Column(
              children: [
                // Tarjeta de estadísticas (Código omitido por brevedad, es el mismo)
                Container(
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.purple.shade700, Colors.purple.shade500],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.purple.withOpacity(0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStatColumn(
                        'Total',
                        provider.referrals.length.toString(),
                        Icons.people,
                      ),
                      Container(
                        height: 40,
                        width: 1,
                        color: Colors.white.withOpacity(0.3),
                      ),
                      _buildStatColumn(
                        'Activos',
                        activeReferrals.toString(),
                        Icons.check_circle,
                      ),
                      Container(
                        height: 40,
                        width: 1,
                        color: Colors.white.withOpacity(0.3),
                      ),
                      _buildStatColumn(
                        'Bonos',
                        currencyFormat.format(totalBonus),
                        Icons.paid,
                      ),
                    ],
                  ),
                ),
                
                // Lista de referidos
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: provider.referrals.length,
                    itemBuilder: (context, index) {
                      final referral = provider.referrals[index];
                      // ¡CORRECCIÓN AQUÍ!
                      // Pasamos el fullName del modelo y el objeto referredId a la función de ayuda.
                      final referredName = _getReferredName(referral.referredId, referral.fullName);
                      final referredNumber = _getReferredNumber(referral.referredId);
                      
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.1),
                              blurRadius: 5,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(16),
                          leading: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: referral.status == 'active' 
                                  ? Colors.purple.withOpacity(0.1)
                                  : Colors.grey.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.person_add,
                              color: referral.status == 'active' 
                                  ? Colors.purple.shade700
                                  : Colors.grey.shade600,
                              size: 28,
                            ),
                          ),
                          title: Text(
                            // Se usa el nombre ya procesado
                            referredName, 
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Icon(Icons.badge, size: 14, color: Colors.grey[600]),
                                  const SizedBox(width: 4),
                                  Text(
                                    'N° $referredNumber',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Icon(Icons.calendar_today, size: 14, color: Colors.grey[600]),
                                  const SizedBox(width: 4),
                                  Text(
                                    _formatDate(referral.date),
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                              if (referral.bonus != null) ...[
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Icon(Icons.paid, size: 14, color: Colors.green[600]),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Bono: ${currencyFormat.format(referral.bonus!)}',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.green[700],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: referral.status == 'active'
                                      ? Colors.green.withOpacity(0.1)
                                      : Colors.grey.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  referral.status == 'active' ? 'Activo' : 'Inactivo',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: referral.status == 'active'
                                        ? Colors.green.shade700
                                        : Colors.grey.shade600,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Icon(
                                Icons.arrow_forward_ios,
                                size: 16,
                                color: Colors.grey[400],
                              ),
                            ],
                          ),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ReferralDetailScreen(
                                  referralId: referral.id,
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // Se omite el código de _buildStatColumn por brevedad.
  Widget _buildStatColumn(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 28),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.white.withOpacity(0.9),
          ),
        ),
      ],
    );
  }
}