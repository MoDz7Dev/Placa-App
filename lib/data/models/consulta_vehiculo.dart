// Modelos de dominio para la consulta de un vehículo por placa.
//
// Toda la información vive aquí y es independiente de la fuente de datos
// (hoy un mock local, mañana una API oficial). Así la UI solo consume estos
// objetos y cambiar de backend no obliga a tocar las pantallas.

/// Estado calculado del brevete (licencia de conducir).
enum EstadoBrevete { vigente, porVencer, vencido }

/// Brevete / licencia de conducir del conductor.
class Brevete {
  final String numero;
  final String categoria; // ej. "Particular", "Profesional", "Categoría B"
  final DateTime vencimiento;

  const Brevete({
    required this.numero,
    required this.categoria,
    required this.vencimiento,
  });

  factory Brevete.fromJson(Map<String, dynamic> json) {
    final dias = json['vencimientoDias'];
    final DateTime venc;
    if (dias is int) {
      // Demo: fecha relativa a "hoy" para que los estados no caduquen.
      venc = DateTime.now().add(Duration(days: dias));
    } else {
      venc = DateTime.parse(json['vencimiento'] as String);
    }
    return Brevete(
      numero: json['numero'] as String,
      categoria: json['categoria'] as String,
      vencimiento: venc,
    );
  }

  Map<String, dynamic> toJson() => {
        'numero': numero,
        'categoria': categoria,
        'vencimiento': vencimiento.toIso8601String(),
      };

  /// Días que faltan para el vencimiento (negativo si ya venció).
  /// Se comparan solo las fechas (sin horas) para no bailar según la hora.
  int get diasRestantes {
    final hoy = DateTime.now();
    final venc = DateTime(vencimiento.year, vencimiento.month, vencimiento.day);
    final hoySinHora = DateTime(hoy.year, hoy.month, hoy.day);
    return venc.difference(hoySinHora).inDays;
  }

  /// Estado derivado de los días restantes.
  EstadoBrevete get estado {
    final dias = diasRestantes;
    if (dias < 0) return EstadoBrevete.vencido;
    if (dias <= 30) return EstadoBrevete.porVencer;
    return EstadoBrevete.vigente;
  }
}

/// Datos del conductor asociado al vehículo.
class Conductor {
  final String nombreCompleto;
  final String ci;
  final String? telefono;
  final String? fotoUrl;
  final Brevete brevete;

  const Conductor({
    required this.nombreCompleto,
    required this.ci,
    required this.brevete,
    this.telefono,
    this.fotoUrl,
  });

  factory Conductor.fromJson(Map<String, dynamic> json) => Conductor(
        nombreCompleto: json['nombreCompleto'] as String,
        ci: json['ci'] as String,
        telefono: json['telefono'] as String?,
        fotoUrl: json['fotoUrl'] as String?,
        brevete: Brevete.fromJson(json['brevete'] as Map<String, dynamic>),
      );

  Map<String, dynamic> toJson() => {
        'nombreCompleto': nombreCompleto,
        'ci': ci,
        if (telefono != null) 'telefono': telefono,
        if (fotoUrl != null) 'fotoUrl': fotoUrl,
        'brevete': brevete.toJson(),
      };
}

/// Tipo de deuda pendiente.
enum TipoDeuda { impuesto, multa, peaje, otro }

TipoDeuda _tipoDeudaDesde(String? nombre) => TipoDeuda.values.firstWhere(
      (e) => e.name == nombre,
      orElse: () => TipoDeuda.otro,
    );

/// Una deuda (impuesto, multa, etc.) asociada al vehículo o al conductor.
class Deuda {
  final String concepto;
  final double monto; // en Bolivianos (Bs)
  final TipoDeuda tipo;
  final DateTime? fecha;
  final bool pagada;

  const Deuda({
    required this.concepto,
    required this.monto,
    this.tipo = TipoDeuda.otro,
    this.fecha,
    this.pagada = false,
  });

  factory Deuda.fromJson(Map<String, dynamic> json) => Deuda(
        concepto: json['concepto'] as String,
        monto: (json['monto'] as num).toDouble(),
        tipo: _tipoDeudaDesde(json['tipo'] as String?),
        fecha: json['fecha'] != null
            ? DateTime.parse(json['fecha'] as String)
            : null,
        pagada: (json['pagada'] as bool?) ?? false,
      );

  Map<String, dynamic> toJson() => {
        'concepto': concepto,
        'monto': monto,
        'tipo': tipo.name,
        if (fecha != null) 'fecha': fecha!.toIso8601String(),
        'pagada': pagada,
      };
}

/// Datos técnicos del vehículo.
class Vehiculo {
  final String placa;
  final String marca;
  final String modelo;
  final int anio;
  final String color;
  final String tipo; // Automóvil, Motocicleta, Camioneta...
  final String? poliza;
  final String? placaAnterior;
  final String? copo;
  final String? imagen; // ruta de asset opcional

  const Vehiculo({
    required this.placa,
    required this.marca,
    required this.modelo,
    required this.anio,
    required this.color,
    required this.tipo,
    this.poliza,
    this.placaAnterior,
    this.copo,
    this.imagen,
  });

  factory Vehiculo.fromJson(Map<String, dynamic> json) => Vehiculo(
        placa: json['placa'] as String,
        marca: json['marca'] as String,
        modelo: json['modelo'] as String,
        anio: (json['anio'] as num).toInt(),
        color: json['color'] as String,
        tipo: json['tipo'] as String,
        poliza: json['poliza'] as String?,
        placaAnterior: json['placaAnterior'] as String?,
        copo: json['copo'] as String?,
        imagen: json['imagen'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'placa': placa,
        'marca': marca,
        'modelo': modelo,
        'anio': anio,
        'color': color,
        'tipo': tipo,
        if (poliza != null) 'poliza': poliza,
        if (placaAnterior != null) 'placaAnterior': placaAnterior,
        if (copo != null) 'copo': copo,
        if (imagen != null) 'imagen': imagen,
      };
}

/// Resultado completo de una consulta: vehículo + conductor + deudas.
class ConsultaVehiculo {
  final Vehiculo vehiculo;
  final Conductor conductor;
  final List<Deuda> deudas;

  const ConsultaVehiculo({
    required this.vehiculo,
    required this.conductor,
    this.deudas = const [],
  });

  factory ConsultaVehiculo.fromJson(Map<String, dynamic> json) =>
      ConsultaVehiculo(
        vehiculo: Vehiculo.fromJson(json['vehiculo'] as Map<String, dynamic>),
        conductor:
            Conductor.fromJson(json['conductor'] as Map<String, dynamic>),
        deudas: (json['deudas'] as List<dynamic>? ?? [])
            .map((e) => Deuda.fromJson(e as Map<String, dynamic>))
            .toList(),
      );

  Map<String, dynamic> toJson() => {
        'vehiculo': vehiculo.toJson(),
        'conductor': conductor.toJson(),
        'deudas': deudas.map((d) => d.toJson()).toList(),
      };

  /// Solo las deudas no pagadas.
  List<Deuda> get deudasPendientes =>
      deudas.where((d) => !d.pagada).toList();

  /// Suma total de lo que se debe.
  double get totalDeuda =>
      deudasPendientes.fold(0.0, (suma, d) => suma + d.monto);

  /// ¿Tiene alguna deuda pendiente?
  bool get tieneDeudas => deudasPendientes.isNotEmpty;
}
