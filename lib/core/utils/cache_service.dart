import 'dart:async';
import 'dart:collection';
import 'package:flutter/material.dart';

/// Entrada de caché con su tiempo de vida
class CacheEntry<T> {
  final T value;
  final DateTime expirationTime;

  CacheEntry(this.value, this.expirationTime);

  bool get isExpired => DateTime.now().isAfter(expirationTime);
}

/// Servicio de cache para almacenamiento eficiente de datos
class CacheService {
  static CacheService? _instance;
  static CacheService get instance {
    _instance ??= CacheService._internal();
    return _instance!;
  }

  CacheService._internal();

  final Map<String, CacheEntry<Object?>> _cache = {};
  final Map<String, Timer> _timers = {};
  final Queue<String> _lruQueue = Queue<String>();
  final int _maxSize = 100; // Tamaño máximo de la cache

  /// Obtiene un valor de la cache
  T? get<T>(String key) {
    if (_cache.containsKey(key)) {
      final entry = _cache[key] as CacheEntry<T>?;
      
      if (entry != null && !entry.isExpired) {
        // Actualizar LRU
        _lruQueue.remove(key);
        _lruQueue.addLast(key);
        return entry.value;
      } else {
        // Eliminar entrada expirada
        _remove(key);
      }
    }
    return null;
  }

  /// Almacena un valor en la cache
  void put<T>({
    required String key,
    required T value,
    Duration? maxAge,
    VoidCallback? onEviction,
  }) {
    maxAge ??= const Duration(hours: 1); // Valor por defecto: 1 hora
    
    final expirationTime = DateTime.now().add(maxAge);
    final entry = CacheEntry<T>(value, expirationTime);
    
    // Si la clave ya existe, eliminar el timer anterior
    if (_timers.containsKey(key)) {
      _timers[key]?.cancel();
    }
    
    // Agregar a la cache
    _cache[key] = entry;
    
    // Actualizar LRU
    _lruQueue.remove(key);
    _lruQueue.addLast(key);
    
    // Programar la expiración
    _timers[key] = Timer(maxAge, () {
      if (_cache.containsKey(key)) {
        final expiredValue = (_cache[key] as CacheEntry<T>?)?.value;
        _remove(key);
        onEviction?.call();
      }
    });
    
    // Mantener tamaño máximo
    _maintainSize();
  }

  /// Verifica si una clave existe en la cache
  bool containsKey(String key) {
    if (_cache.containsKey(key)) {
      final entry = _cache[key]!;
      if (entry.isExpired) {
        _remove(key);
        return false;
      }
      return true;
    }
    return false;
  }

  /// Elimina una entrada de la cache
  void remove(String key) {
    _remove(key);
  }

  /// Limpia toda la cache
  void clear() {
    _cache.clear();
    for (final timer in _timers.values) {
      timer.cancel();
    }
    _timers.clear();
    _lruQueue.clear();
  }

  /// Obtiene el tamaño actual de la cache
  int get size => _cache.length;

  /// Obtiene estadísticas de la cache
  Map<String, dynamic> getStats() {
    final now = DateTime.now();
    int activeEntries = 0;
    int expiredEntries = 0;
    
    for (final entry in _cache.values) {
      if (entry.isExpired) {
        expiredEntries++;
      } else {
        activeEntries++;
      }
    }
    
    return {
      'total_entries': _cache.length,
      'active_entries': activeEntries,
      'expired_entries': expiredEntries,
      'size_limit': _maxSize,
      'lru_queue_size': _lruQueue.length,
    };
  }

  /// Obtiene todas las claves en la cache
  List<String> get keys => _cache.keys.toList();

  /// Obtiene todas las claves activas en la cache
  List<String> get activeKeys {
    return _cache.entries
        .where((entry) => !entry.value.isExpired)
        .map((entry) => entry.key)
        .toList();
  }

  /// Obtiene todas las claves expiradas en la cache
  List<String> get expiredKeys {
    return _cache.entries
        .where((entry) => entry.value.isExpired)
        .map((entry) => entry.key)
        .toList();
  }

  /// Actualiza el tiempo de vida de una entrada
  bool refresh(String key, {Duration? maxAge}) {
    if (_cache.containsKey(key)) {
      final entry = _cache[key]!;
      if (!entry.isExpired) {
        final value = entry.value;
        _remove(key);
        put(key: key, value: value, maxAge: maxAge);
        return true;
      }
    }
    return false;
  }

  /// Obtiene un valor de la cache o lo calcula si no existe
  T getOrPut<T>({
    required String key,
    required T Function() compute,
    Duration? maxAge,
  }) {
    final cachedValue = get<T>(key);
    if (cachedValue != null) {
      return cachedValue;
    }
    
    final computedValue = compute();
    put(key: key, value: computedValue, maxAge: maxAge);
    return computedValue;
  }

  /// Elimina una entrada internamente
  void _remove(String key) {
    _cache.remove(key);
    _timers[key]?.cancel();
    _timers.remove(key);
    _lruQueue.remove(key);
  }

  /// Mantiene el tamaño máximo de la cache
  void _maintainSize() {
    while (_cache.length > _maxSize && _lruQueue.isNotEmpty) {
      final oldestKey = _lruQueue.removeFirst();
      _remove(oldestKey);
    }
  }

  /// Limpia entradas expiradas
  void cleanExpired() {
    final expiredKeys = _cache.entries
        .where((entry) => entry.value.isExpired)
        .map((entry) => entry.key)
        .toList();
    
    for (final key in expiredKeys) {
      _remove(key);
    }
  }

  /// Obtiene el tiempo restante para una entrada
  Duration? getTimeRemaining(String key) {
    if (_cache.containsKey(key)) {
      final entry = _cache[key]!;
      if (!entry.isExpired) {
        return entry.expirationTime.difference(DateTime.now());
      }
    }
    return null;
  }
}

/// Mixin para widgets que usan cache
mixin UsaCacheMixin<T extends StatefulWidget> on State<T> {
  final CacheService _cache = CacheService.instance;

  /// Obtiene un valor de la cache
  T? getCached<T>(String key) => _cache.get<T>(key);

  /// Almacena un valor en la cache
  void putCached<T>({
    required String key,
    required T value,
    Duration? maxAge,
  }) {
    _cache.put(key: key, value: value, maxAge: maxAge);
  }

  /// Verifica si una clave está en la cache
  bool hasCached(String key) => _cache.containsKey(key);

  /// Elimina una entrada de la cache
  void removeCached(String key) => _cache.remove(key);

  @override
  Widget build(BuildContext context);
}

/// Widget que envuelve contenido con cache
class CachedWidget extends StatefulWidget {
  final String cacheKey;
  final Duration? maxAge;
  final Widget Function(BuildContext context, bool fromCache) builder;
  final Widget? loadingWidget;
  final Widget? errorWidget;

  const CachedWidget({
    super.key,
    required this.cacheKey,
    required this.builder,
    this.maxAge,
    this.loadingWidget,
    this.errorWidget,
  });

  @override
  State<CachedWidget> createState() => _CachedWidgetState();
}

class _CachedWidgetState extends State<CachedWidget> {
  bool _isLoading = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() async {
    final cachedData = CacheService.instance.get(widget.cacheKey);
    if (cachedData != null) {
      // Ya tenemos datos en cache, no necesitamos hacer nada más
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      // Simular carga de datos (esto se implementaría según necesidad)
      // await Future.delayed(Duration(milliseconds: 100));
    } catch (e) {
      setState(() {
        _error = e;
        _isLoading = false;
      });
    } finally {
      if (_isLoading) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null && widget.errorWidget != null) {
      return widget.errorWidget!;
    }

    if (_isLoading && widget.loadingWidget != null) {
      return widget.loadingWidget!;
    }

    final fromCache = CacheService.instance.containsKey(widget.cacheKey);
    return widget.builder(context, fromCache);
  }
}
