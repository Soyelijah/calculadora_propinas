import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../models/garzon.dart';
import '../../presentation/providers/garzones_provider.dart';

class GestionarGarzonesScreen extends ConsumerWidget {
  const GestionarGarzonesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final garzones = ref.watch(garzonesProvider);
    final porcentajeTotal = ref.watch(porcentajeTotalProvider);
    final esValido = ref.watch(esPorcentajeValidoProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestionar Garzones'),
        backgroundColor: Colors.blue[700],
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Mostrar el porcentaje total
            Card(
              color: esValido ? Colors.green[50] : Colors.red[50],
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Porcentaje Total:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      '${porcentajeTotal.toStringAsFixed(2)}%',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: esValido ? Colors.green[700] : Colors.red[700],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            
            // Validación de porcentaje
            if (!esValido)
              Container(
                padding: const EdgeInsets.all(8),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.red[100],
                  border: Border.all(color: Colors.red),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text(
                  '¡Error! El porcentaje total excede el 100%',
                  style: TextStyle(color: Colors.red),
                ),
              ),
            
            // Lista de garzones
            Expanded(
              child: ListView.builder(
                itemCount: garzones.length,
                itemBuilder: (context, index) {
                  final garzon = garzones[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      title: Text(garzon.nombre),
                      subtitle: Text('${garzon.porcentaje}%'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.blue),
                            onPressed: () {
                              _editarGarzon(context, ref, garzon);
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () {
                              _eliminarGarzon(ref, garzon.nombre);
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _agregarGarzon(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _agregarGarzon(BuildContext context, WidgetRef ref) {
    final nombreController = TextEditingController();
    final porcentajeController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Agregar Garzón'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nombreController,
                decoration: const InputDecoration(hintText: 'Nombre del garzón'),
              ),
              TextField(
                controller: porcentajeController,
                decoration: const InputDecoration(hintText: 'Porcentaje (%)'),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
          actions: [
            TextButton(
              child: const Text('Cancelar'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('Agregar'),
              onPressed: () {
                final nombre = nombreController.text.trim();
                final porcentajeStr = porcentajeController.text;
                
                if (nombre.isEmpty) {
                  _mostrarError(context, 'El nombre no puede estar vacío');
                  return;
                }
                
                final porcentaje = double.tryParse(porcentajeStr);
                if (porcentaje == null || porcentaje < 0) {
                  _mostrarError(context, 'Porcentaje inválido');
                  return;
                }

                try {
                  final nuevoGarzon = Garzon(nombre: nombre, porcentaje: porcentaje);
                  
                  final garzonesActuales = ref.read(garzonesProvider);
                  final service = ref.read(gestionarGarzonesServiceProvider);
                  
                  final nuevosGarzones = service.agregarGarzon(garzonesActuales, nuevoGarzon);
                  
                  ref.read(garzonesProvider.notifier).state = nuevosGarzones;
                  
                  Navigator.of(context).pop(); // Cerrar diálogo
                  
                  // Mostrar mensaje de éxito
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Garzón agregado correctamente'),
                      backgroundColor: Colors.green,
                    ),
                  );
                } catch (e) {
                  _mostrarError(context, e.toString());
                }
              },
            ),
          ],
        );
      },
    );
  }

  void _editarGarzon(BuildContext context, WidgetRef ref, Garzon garzonActual) {
    final nombreController = TextEditingController(text: garzonActual.nombre);
    final porcentajeController = TextEditingController(text: garzonActual.porcentaje.toString());

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Editar Garzón'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nombreController,
                decoration: const InputDecoration(hintText: 'Nombre del garzón'),
              ),
              TextField(
                controller: porcentajeController,
                decoration: const InputDecoration(hintText: 'Porcentaje (%)'),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
          actions: [
            TextButton(
              child: const Text('Cancelar'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('Guardar'),
              onPressed: () {
                final nombre = nombreController.text.trim();
                final porcentajeStr = porcentajeController.text;
                
                if (nombre.isEmpty) {
                  _mostrarError(context, 'El nombre no puede estar vacío');
                  return;
                }
                
                final porcentaje = double.tryParse(porcentajeStr);
                if (porcentaje == null || porcentaje < 0) {
                  _mostrarError(context, 'Porcentaje inválido');
                  return;
                }

                try {
                  final garzonEditado = Garzon(nombre: nombre, porcentaje: porcentaje);
                  
                  final garzonesActuales = ref.read(garzonesProvider);
                  final service = ref.read(gestionarGarzonesServiceProvider);
                  
                  final nuevosGarzones = service.actualizarGarzon(
                    garzonesActuales, 
                    garzonActual.nombre, 
                    garzonEditado
                  );
                  
                  ref.read(garzonesProvider.notifier).state = nuevosGarzones;
                  
                  Navigator.of(context).pop(); // Cerrar diálogo
                  
                  // Mostrar mensaje de éxito
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Garzón actualizado correctamente'),
                      backgroundColor: Colors.green,
                    ),
                  );
                } catch (e) {
                  _mostrarError(context, e.toString());
                }
              },
            ),
          ],
        );
      },
    );
  }

  void _eliminarGarzon(WidgetRef ref, String nombreGarzon) {
    final garzonesActuales = ref.read(garzonesProvider);
    final service = ref.read(gestionarGarzonesServiceProvider);
    
    final nuevosGarzones = service.eliminarGarzon(garzonesActuales, nombreGarzon);
    
    ref.read(garzonesProvider.notifier).state = nuevosGarzones;
    
    // Mostrar mensaje de éxito
    final context = ref.context;
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Garzón eliminado correctamente'),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  void _mostrarError(BuildContext context, String mensaje) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Error'),
          content: Text(mensaje),
          actions: [
            TextButton(
              child: const Text('OK'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }
}