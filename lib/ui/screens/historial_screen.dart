import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_saver/file_saver.dart';
import 'dart:convert';
import 'dart:typed_data';

import 'package:calculadora_propinas/domain/entities/propina.dart';
import 'package:calculadora_propinas/services/database_service.dart';
import 'package:calculadora_propinas/ui/widgets/tip_summary.dart';
import 'package:calculadora_propinas/models/usuario.dart';
import 'package:calculadora_propinas/main.dart'; // para acceder a usuarioActual

class HistorialScreen extends ConsumerStatefulWidget {
  const HistorialScreen({super.key});

  @override
  ConsumerState<HistorialScreen> createState() => _HistorialScreenState();
}

class _HistorialScreenState extends ConsumerState<HistorialScreen> {
  bool mostrarTabla = false;
  final _buscarController = TextEditingController();
  DateTime? _fechaInicio;
  DateTime? _fechaFin;

  void _eliminar(int index) async {
    await DatabaseService().eliminarPropina(index);
    setState(() {});
  }

  void _exportarCSV() async {
    final contenido = await DatabaseService().generarCSV();
    final bytes = Uint8List.fromList(utf8.encode(contenido));

    await FileSaver.instance.saveFile(
      name: 'historial_propinas.csv',
      bytes: bytes,
      mimeType: MimeType.csv,
    );
  }

  List<Propina> _filtrarHistorial(List<Propina> historial) {
    return historial.where((propina) {
      final fecha = propina.fecha;
      final nombreFiltro = _buscarController.text.trim().toLowerCase();

      final coincideNombre = nombreFiltro.isEmpty ||
          propina.montosPorGarzon.keys.any((nombre) => nombre.toLowerCase().contains(nombreFiltro));

      final dentroRango = (_fechaInicio == null || fecha.isAfter(_fechaInicio!)) &&
          (_fechaFin == null || fecha.isBefore(_fechaFin!));

      final coincideRol = usuarioActual.rol == RolUsuario.admin ||
          propina.montosPorGarzon.keys.contains(usuarioActual.nombre);

      return coincideNombre && dentroRango && coincideRol;
    }).toList();
  }

  Future<void> _seleccionarFechaInicio() async {
    final seleccionada = await showDatePicker(
      context: context,
      initialDate: DateTime.now().subtract(const Duration(days: 30)),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (seleccionada != null) {
      setState(() => _fechaInicio = seleccionada);
    }
  }

  Future<void> _seleccionarFechaFin() async {
    final seleccionada = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (seleccionada != null) {
      setState(() => _fechaFin = seleccionada);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Historial de Propinas'),
        backgroundColor: Colors.blue[700],
        foregroundColor: Colors.white,
        actions: [
          if (usuarioActual.rol == RolUsuario.admin)
            IconButton(
              icon: const Icon(Icons.download),
              tooltip: 'Exportar CSV',
              onPressed: _exportarCSV,
            ),
          IconButton(
            icon: Icon(mostrarTabla ? Icons.view_list : Icons.table_chart),
            tooltip: mostrarTabla ? 'Ver como tarjetas' : 'Ver como tabla',
            onPressed: () => setState(() => mostrarTabla = !mostrarTabla),
          ),
        ],
      ),
      body: FutureBuilder<List<Propina>>(
        future: DatabaseService().obtenerHistorial(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError || !snapshot.hasData) {
            return const Center(child: Text('Error al cargar el historial'));
          }

          final historial = _filtrarHistorial(snapshot.data!);

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    TextField(
                      controller: _buscarController,
                      decoration: const InputDecoration(
                        labelText: 'Buscar por nombre de garzón',
                        prefixIcon: Icon(Icons.search),
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _seleccionarFechaInicio,
                            icon: const Icon(Icons.date_range),
                            label: Text(_fechaInicio == null
                                ? 'Desde'
                                : '${_fechaInicio!.day}/${_fechaInicio!.month}/${_fechaInicio!.year}'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _seleccionarFechaFin,
                            icon: const Icon(Icons.date_range),
                            label: Text(_fechaFin == null
                                ? 'Hasta'
                                : '${_fechaFin!.day}/${_fechaFin!.month}/${_fechaFin!.year}'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Divider(),
              Expanded(
                child: historial.isEmpty
                    ? const Center(child: Text('No hay propinas registradas.'))
                    : mostrarTabla
                        ? SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: DataTable(
                              columns: [
                                const DataColumn(label: Text('Fecha')),
                                const DataColumn(label: Text('Total')),
                                const DataColumn(label: Text('Transbank')),
                                const DataColumn(label: Text('Cocina')),
                                const DataColumn(label: Text('Garzones')),
                                if (usuarioActual.rol == RolUsuario.admin)
                                  const DataColumn(label: Text('Eliminar')),
                              ],
                              rows: List.generate(historial.length, (index) {
                                final propina = historial[index];
                                final resumen = propina.montosPorGarzon.entries
                                    .map((e) => '${e.key}: \$${e.value.toStringAsFixed(0)}')
                                    .join(', ');

                                return DataRow(cells: [
                                  DataCell(Text('${propina.fecha.day}/${propina.fecha.month}/${propina.fecha.year}')),
                                  DataCell(Text('\$${propina.montoTotal.toStringAsFixed(0)}')),
                                  DataCell(Text('\$${propina.montoTransbank.toStringAsFixed(0)}')),
                                  DataCell(Text('\$${propina.montoCocina.toStringAsFixed(0)}')),
                                  DataCell(Text(resumen)),
                                  if (usuarioActual.rol == RolUsuario.admin)
                                    DataCell(IconButton(
                                      icon: const Icon(Icons.delete, color: Colors.red),
                                      onPressed: () => setState(() => _eliminar(index)),
                                    )),
                                ]);
                              }),
                            ),
                          )
                        : ListView.builder(
                            itemCount: historial.length,
                            itemBuilder: (context, index) {
                              final propina = historial[index];

                              return Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                child: TipSummary(propina: propina),
                              );
                            },
                          ),
              ),
            ],
          );
        },
      ),
    );
  }
}