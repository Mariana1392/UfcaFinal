import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/associate_provider.dart';

class CreateSavingScreen extends StatefulWidget {
  const CreateSavingScreen({super.key});

  @override
  State<CreateSavingScreen> createState() => _CreateSavingScreenState();
}

class _CreateSavingScreenState extends State<CreateSavingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  String? _selectedAssociateId;
  String _selectedType = 'permanent';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AssociateProvider>(context, listen: false).loadAssociates();
    });
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedAssociateId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor selecciona un asociado'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final provider = Provider.of<AssociateProvider>(context, listen: false);
    final success = await provider.createSaving(
      associateId: _selectedAssociateId!,
      amount: double.parse(_amountController.text),
      description: _descriptionController.text.isEmpty 
          ? null 
          : _descriptionController.text,
    );

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ahorro registrado exitosamente'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage ?? 'Error al crear ahorro'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  String _getAssociateDisplayName(associate) {
    // Intentar obtener el nombre del usuario
    if (associate.userId is Map) {
      final user = associate.userId as Map<String, dynamic>;
      final firstName = user['firstName'] ?? '';
      final lastName = user['lastName'] ?? '';
      final fullName = '$firstName $lastName'.trim();
      
      if (fullName.isNotEmpty) {
        return '$fullName (${associate.associateNumber})';
      }
    }
    
    // Fallback al número de asociado
    return '${associate.associateNumber} - ${associate.identification}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Registrar Ahorro'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: Consumer<AssociateProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.associates.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Icono y título
                  const Icon(
                    Icons.savings,
                    size: 80,
                    color: Colors.green,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Nuevo Ahorro',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Selector de asociado
                  Card(
                    elevation: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.person, color: Colors.blue.shade700),
                              const SizedBox(width: 8),
                              const Text(
                                'Seleccionar Asociado',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<String>(
                            decoration: InputDecoration(
                              labelText: 'Asociado',
                              prefixIcon: const Icon(Icons.badge),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            value: _selectedAssociateId,
                            isExpanded: true,
                            items: provider.associates.map((associate) {
                              return DropdownMenuItem(
                                value: associate.id,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      _getAssociateDisplayName(associate),
                                      style: const TextStyle(fontWeight: FontWeight.w600),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    if (associate.userId is Map) ...[
                                      Text(
                                        associate.userId['email'] ?? '',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: Colors.grey[600],
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ],
                                ),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() => _selectedAssociateId = value);
                            },
                            validator: (value) {
                              if (value == null) return 'Selecciona un asociado';
                              return null;
                            },
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Detalles del ahorro
                  Card(
                    elevation: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.account_balance_wallet, color: Colors.green.shade700),
                              const SizedBox(width: 8),
                              const Text(
                                'Detalles del Ahorro',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // Monto
                          TextFormField(
                            controller: _amountController,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: InputDecoration(
                              labelText: 'Monto',
                              prefixIcon: const Icon(Icons.attach_money),
                              prefixText: '\$ ',
                              hintText: '0.00',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Ingresa un monto';
                              }
                              final amount = double.tryParse(value);
                              if (amount == null) {
                                return 'Ingresa un monto válido';
                              }
                              if (amount <= 0) {
                                return 'El monto debe ser mayor a 0';
                              }
                              return null;
                            },
                          ),

                          const SizedBox(height: 16),

                          // Tipo de ahorro
                          DropdownButtonFormField<String>(
                            decoration: InputDecoration(
                              labelText: 'Tipo de Ahorro',
                              prefixIcon: const Icon(Icons.category),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            value: _selectedType,
                            items: const [
                              DropdownMenuItem(
                                value: 'permanent',
                                child: Text('Permanente'),
                              ),
                              DropdownMenuItem(
                                value: 'temporary',
                                child: Text('Temporal'),
                              ),
                            ],
                            onChanged: (value) {
                              setState(() => _selectedType = value!);
                            },
                          ),

                          const SizedBox(height: 16),

                          // Descripción
                          TextFormField(
                            controller: _descriptionController,
                            maxLines: 3,
                            decoration: InputDecoration(
                              labelText: 'Descripción (opcional)',
                              prefixIcon: const Icon(Icons.description),
                              alignLabelWithHint: true,
                              hintText: 'Ej: Ahorro para fin de año',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Botón de guardar
                  ElevatedButton(
                    onPressed: provider.isLoading ? null : _handleSubmit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: provider.isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.save),
                              SizedBox(width: 8),
                              Text(
                                'Registrar Ahorro',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}