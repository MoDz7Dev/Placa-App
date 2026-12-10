// Modelos de dominio para la consulta de un vehículo por placa.
//
// Toda la información vive aquí y es independiente de la fuente de datos
// (hoy un mock local, mañana una API oficial). Así la UI solo consume estos
// objetos y cambiar de backend no obliga a tocar las pantallas.

/// Estado calculado del brevete (licencia de conducir).
enum EstadoBrevete { vigente, porVencer, vencido }

/// Estado de vigencia genérico para documentos con vencimiento
/// (póliza de seguro, SOAT, revisión técnica, etc.).
enum EstadoVigencia { vigente, porVencer, vencido }

/// Días completos que faltan para [fecha] (negativo si ya pasó).
/// Se comparan solo las fechas (sin horas) para no bailar según la hora.
int diasHasta(DateTime fecha) {
  final hoy = DateTime.now();
  final objetivo = DateTime(fecha.year, fecha.month, fecha.day);
  final hoySinHora = DateTime(hoy.year, hoy.month, hoy.day);
  return objetivo.difference(hoySinHora).inDays;
}

/// Estado derivado de una fecha de vencimiento.
EstadoVigencia estadoVigencia(DateTime vencimiento, {int diasAviso = 30}) {
  final dias = diasHasta(vencimiento);
  if (dias < 0) return EstadoVigencia.vencido;
  if (dias <= diasAviso) return EstadoVigencia.porVencer;
  return EstadoVigencia.vigente;
}

/// Lee una fecha de un JSON que puede traer `<clave>Dias` (relativa a hoy,
/// para que los datos de demo no caduquen) o una fecha ISO en `<clave>`.
DateTime _fechaDesdeJson(
  Map<String, dynamic> json,
  String clave, {
  required String claveDias,
}) {
  final dias = json[claveDias];
  if (dias is int) return DateTime.now().add(Duration(days: dias));
  return DateTime.parse(json[clave] as String);
}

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
    return Brevete(
      numero: json['numero'] as String,
      categoria: json['categoria'] as String,
      // Demo: fecha relativa a "hoy" para que los estados no caduquen.
      vencimiento: _fechaDesdeJson(
        json,
        'vencimiento',
        claveDias: 'vencimientoDias',
      ),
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
  final String? poliza; // número de póliza (también sirve para buscar)
  final String? placaAnterior;
  final String? copo;

  /// Clase (ej. "Camioneta 4x4"), uso ("Particular"/"Comercial"),
  /// combustible, cilindraje (cc), número de asientos y los números de
  /// motor y serie (VIN).
  final String? clase;
  final String? uso;
  final String? combustible;
  final int? cilindraje;
  final int? asientos;
  final String? motor;
  final String? serie;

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
    this.clase,
    this.uso,
    this.combustible,
    this.cilindraje,
    this.asientos,
    this.motor,
    this.serie,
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
    clase: json['clase'] as String?,
    uso: json['uso'] as String?,
    combustible: json['combustible'] as String?,
    cilindraje: (json['cilindraje'] as num?)?.toInt(),
    asientos: (json['asientos'] as num?)?.toInt(),
    motor: json['motor'] as String?,
    serie: json['serie'] as String?,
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
    if (clase != null) 'clase': clase,
    if (uso != null) 'uso': uso,
    if (combustible != null) 'combustible': combustible,
    if (cilindraje != null) 'cilindraje': cilindraje,
    if (asientos != null) 'asientos': asientos,
    if (motor != null) 'motor': motor,
    if (serie != null) 'serie': serie,
    if (imagen != null) 'imagen': imagen,
  };
}

/// Datos del propietario registral del vehículo.
class Propietario {
  final String nombreCompleto;
  final String ci; // carnet o NIT si es empresa
  final String? telefono;
  final String? direccion;
  final String? email;

  /// "Persona natural" o "Empresa".
  final String tipo;

  const Propietario({
    required this.nombreCompleto,
    required this.ci,
    this.telefono,
    this.direccion,
    this.email,
    this.tipo = 'Persona natural',
  });

  factory Propietario.fromJson(Map<String, dynamic> json) => Propietario(
    nombreCompleto: json['nombreCompleto'] as String,
    ci: json['ci'] as String,
    telefono: json['telefono'] as String?,
    direccion: json['direccion'] as String?,
    email: json['email'] as String?,
    tipo: (json['tipo'] as String?) ?? 'Persona natural',
  );

  Map<String, dynamic> toJson() => {
    'nombreCompleto': nombreCompleto,
    'ci': ci,
    if (telefono != null) 'telefono': telefono,
    if (direccion != null) 'direccion': direccion,
    if (email != null) 'email': email,
    'tipo': tipo,
  };

  /// `true` cuando el propietario es una empresa (no una persona).
  bool get esEmpresa => tipo.toLowerCase().contains('empresa');
}

/// Datos del seguro (póliza) asociado al vehículo.
///
/// El número de la póliza vive en [Vehiculo.poliza] (es el criterio de
/// búsqueda), aquí se guardan los datos del seguro en sí.
class Poliza {
  final String aseguradora;
  final String? cobertura; // ej. "Responsabilidad civil + robo total"
  final DateTime inicio;
  final DateTime vencimiento;
  final double? prima; // en Bolivianos (Bs)
  final bool activa; // anulada / cancelada = false

  const Poliza({
    required this.aseguradora,
    required this.inicio,
    required this.vencimiento,
    this.cobertura,
    this.prima,
    this.activa = true,
  });

  factory Poliza.fromJson(Map<String, dynamic> json) => Poliza(
    aseguradora: json['aseguradora'] as String,
    cobertura: json['cobertura'] as String?,
    inicio: _fechaDesdeJson(json, 'inicio', claveDias: 'inicioDias'),
    vencimiento: _fechaDesdeJson(
      json,
      'vencimiento',
      claveDias: 'vencimientoDias',
    ),
    prima: (json['prima'] as num?)?.toDouble(),
    activa: (json['activa'] as bool?) ?? true,
  );

  Map<String, dynamic> toJson() => {
    'aseguradora': aseguradora,
    if (cobertura != null) 'cobertura': cobertura,
    'inicio': inicio.toIso8601String(),
    'vencimiento': vencimiento.toIso8601String(),
    if (prima != null) 'prima': prima,
    'activa': activa,
  };

  /// Días que faltan para el vencimiento (negativo si ya venció).
  int get diasRestantes => diasHasta(vencimiento);

  /// Estado de vigencia de la póliza.
  EstadoVigencia get estado =>
      activa ? estadoVigencia(vencimiento) : EstadoVigencia.vencido;

  /// `true` si la póliza cubre al vehículo hoy.
  bool get vigente => estado != EstadoVigencia.vencido;
}

/// Resultado completo de una consulta: vehículo + propietario + conductor +
/// póliza + deudas.
class ConsultaVehiculo {
  final Vehiculo vehiculo;
  final Conductor conductor;
  final List<Deuda> deudas;

  /// Propietario registral (opcional: los registros antiguos no lo tienen).
  final Propietario? propietario;

  /// Datos del seguro (opcional: hay vehículos sin póliza).
  final Poliza? poliza;

  const ConsultaVehiculo({
    required this.vehiculo,
    required this.conductor,
    this.deudas = const [],
    this.propietario,
    this.poliza,
  });

  factory ConsultaVehiculo.fromJson(Map<String, dynamic> json) {
    final propietarioJson = json['propietario'];
    final polizaJson = json['poliza'];
    return ConsultaVehiculo(
      vehiculo: Vehiculo.fromJson(json['vehiculo'] as Map<String, dynamic>),
      conductor: Conductor.fromJson(json['conductor'] as Map<String, dynamic>),
      deudas: (json['deudas'] as List<dynamic>? ?? [])
          .map((e) => Deuda.fromJson(e as Map<String, dynamic>))
          .toList(),
      propietario: propietarioJson is Map<String, dynamic>
          ? Propietario.fromJson(propietarioJson)
          : null,
      poliza: polizaJson is Map<String, dynamic>
          ? Poliza.fromJson(polizaJson)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'vehiculo': vehiculo.toJson(),
    'conductor': conductor.toJson(),
    if (propietario != null) 'propietario': propietario!.toJson(),
    if (poliza != null) 'poliza': poliza!.toJson(),
    'deudas': deudas.map((d) => d.toJson()).toList(),
  };

  /// Número de póliza (vive en el vehículo porque es criterio de búsqueda).
  String? get numeroPoliza => vehiculo.poliza;

  /// `true` si hay datos de póliza registrados.
  bool get tienePoliza => poliza != null && numeroPoliza != null;

  /// Solo las deudas no pagadas.
  List<Deuda> get deudasPendientes => deudas.where((d) => !d.pagada).toList();

  /// Suma total de lo que se debe.
  double get totalDeuda =>
      deudasPendientes.fold(0.0, (suma, d) => suma + d.monto);

  /// ¿Tiene alguna deuda pendiente?
  bool get tieneDeudas => deudasPendientes.isNotEmpty;
}
