import 'package:hive/hive.dart';
import '../domain/entities/propina.dart';
import '../domain/repositories/propina_repository.dart';
import '../data/repositories/propina_repository_impl.dart';

class DatabaseService implements PropinaRepository {
  static DatabaseService? _instance;
  final Box box;

  DatabaseService._internal(this.box);

  factory DatabaseService() {
    if (_instance == null) {
      throw Exception('DatabaseService no ha sido inicializado. Llama a DatabaseService.init() primero.');
    }
    return _instance!;
  }

  static Future<void> init(Box box) async {
    _instance = DatabaseService._internal(box);
  }

  @override
  Future<void> guardarPropina(Propina propina) async {
    return (await _getRepository()).guardarPropina(propina);
  }

  @override
  Future<List<Propina>> obtenerHistorial() async {
    return (await _getRepository()).obtenerHistorial();
  }

  @override
  Future<void> eliminarPropina(int index) async {
    return (await _getRepository()).eliminarPropina(index);
  }

  @override
  Future<String> generarCSV() async {
    return (await _getRepository()).generarCSV();
  }

  Future<PropinaRepositoryImpl> _getRepository() async {
    return PropinaRepositoryImpl(box);
  }
}