import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/work_order.dart';
import '../viewmodels/work_orders_viewmodel.dart';



class WorkOrderFormPage extends StatefulWidget {
  
  final WorkOrder? workOrder;

  const WorkOrderFormPage({super.key, this.workOrder});

  @override
  State<WorkOrderFormPage> createState() => _WorkOrderFormPageState();
}

class _WorkOrderFormPageState extends State<WorkOrderFormPage> {
  bool _isSaving = false;
  final _formKey = GlobalKey<FormState>();
  
  
  late TextEditingController _descriptionController;
  DateTime? _selectedDeliveryDate;
  Priority _selectedPriority = Priority.media;
  String? _selectedWorkerRut;
  

  @override
  void initState() {
    super.initState();
    final order = widget.workOrder;
    

    
    _descriptionController = TextEditingController(text: order?.description ?? '');
    _selectedDeliveryDate = order?.deliveryDate;
    if (order != null) {
      _selectedPriority = order.priority;
      _selectedWorkerRut = order.workerRut;
    }

    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WorkOrdersViewModel>().fetchOperariosDisponibles(
        currentWorkerRut: order?.workerRut,
      );
    });
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickDeliveryDate() async {
    DateTime hoy = DateTime.now();
    DateTime inicial = _selectedDeliveryDate ?? hoy.add(const Duration(days: 1));

    
    if (inicial.isBefore(hoy)) {
      inicial = hoy;
    }

    final picked = await showDatePicker(
      context: context,
      initialDate: inicial,
      firstDate: hoy, 
      lastDate: hoy.add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF002D72),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() => _selectedDeliveryDate = picked);
    }
  }

  Future<void> _saveForm() async {
  
  if (!_formKey.currentState!.validate()) {
    return; 
  }

  
  if (_selectedDeliveryDate == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Debe seleccionar una fecha de entrega', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.red,
      ),
    );
    return;
  }

  if (_selectedWorkerRut == null || _selectedWorkerRut!.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Error: Debes seleccionar un operario válido'), backgroundColor: Colors.red),
    );
    return;
  }
  setState(() {
    _isSaving = true;
  });

  
  try {
    final viewModel = context.read<WorkOrdersViewModel>();

    if (widget.workOrder == null) {
       
        await viewModel.createOrder(
          description: _descriptionController.text,
          deliveryDate: _selectedDeliveryDate!,
          priority: _selectedPriority,
          workerRut: _selectedWorkerRut!,
        );
      } else {
        
        await viewModel.updateOrder( 
          orderId: widget.workOrder!.id,
          description: _descriptionController.text,
          deliveryDate: _selectedDeliveryDate!,
          priority: _selectedPriority,
          newWorkerRut: _selectedWorkerRut!,
          oldWorkerRut: widget.workOrder!.workerRut, 
        );
      }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Orden guardada correctamente'), backgroundColor: Colors.green),
      );
      Navigator.pop(context);
    }
  } catch (e) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
      );
    }
  } finally {
    
    if (mounted) {
      setState(() {
        _isSaving = false;
      });
    }
  }
}

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.workOrder != null;
    final viewModel = context.watch<WorkOrdersViewModel>();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          isEditing ? 'Modificar Orden' : 'Nueva Orden',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Color(0xFF1A1A2E)),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              
              const Text('Descripción del Trabajo', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _descriptionController,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: 'Detalla las labores a realizar...',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
                validator: (value) => value == null || value.isEmpty ? 'La descripción es obligatoria' : null,
              ),
              const SizedBox(height: 20),

              
              const Text('Operario Encargado', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),

              const SizedBox(height: 8),

              if (viewModel.isLoadingOperarios)
                const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (viewModel.operariosDisponibles.isEmpty)
                const Text(
                  'No hay operarios registrados en el sistema',
                  style: TextStyle(color: Colors.red),
                )
              else
                DropdownButtonFormField<String>(
                  initialValue: _selectedWorkerRut,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  ),
                  hint: const Text('Seleccionar operario'),
                  items: viewModel.operariosDisponibles.map((worker) {
                    return DropdownMenuItem<String>(
                      value: worker['rut'],
                      child: Text('${worker['name']} (${worker['rut']})'),
                    );
                  }).toList(),
                  onChanged: (value) => setState(() => _selectedWorkerRut = value),
                  validator: (value) => value == null ? 'Debe asignar a un operario' : null,
                ),

              const SizedBox(height: 20),

              
              const Text('Fecha Límite de Entrega', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),

              const SizedBox(height: 8),
              InkWell(
                onTap: _pickDeliveryDate,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _selectedDeliveryDate == null 
                            ? 'Seleccionar fecha' 
                            : DateFormat('dd/MM/yyyy').format(_selectedDeliveryDate!),
                        style: TextStyle(fontSize: 16, color: _selectedDeliveryDate == null ? Colors.grey.shade600 : Colors.black87),
                      ),
                      const Icon(Icons.calendar_month_outlined, color: Color(0xFF1F618D)),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              
              const Text('Nivel de Prioridad', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              const SizedBox(height: 8),
              DropdownButtonFormField<Priority>(
                initialValue: _selectedPriority,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
                items: Priority.values.map((Priority priority) {
                  return DropdownMenuItem(
                    value: priority,
                    child: Text(priority.name.toUpperCase()),
                  );
                }).toList(),
                onChanged: (Priority? newValue) {
                  if (newValue != null) setState(() => _selectedPriority = newValue);
                },
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: ElevatedButton(
            
            onPressed: _isSaving ? null : _saveForm,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1F618D),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 0,
            ),
            
            child: _isSaving
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : const Text(
                    'Guardar Orden',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
          ),
        ),
      ),
    );
  }
}