import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/associate_provider.dart';

class AssociatesScreen extends StatefulWidget {
  const AssociatesScreen({super.key});

  @override
  State<AssociatesScreen> createState() => _AssociatesScreenState();
}

class _AssociatesScreenState extends State<AssociatesScreen> {
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AssociateProvider>(context, listen: false).loadAssociates();
    });
  }

  List<dynamic> _filterAssociates(List<dynamic> associates) {
    if (_searchQuery.isEmpty) return associates;
    
    return associates.where((associate) {
      final number = associate.associateNumber.toLowerCase();
      final id = associate.identification.toLowerCase();
      final city = (associate.city ?? '').toLowerCase();
      final query = _searchQuery.toLowerCase();
      
      // Buscar en nombre del usuario si está disponible
      String userName = '';
      if (associate.userId is Map) {
        final user = associate.userId as Map<String, dynamic>;
        final firstName = (user['firstName'] ?? '').toLowerCase();
        final lastName = (user['lastName'] ?? '').toLowerCase();
        userName = '$firstName $lastName';
      }
      
      return number.contains(query) || 
             id.contains(query) || 
             city.contains(query) ||
             userName.contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Asociados'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: Consumer<AssociateProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.associates.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.errorMessage != null && provider.associates.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(provider.errorMessage!),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => provider.loadAssociates(),
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            );
          }

          if (provider.associates.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.people_outline,
                    size: 80,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No hay asociados registrados',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            );
          }

          final filteredAssociates = _filterAssociates(provider.associates);

          return Column(
            children: [
              // Barra de búsqueda
              Padding(
                padding: const EdgeInsets.all(16),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Buscar asociado...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              setState(() => _searchQuery = '');
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onChanged: (value) {
                    setState(() => _searchQuery = value);
                  },
                ),
              ),

              // Contador de resultados
              if (_searchQuery.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Text(
                        '${filteredAssociates.length} resultado(s) encontrado(s)',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 8),

              // Lista de asociados
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => provider.loadAssociates(),
                  child: filteredAssociates.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.search_off, size: 64, color: Colors.grey[400]),
                              const SizedBox(height: 16),
                              Text(
                                'No se encontraron asociados',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: filteredAssociates.length,
                          itemBuilder: (context, index) {
                            final associate = filteredAssociates[index];
                            
                            // Obtener nombre del usuario
                            String userName = 'Usuario no disponible';
                            String userEmail = '';
                            if (associate.userId is Map) {
                              final user = associate.userId as Map<String, dynamic>;
                              final firstName = user['firstName'] ?? '';
                              final lastName = user['lastName'] ?? '';
                              userName = '$firstName $lastName'.trim();
                              userEmail = user['email'] ?? '';
                            }

                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              elevation: 2,
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: Colors.blue.shade100,
                                  child: Text(
                                    associate.associateNumber.length >= 2
                                        ? associate.associateNumber.substring(0, 2).toUpperCase()
                                        : associate.associateNumber[0].toUpperCase(),
                                    style: TextStyle(
                                      color: Colors.blue.shade700,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                title: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      userName,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                    if (userEmail.isNotEmpty)
                                      Text(
                                        userEmail,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                  ],
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Icon(Icons.badge, size: 14, color: Colors.grey[600]),
                                        const SizedBox(width: 4),
                                        Text('Nº ${associate.associateNumber}'),
                                      ],
                                    ),
                                    Row(
                                      children: [
                                        Icon(Icons.credit_card, size: 14, color: Colors.grey[600]),
                                        const SizedBox(width: 4),
                                        Text('ID: ${associate.identification}'),
                                      ],
                                    ),
                                    if (associate.city != null && associate.city!.isNotEmpty) ...[
                                      Row(
                                        children: [
                                          Icon(Icons.location_city, size: 14, color: Colors.grey[600]),
                                          const SizedBox(width: 4),
                                          Text('${associate.city}'),
                                        ],
                                      ),
                                    ],
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Icon(Icons.calendar_today, size: 14, color: Colors.grey[600]),
                                        const SizedBox(width: 4),
                                        Text(
                                          'Ingreso: ${_formatDate(associate.joinDate)}',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey[600],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                trailing: Chip(
                                  label: Text(
                                    associate.status == 'active' ? 'Activo' : 'Inactivo',
                                    style: const TextStyle(fontSize: 11),
                                  ),
                                  backgroundColor: associate.status == 'active'
                                      ? Colors.green.shade100
                                      : Colors.red.shade100,
                                  labelStyle: TextStyle(
                                    color: associate.status == 'active'
                                        ? Colors.green.shade900
                                        : Colors.red.shade900,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
                                ),
                                isThreeLine: true,
                              ),
                            );
                          },
                        ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}