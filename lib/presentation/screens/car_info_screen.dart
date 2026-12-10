import 'package:flutter/material.dart';
import 'package:placa_app/config/formatters.dart';
import 'package:placa_app/config/theme/app_theme.dart';
import 'package:placa_app/data/models/consulta_vehiculo.dart';

/// Pantalla de resultado: muestra los datos del vehículo, del conductor,
/// el estado de su brevete y las deudas pendientes.
class CarInfoScreen extends StatelessWidget {
  final ConsultaVehiculo consulta;
  final Color baseColor;

  const CarInfoScreen({
    super.key,
    required this.consulta,
    required this.baseColor,
  });

  @override
  Widget build(BuildContext context) {
    final v = consulta.vehiculo;
    final prop = consulta.propietario;
    final pol = consulta.poliza;

    return Scaffold(
      backgroundColor: kDarkBackground,
      body: SafeArea(
        child: Column(
          children: [
            _BarraSuperior(baseColor: baseColor),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  // ── Encabezado con la placa ──
                  _Tarjeta(
                    child: Row(
                      children: [
                        // Foto del vehículo (si el registro la tiene).
                        Container(
                          width: 88,
                          height: 62,
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: baseColor.withValues(alpha: 0.35),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: v.imagen != null
                              ? Image.asset(v.imagen!, fit: BoxFit.contain)
                              : const Icon(Icons.directions_car,
                                  color: Colors.white, size: 30),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Placa con estilo de matrícula.
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(8),
                                  border:
                                      Border.all(color: Colors.black54, width: 2),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black26,
                                      blurRadius: 6,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Text(
                                  v.placa,
                                  style: const TextStyle(
                                    color: Color(0xFF1B2A3A),
                                    fontSize: 22,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 4,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '${v.marca} ${v.modelo} · ${v.anio}',
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  // ── Datos del vehículo ──
                  _Seccion(
                    titulo: 'Vehículo',
                    icono: Icons.badge_outlined,
                    baseColor: baseColor,
                    child: Column(
                      children: [
                        _FilaInfo(etiqueta: 'Placa', valor: v.placa),
                        _FilaInfo(etiqueta: 'Marca', valor: v.marca),
                        _FilaInfo(etiqueta: 'Modelo', valor: v.modelo),
                        _FilaInfo(etiqueta: 'Año', valor: '${v.anio}'),
                        _FilaInfo(etiqueta: 'Color', valor: v.color),
                        _FilaInfo(etiqueta: 'Tipo', valor: v.tipo),
                        if (v.clase != null)
                          _FilaInfo(etiqueta: 'Clase', valor: v.clase!),
                        if (v.uso != null)
                          _FilaInfo(etiqueta: 'Uso', valor: v.uso!),
                        if (v.combustible != null)
                          _FilaInfo(
                            etiqueta: 'Combustible',
                            valor: v.combustible!,
                          ),
                        if (v.cilindraje != null)
                          _FilaInfo(
                            etiqueta: 'Cilindraje',
                            valor: '${v.cilindraje} cc',
                          ),
                        if (v.asientos != null)
                          _FilaInfo(etiqueta: 'Asientos', valor: '${v.asientos}'),
                        if (v.motor != null)
                          _FilaInfo(etiqueta: 'N° motor', valor: v.motor!),
                        if (v.serie != null)
                          _FilaInfo(etiqueta: 'N° serie (VIN)', valor: v.serie!),
                        if (v.copo != null)
                          _FilaInfo(etiqueta: 'Copo', valor: v.copo!),
                        if (v.placaAnterior != null)
                          _FilaInfo(
                            etiqueta: 'Placa anterior',
                            valor: v.placaAnterior!,
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // ── Propietario ──
                  if (prop != null) ...[
                    _Seccion(
                      titulo: 'Propietario',
                      icono: prop.esEmpresa
                          ? Icons.business_outlined
                          : Icons.person_pin_outlined,
                      baseColor: baseColor,
                      trailing: _ChipInfo(texto: prop.tipo, color: baseColor),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 24,
                                backgroundColor: baseColor,
                                child: Icon(
                                  prop.esEmpresa
                                      ? Icons.business
                                      : Icons.person,
                                  color: Colors.white,
                                  size: 26,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      prop.nombreCompleto,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${prop.esEmpresa ? 'NIT' : 'CI'}: ${prop.ci}',
                                      style: const TextStyle(
                                        color: Colors.white60,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          if (prop.telefono != null) ...[
                            const SizedBox(height: 12),
                            _FilaInfo(
                              etiqueta: 'Teléfono',
                              valor: prop.telefono!,
                            ),
                          ],
                          if (prop.direccion != null)
                            _FilaInfo(
                              etiqueta: 'Dirección',
                              valor: prop.direccion!,
                            ),
                          if (prop.email != null)
                            _FilaInfo(etiqueta: 'Correo', valor: prop.email!),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // ── Datos del conductor ──
                  _Seccion(
                    titulo: 'Conductor',
                    icono: Icons.person_outline,
                    baseColor: baseColor,
                    child: Column(
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 26,
                              backgroundColor: baseColor,
                              child: const Icon(Icons.person,
                                  color: Colors.white, size: 30),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    consulta.conductor.nombreCompleto,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'CI: ${consulta.conductor.ci}',
                                    style: const TextStyle(
                                      color: Colors.white60,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        if (consulta.conductor.telefono != null) ...[
                          const SizedBox(height: 12),
                          _FilaInfo(
                            etiqueta: 'Teléfono',
                            valor: consulta.conductor.telefono!,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  // ── Brevete ──
                  _Seccion(
                    titulo: 'Brevete',
                    icono: Icons.credit_card,
                    baseColor: baseColor,
                    trailing: _BadgeEstado(
                        estado: consulta.conductor.brevete.estado),
                    child: Column(
                      children: [
                        _FilaInfo(
                          etiqueta: 'Número',
                          valor: consulta.conductor.brevete.numero,
                        ),
                        _FilaInfo(
                          etiqueta: 'Categoría',
                          valor: consulta.conductor.brevete.categoria,
                        ),
                        _FilaInfo(
                          etiqueta: 'Vence',
                          valor: formatFecha(
                              consulta.conductor.brevete.vencimiento),
                        ),
                        _FilaInfo(
                          etiqueta: 'Días restantes',
                          valor: _textoDiasRestantes(
                              consulta.conductor.brevete.diasRestantes),
                          valorColor:
                              _colorEstado(consulta.conductor.brevete.estado),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // ── Póliza de seguro ──
                  _Seccion(
                    titulo: 'Póliza de seguro',
                    icono: Icons.verified_user_outlined,
                    baseColor: baseColor,
                    trailing:
                        pol != null ? _BadgeVigencia(estado: pol.estado) : null,
                    child: pol == null
                        ? const _TextoVacio(
                            mensaje: 'Sin póliza de seguro registrada',
                          )
                        : Column(
                            children: [
                              _FilaInfo(
                                etiqueta: 'N° póliza',
                                valor: consulta.numeroPoliza ?? '—',
                              ),
                              _FilaInfo(
                                etiqueta: 'Aseguradora',
                                valor: pol.aseguradora,
                              ),
                              if (pol.cobertura != null)
                                _FilaInfo(
                                  etiqueta: 'Cobertura',
                                  valor: pol.cobertura!,
                                ),
                              _FilaInfo(
                                etiqueta: 'Vigencia desde',
                                valor: formatFecha(pol.inicio),
                              ),
                              _FilaInfo(
                                etiqueta: 'Vigencia hasta',
                                valor: formatFecha(pol.vencimiento),
                              ),
                              _FilaInfo(
                                etiqueta: 'Días restantes',
                                valor: _textoDiasRestantes(pol.diasRestantes),
                                valorColor: _colorVigencia(pol.estado),
                              ),
                              if (pol.prima != null)
                                _FilaInfo(
                                  etiqueta: 'Prima anual',
                                  valor: formatBs(pol.prima!),
                                ),
                            ],
                          ),
                  ),
                  const SizedBox(height: 16),

                  // ── Deudas ──
                  _Seccion(
                    titulo: 'Deudas pendientes',
                    icono: Icons.receipt_long_outlined,
                    baseColor: baseColor,
                    trailing: _BadgeTotal(
                      total: consulta.totalDeuda,
                      tieneDeudas: consulta.tieneDeudas,
                    ),
                    child: consulta.tieneDeudas
                        ? Column(
                            children: [
                              for (final deuda in consulta.deudasPendientes)
                                _FilaDeuda(deuda: deuda, baseColor: baseColor),
                            ],
                          )
                        : const Padding(
                            padding: EdgeInsets.symmetric(vertical: 8),
                            child: Row(
                              children: [
                                Icon(Icons.check_circle,
                                    color: Color(0xFF37D67A), size: 22),
                                SizedBox(width: 10),
                                Text(
                                  'Sin deudas pendientes',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Helpers de formato ──────────────────────────────────────────

  static String _textoDiasRestantes(int dias) {
    if (dias < 0) return 'Venció hace ${dias.abs()} días';
    if (dias == 0) return 'Vence hoy';
    return 'Quedan $dias días';
  }

  static Color _colorEstado(EstadoBrevete estado) {
    switch (estado) {
      case EstadoBrevete.vigente:
        return const Color(0xFF37D67A);
      case EstadoBrevete.porVencer:
        return const Color(0xFFFFB020);
      case EstadoBrevete.vencido:
        return const Color(0xFFFF5A5F);
    }
  }

  /// Color según la vigencia de la póliza.
  static Color _colorVigencia(EstadoVigencia estado) {
    switch (estado) {
      case EstadoVigencia.vigente:
        return const Color(0xFF37D67A);
      case EstadoVigencia.porVencer:
        return const Color(0xFFFFB020);
      case EstadoVigencia.vencido:
        return const Color(0xFFFF5A5F);
    }
  }
}
// ══════════════════════════════════════════════════════════════════
// Widgets auxiliares
// ══════════════════════════════════════════════════════════════════

/// Barra superior con botón atrás y título.
class _BarraSuperior extends StatelessWidget {
  final Color baseColor;
  const _BarraSuperior({required this.baseColor});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, left: 6, right: 16),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          const Expanded(
            child: Text(
              'Resultado de la consulta',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Contenedor base tipo tarjeta.
class _Tarjeta extends StatelessWidget {
  final Widget child;
  const _Tarjeta({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kSecondaryBlue,
        borderRadius: BorderRadius.circular(18),
      ),
      child: child,
    );
  }
}

/// Sección con título, ícono, badge opcional y contenido.
class _Seccion extends StatelessWidget {
  final String titulo;
  final IconData icono;
  final Color baseColor;
  final Widget? trailing;
  final Widget child;

  const _Seccion({
    required this.titulo,
    required this.icono,
    required this.baseColor,
    required this.child,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return _Tarjeta(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icono, color: baseColor, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  titulo,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              ?trailing,
            ],
          ),
          const Divider(color: Colors.white12, height: 20),
          child,
        ],
      ),
    );
  }
}
/// Fila etiqueta / valor.
class _FilaInfo extends StatelessWidget {
  final String etiqueta;
  final String valor;
  final Color? valorColor;

  const _FilaInfo({
    required this.etiqueta,
    required this.valor,
    this.valorColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            etiqueta,
            style: const TextStyle(color: Colors.white60, fontSize: 14),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              valor,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: valorColor ?? Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Badge del estado del brevete.
class _BadgeEstado extends StatelessWidget {
  final EstadoBrevete estado;
  const _BadgeEstado({required this.estado});

  @override
  Widget build(BuildContext context) {
    late final String texto;
    late final Color color;
    late final IconData icono;
    switch (estado) {
      case EstadoBrevete.vigente:
        texto = 'VIGENTE';
        color = const Color(0xFF37D67A);
        icono = Icons.check_circle;
        break;
      case EstadoBrevete.porVencer:
        texto = 'POR VENCER';
        color = const Color(0xFFFFB020);
        icono = Icons.warning_amber_rounded;
        break;
      case EstadoBrevete.vencido:
        texto = 'VENCIDO';
        color = const Color(0xFFFF5A5F);
        icono = Icons.cancel;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.6)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icono, color: color, size: 14),
          const SizedBox(width: 4),
          Text(
            texto,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
/// Badge con el total adeudado.
class _BadgeTotal extends StatelessWidget {
  final double total;
  final bool tieneDeudas;
  const _BadgeTotal({required this.total, required this.tieneDeudas});

  @override
  Widget build(BuildContext context) {
    final color =
        tieneDeudas ? const Color(0xFFFF5A5F) : const Color(0xFF37D67A);
    final texto = tieneDeudas ? formatBs(total) : 'AL DÍA';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.6)),
      ),
      child: Text(
        texto,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

/// Fila de una deuda individual.
class _FilaDeuda extends StatelessWidget {
  final Deuda deuda;
  final Color baseColor;
  const _FilaDeuda({required this.deuda, required this.baseColor});

  IconData get _icono {
    switch (deuda.tipo) {
      case TipoDeuda.impuesto:
        return Icons.account_balance;
      case TipoDeuda.multa:
        return Icons.gavel;
      case TipoDeuda.peaje:
        return Icons.toll;
      case TipoDeuda.otro:
        return Icons.receipt_long;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: baseColor.withValues(alpha: 0.22),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(_icono, color: baseColor, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  deuda.concepto,
                  style: const TextStyle(color: Colors.white, fontSize: 13.5),
                ),
                if (deuda.fecha != null)
                  Text(
                    formatFecha(deuda.fecha!),
                    style: const TextStyle(color: Colors.white38, fontSize: 11),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            formatBs(deuda.monto),
            style: const TextStyle(
              color: Color(0xFFFF8A8D),
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

/// Badge del estado de vigencia de la póliza (vigente / por vencer / vencida).
class _BadgeVigencia extends StatelessWidget {
  final EstadoVigencia estado;
  const _BadgeVigencia({required this.estado});

  @override
  Widget build(BuildContext context) {
    late final String texto;
    late final Color color;
    late final IconData icono;
    switch (estado) {
      case EstadoVigencia.vigente:
        texto = 'VIGENTE';
        color = const Color(0xFF37D67A);
        icono = Icons.verified;
        break;
      case EstadoVigencia.porVencer:
        texto = 'POR VENCER';
        color = const Color(0xFFFFB020);
        icono = Icons.warning_amber_rounded;
        break;
      case EstadoVigencia.vencido:
        texto = 'VENCIDA';
        color = const Color(0xFFFF5A5F);
        icono = Icons.error_outline;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.6)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icono, color: color, size: 14),
          const SizedBox(width: 4),
          Text(
            texto,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

/// Chip pequeño con texto (ej. "Persona natural" / "Empresa").
class _ChipInfo extends StatelessWidget {
  final String texto;
  final Color color;
  const _ChipInfo({required this.texto, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.55)),
      ),
      child: Text(
        texto.toUpperCase(),
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10.5,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}

/// Mensaje para secciones que no tienen datos (ej. sin póliza).
class _TextoVacio extends StatelessWidget {
  final String mensaje;
  const _TextoVacio({required this.mensaje});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          const Icon(Icons.info_outline, color: Colors.white38, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              mensaje,
              style: const TextStyle(color: Colors.white54, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}

