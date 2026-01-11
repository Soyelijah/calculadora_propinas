import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:calculadora_propinas/domain/entities/propina.dart';
import 'package:calculadora_propinas/domain/usecases/calcular_propina_usecase.dart';
import 'package:calculadora_propinas/models/garzon.dart';
import 'package:calculadora_propinas/models/usuario.dart';
import 'package:calculadora_propinas/presentation/providers/garzones_provider.dart';
import 'package:calculadora_propinas/services/database_service.dart';
import 'package:calculadora_propinas/ui/widgets/garzon_card.dart';
import 'package:calculadora_propinas/ui/widgets/info_sesion_widget.dart';
import 'package:calculadora_propinas/main.dart'; // para acceder a usuarioActual
import 'package:calculadora_propinas/core/utils/sesion_service.dart';
import 'package:calculadora_propinas/core/utils/auditoria_service.dart';
import 'package:calculadora_propinas/core/utils/configuracion_service.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _totalController = TextEditingController();
  late final TextEditingController _transbankController;
  late final TextEditingController _cocinaController;

  final Map<String, TextEditingController> _porcentajeControllers = {};
  Map<String, double> _resultados = {};
  String? _errorMensaje;

  @override
  void initState() {
    super.initState();

    // Inicializar controles con valores predeterminados de la configuración
    final configService = ConfiguracionService.instance;
    _transbankController = TextEditingController(
      text: configService.getPorcentajeTransbank().toString(),
    );
    _cocinaController = TextEditingController(
      text: configService.getPorcentajeCocina().toString(),
    );

    // Inicializar los controles de porcentaje con los garzones actuales
    final garzones = ref.read(garzonesProvider);
    for (var g in garzones) {
      _porcentajeControllers[g.nombre] =
          TextEditingController(text: g.porcentaje.toString());
    }
  }

  void _calcular() async {
    try {
      final total = double.tryParse(_totalController.text) ?? 0;
      final transbankPct = double.tryParse(_transbankController.text) ?? 0;
      final cocinaPct = double.tryParse(_cocinaController.text) ?? 0;

      // Validación en tiempo real de los datos
      if (total <= 0) {
        throw Exception('El monto total debe ser mayor a 0');
      }

      if (transbankPct < 0 || transbankPct > 100) {
        throw Exception('El porcentaje de Transbank debe estar entre 0 y 100');
      }

      if (cocinaPct < 0 || cocinaPct > 100) {
        throw Exception('El porcentaje de Cocina debe estar entre 0 y 100');
      }

      // Obtener porcentajes por garzón
      final porcentajesPorGarzon = <String, double>{};
      final garzones = ref.read(garzonesProvider);

      for (var g in garzones) {
        final porcentaje = double.tryParse(_porcentajeControllers[g.nombre]?.text ?? '0') ?? 0;

        if (porcentaje < 0 || porcentaje > 100) {
          throw Exception('El porcentaje para ${g.nombre} debe estar entre 0 y 100');
        }

        porcentajesPorGarzon[g.nombre] = porcentaje;
      }

      // Calcular propina usando el servicio
      final propina = CalculadoraPropinaService().calcular(
        montoTotal: total,
        porcentajeTransbank: transbankPct,
        porcentajeCocina: cocinaPct,
        porcentajesGarzones: porcentajesPorGarzon,
      );

      setState(() {
        _resultados = {
          'Transbank': propina.montoTransbank,
          'Cocina': propina.montoCocina,
          ...propina.montosPorGarzon,
        };
        _errorMensaje = null;
      });

      // Guardar propina
      await DatabaseService().guardarPropina(propina);

      // Guardar configuración actual
      final configService = ConfiguracionService.instance;
      await configService.setPorcentajeTransbank(transbankPct);
      await configService.setPorcentajeCocina(cocinaPct);

      // Registrar evento de cálculo de propina
      await AuditoriaService().registrarEvento(
        tipo: TipoEvento.calculoPropina,
        descripcion: 'Cálculo de propina realizado por ${SesionService.instance.usuarioActual?.nombre}',
        usuario: SesionService.instance.usuarioActual,
        metadata: {
          'monto_total': total,
          'porcentaje_transbank': transbankPct,
          'porcentaje_cocina': cocinaPct,
          'numero_garzones': porcentajesPorGarzon.length,
        },
      );

      // Mostrar mensaje de éxito
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Propina calculada y guardada correctamente'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _errorMensaje = e.toString();
        _resultados = {};
      });

      // Mostrar mensaje de error
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _cerrarSesion(BuildContext context) async {
    await SesionService.instance.cerrarSesion();
    context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    final garzones = ref.watch(garzonesProvider);

    if (usuarioActual.nombre.isEmpty) {
      Future.microtask(() => context.go('/login'));
      return const SizedBox();
    }

    final garzonesVisibles = usuarioActual.rol == RolUsuario.admin
        ? garzones
        : garzones.where((g) => g.nombre == usuarioActual.nombre).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Calculadora de Propinas'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              context.push('/configuracion');
            },
          ),
          IconButton(
            icon: const Icon(Icons.account_circle),
            onPressed: () {
              // Aquí podríamos mostrar información del usuario o cerrar sesión
              _cerrarSesion(context);
            },
            tooltip: 'Cerrar sesión',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              // Recargar la lista de garzones
              ref.invalidate(garzonesProvider);
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            const InfoSesionWidget(),
            const SizedBox(height: 16),
            if (_errorMensaje != null)
              Container(
                padding: const EdgeInsets.all(8),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.red[100],
                  border: Border.all(color: Colors.red),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  _errorMensaje!,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            TextField(
              controller: _totalController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Monto total',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _transbankController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Porcentaje Transbank (%)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _cocinaController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Porcentaje Cocina (%)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Ponderación por Garzón:',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 16),
            ...garzonesVisibles.map((g) {
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: Text(
                          g.nombre,
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 1,
                        child: TextField(
                          controller: _porcentajeControllers[g.nombre],
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            hintText: '0',
                            suffixText: '%',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _calcular,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text(
                'Calcular Propina',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 24),
            if (_resultados.isNotEmpty) ...[
              Card(
                color: Colors.blue[50],
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Resultado del Cálculo:',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text('Transbank: \$${_resultados['Transbank']?.toStringAsFixed(0) ?? '0'}'),
                      Text('Cocina: \$${_resultados['Cocina']?.toStringAsFixed(0) ?? '0'}'),
                      const SizedBox(height: 16),
                      const Text(
                        'Distribución por Garzón:',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      ...garzonesVisibles.map((g) {
                        final monto = _resultados[g.nombre];
                        final pct = double.tryParse(_porcentajeControllers[g.nombre]?.text ?? '0') ?? 0;
                        return GarzonCard(
                          nombre: g.nombre,
                          porcentaje: pct,
                          monto: monto,
                        );
                      }).toList(),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () => context.go('/gestionar-garzones'),
              icon: const Icon(Icons.people),
              label: const Text('Gestionar Garzones'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () => context.go('/historial'),
              icon: const Icon(Icons.history),
              label: const Text('Ver Historial'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () => context.go('/estadisticas'),
              icon: const Icon(Icons.bar_chart),
              label: const Text('Ver Estadísticas'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}