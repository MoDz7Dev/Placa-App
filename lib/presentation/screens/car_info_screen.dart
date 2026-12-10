import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:placa_app/config/formatters.dart';
import 'package:placa_app/data/models/consulta_vehiculo.dart';

// ── Paleta clara de la ficha (estilo "car report") ──────────────────
const Color _kInk = Color(0xFF14181F); // texto principal
const Color _kMuted = Color(0xFF8A9099); // etiquetas
const Color _kSoft = Color(0xFFF5F6F8); // fondos suaves
const Color _kLine = Color(0xFFE8EAEE); // bordes
const Color _kGreen = Color(0xFF12B76A); // acento / VIN / botón
const Color _kRed = Color(0xFFE5484D);
const Color _kRedSoft = Color(0xFFFDECEC);
const Color _kAmber = Color(0xFFF5A524);

/// Ficha del vehículo: cabecera con marca, VIN, foto del auto, datos
/// técnicos y, debajo, los datos complementarios (propietario, póliza,
/// conductor, brevete y deudas).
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

    // La ficha es de fondo claro: barras del sistema con íconos oscuros.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 30),
            children: [
              _buildTopBar(context),
              const SizedBox(height: 18),
              _buildBrandHeader(v),
              const SizedBox(height: 10),
              _buildVinRow(v),
              const SizedBox(height: 6),
              _buildCarImage(v),
              const SizedBox(height: 20),
              _buildSpecs(v),
              const SizedBox(height: 18),
              _buildRecordsPill(),
              const SizedBox(height: 20),
              _buildCostRow(context),
              const SizedBox(height: 28),
              _buildDetailSections(),
            ],
          ),
        ),
      ),
    );
  }

  // ── Barra superior: atrás + menú ──────────────────────────────────
  Widget _buildTopBar(BuildContext context) {
    return Row(
      children: [
        _CircleButton(
          icon: Icons.arrow_back,
          onTap: () => Navigator.pop(context),
        ),
        const Spacer(),
        PopupMenuButton<String>(
          tooltip: 'Opciones',
          offset: const Offset(0, 50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          onSelected: (accion) => _onMenu(context, accion),
          itemBuilder: (context) => const [
            PopupMenuItem(value: 'copiar', child: Text('Copiar placa')),
            PopupMenuItem(value: 'resumen', child: Text('Copiar resumen')),
          ],
          child: Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: _kSoft,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.more_vert, color: _kInk, size: 20),
          ),
        ),
      ],
    );
  }

  Future<void> _onMenu(BuildContext context, String accion) async {
    final v = consulta.vehiculo;
    if (accion == 'copiar') {
      await Clipboard.setData(ClipboardData(text: v.placa));
      if (!context.mounted) return;
      _aviso(context, 'Placa copiada: ${v.placa}');
      return;
    }

    final resumen = <String>[
      'Vehículo: ${v.marca} ${v.modelo} ${v.anio}',
      'Placa: ${v.placa}',
      if (v.serie != null) 'VIN: ${v.serie}',
      'Conductor: ${consulta.conductor.nombreCompleto}',
      if (consulta.propietario != null)
        'Propietario: ${consulta.propietario!.nombreCompleto}',
      if (consulta.poliza != null)
        'Póliza: ${consulta.numeroPoliza} (${consulta.poliza!.aseguradora})',
      'Deuda: '
          '${consulta.tieneDeudas ? formatBs(consulta.totalDeuda) : 'sin deudas'}',
    ].join('\n');

    await Clipboard.setData(ClipboardData(text: resumen));
    if (!context.mounted) return;
    _aviso(context, 'Datos copiados al portapapeles');
  }

  void _aviso(BuildContext context, String texto) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(texto), duration: const Duration(seconds: 2)),
    );
  }

  // ── Marca + VIN ───────────────────────────────────────────────────
  Widget _buildBrandHeader(Vehiculo v) {
    final String inicial = v.marca.isEmpty
        ? '?'
        : v.marca.substring(0, 1).toUpperCase();

    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _kLine),
          ),
          child: Text(
            inicial,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: baseColor,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            v.marca,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: _kInk,
              letterSpacing: -0.6,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildVinRow(Vehiculo v) {
    final String etiqueta = v.serie != null ? 'VIN' : 'PLACA';
    final String valor = v.serie ?? v.placa;

    return Row(
      children: [
        SizedBox(
          width: 42,
          child: Text(
            etiqueta,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: _kMuted,
              letterSpacing: 0.8,
            ),
          ),
        ),
        Expanded(
          child: Text(
            valor,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: _kGreen,
              letterSpacing: 0.6,
            ),
          ),
        ),
      ],
    );
  }

  // ── Foto del auto (assets/images) ─────────────────────────────────
  Widget _buildCarImage(Vehiculo v) {
    final String? ruta = _imagenVehiculo(v);

    return SizedBox(
      height: 186,
      child: Center(
        child: ruta != null
            ? Image.asset(ruta, height: 186, fit: BoxFit.contain)
            : Icon(
                _esMoto(v) ? Icons.two_wheeler : Icons.directions_car,
                size: 104,
                color: _kLine,
              ),
      ),
    );
  }

  /// Usa la imagen del registro; si no tiene, elige un PNG de assets
  /// según el color/tipo del vehículo.
  String? _imagenVehiculo(Vehiculo v) {
    if (v.imagen != null) return v.imagen;
    if (_esMoto(v)) return null;

    final String color = v.color.toLowerCase();
    if (color.contains('verde')) return 'assets/images/auto_verde.png';
    if (color.contains('azul') || color.contains('negro')) {
      return 'assets/images/auto_suzuki.png';
    }
    return 'assets/images/auto_blanco.png';
  }

  bool _esMoto(Vehiculo v) => v.tipo.toLowerCase().contains('moto');

  // ── Grid de datos técnicos (3 columnas) ───────────────────────────
  Widget _buildSpecs(Vehiculo v) {
    return Column(
      children: [
        Row(
          children: [
            _SpecCell(label: 'Marca', valor: v.marca),
            _SpecCell(label: 'Modelo', valor: v.modelo),
            _SpecCell(label: 'Año', valor: '${v.anio}'),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            _SpecCell(
              label: 'Motor',
              valor: v.cilindraje != null ? '${v.cilindraje} cc' : '—',
            ),
            _SpecCell(label: 'Combustible', valor: v.combustible ?? '—'),
            _SpecCell(label: 'Tipo', valor: v.tipo),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            _SpecCell(label: 'Clase', valor: v.clase ?? '—'),
            _SpecCell(label: 'Uso', valor: v.uso ?? '—'),
            _SpecCell(
              label: 'Asientos',
              valor: v.asientos != null ? '${v.asientos}' : '—',
            ),
          ],
        ),
      ],
    );
  }

  // ── Píldora "registros encontrados" ───────────────────────────────
  Widget _buildRecordsPill() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: _kSoft,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Información encontrada · ${_totalRegistros()} registros',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13.5,
                color: _kMuted,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const Icon(Icons.search, color: _kMuted, size: 20),
        ],
      ),
    );
  }

  /// Cantidad de datos que se muestran en la ficha (para la píldora).
  int _totalRegistros() {
    final v = consulta.vehiculo;
    final int vehiculo = <Object?>[
      v.placa,
      v.marca,
      v.modelo,
      v.anio,
      v.color,
      v.tipo,
      v.clase,
      v.uso,
      v.combustible,
      v.cilindraje,
      v.asientos,
      v.motor,
      v.serie,
      v.poliza,
      v.copo,
      v.placaAnterior,
    ].where((dato) => dato != null).length;

    final c = consulta.conductor;
    final int conductor = <Object?>[
      c.nombreCompleto,
      c.ci,
      c.telefono,
      c.brevete.numero,
      c.brevete.categoria,
    ].where((dato) => dato != null).length;

    return vehiculo +
        conductor +
        (consulta.propietario != null ? 1 : 0) +
        (consulta.poliza != null ? 1 : 0) +
        consulta.deudas.length;
  }

  // ── Costo / deuda + botón verde ───────────────────────────────────
  Widget _buildCostRow(BuildContext context) {
    final bool debe = consulta.tieneDeudas;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                debe ? 'Deuda total' : 'Estado de deudas',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: _kMuted,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                debe ? formatBs(consulta.totalDeuda) : 'Al día',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: debe ? _kInk : _kGreen,
                  letterSpacing: -0.5,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          height: 46,
          child: ElevatedButton.icon(
            onPressed: () => _mostrarDeudas(context),
            icon: const Icon(Icons.credit_card, size: 18),
            label: Text(debe ? 'Ver deudas' : 'Constancia'),
            style: ElevatedButton.styleFrom(
              backgroundColor: _kGreen,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              textStyle: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _mostrarDeudas(BuildContext context) {
    final pendientes = consulta.deudasPendientes;
    final String mensaje = pendientes.isEmpty
        ? 'El vehículo no tiene deudas pendientes.'
        : pendientes
              .map((d) => '• ${d.concepto}: ${formatBs(d.monto)}')
              .join('\n');

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensaje), duration: const Duration(seconds: 3)),
    );
  }

  // ── Datos complementarios (debajo de la cabecera) ─────────────────
  Widget _buildDetailSections() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildVehiculoCard(),
        const SizedBox(height: 18),
        if (consulta.propietario != null) ...[
          _buildPropietarioCard(),
          const SizedBox(height: 18),
        ],
        _buildPolizaCard(),
        const SizedBox(height: 18),
        _buildConductorCard(),
        const SizedBox(height: 18),
        _buildBreveteCard(),
        const SizedBox(height: 18),
        _buildDeudasCard(),
      ],
    );
  }

  Widget _buildVehiculoCard() {
    final v = consulta.vehiculo;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionTitle('Datos del vehículo'),
        _Card(
          child: Column(
            children: [
              _InfoRow(etiqueta: 'Placa', valor: v.placa),
              _InfoRow(etiqueta: 'Color', valor: v.color),
              if (v.motor != null)
                _InfoRow(etiqueta: 'N° motor', valor: v.motor!),
              if (v.serie != null)
                _InfoRow(etiqueta: 'N° serie (VIN)', valor: v.serie!),
              if (v.copo != null) _InfoRow(etiqueta: 'Copo', valor: v.copo!),
              if (v.poliza != null)
                _InfoRow(etiqueta: 'N° póliza', valor: v.poliza!),
              if (v.placaAnterior != null)
                _InfoRow(etiqueta: 'Placa anterior', valor: v.placaAnterior!),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPropietarioCard() {
    final prop = consulta.propietario!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(
          'Propietario',
          trailing: _Chip(texto: prop.tipo.toUpperCase(), color: baseColor),
        ),
        _Card(
          child: Column(
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: _kSoft,
                    child: Icon(
                      prop.esEmpresa ? Icons.business : Icons.person,
                      color: baseColor,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          prop.nombreCompleto,
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                            color: _kInk,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${prop.esEmpresa ? 'NIT' : 'CI'}: ${prop.ci}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: _kMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (prop.telefono != null)
                _InfoRow(etiqueta: 'Teléfono', valor: prop.telefono!),
              if (prop.direccion != null)
                _InfoRow(etiqueta: 'Dirección', valor: prop.direccion!),
              if (prop.email != null)
                _InfoRow(etiqueta: 'Correo', valor: prop.email!),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPolizaCard() {
    final pol = consulta.poliza;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(
          'Póliza de seguro',
          trailing: pol != null ? _StatusBadge.vigencia(pol.estado) : null,
        ),
        _Card(
          child: pol == null
              ? const _EmptyInfo('Sin póliza de seguro registrada')
              : Column(
                  children: [
                    _InfoRow(
                      etiqueta: 'N° póliza',
                      valor: consulta.numeroPoliza ?? '—',
                    ),
                    _InfoRow(etiqueta: 'Aseguradora', valor: pol.aseguradora),
                    if (pol.cobertura != null)
                      _InfoRow(etiqueta: 'Cobertura', valor: pol.cobertura!),
                    _InfoRow(
                      etiqueta: 'Vigencia desde',
                      valor: formatFecha(pol.inicio),
                    ),
                    _InfoRow(
                      etiqueta: 'Vigencia hasta',
                      valor: formatFecha(pol.vencimiento),
                    ),
                    _InfoRow(
                      etiqueta: 'Días restantes',
                      valor: _textoDias(pol.diasRestantes),
                      valorColor: _colorVigencia(pol.estado),
                    ),
                    if (pol.prima != null)
                      _InfoRow(
                        etiqueta: 'Prima anual',
                        valor: formatBs(pol.prima!),
                      ),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _buildConductorCard() {
    final c = consulta.conductor;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionTitle('Conductor'),
        _Card(
          child: Column(
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: _kSoft,
                    child: Icon(Icons.person, color: baseColor, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          c.nombreCompleto,
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                            color: _kInk,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'CI: ${c.ci}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: _kMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (c.telefono != null)
                _InfoRow(etiqueta: 'Teléfono', valor: c.telefono!),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBreveteCard() {
    final b = consulta.conductor.brevete;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle('Brevete', trailing: _StatusBadge.brevete(b.estado)),
        _Card(
          child: Column(
            children: [
              _InfoRow(etiqueta: 'Número', valor: b.numero),
              _InfoRow(etiqueta: 'Categoría', valor: b.categoria),
              _InfoRow(etiqueta: 'Vence', valor: formatFecha(b.vencimiento)),
              _InfoRow(
                etiqueta: 'Días restantes',
                valor: _textoDias(b.diasRestantes),
                valorColor: _colorBrevete(b.estado),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDeudasCard() {
    final pendientes = consulta.deudasPendientes;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(
          'Deudas pendientes',
          trailing: _Chip(
            texto: pendientes.isEmpty
                ? 'AL DÍA'
                : formatBs(consulta.totalDeuda),
            color: pendientes.isEmpty ? _kGreen : _kRed,
          ),
        ),
        _Card(
          child: pendientes.isEmpty
              ? const _EmptyInfo('Sin deudas pendientes')
              : Column(
                  children: [
                    for (final deuda in pendientes) _DeudaRow(deuda: deuda),
                  ],
                ),
        ),
      ],
    );
  }

  // ── Helpers de formato ────────────────────────────────────────────
  static String _textoDias(int dias) {
    if (dias < 0) return 'Venció hace ${dias.abs()} días';
    if (dias == 0) return 'Vence hoy';
    return 'Quedan $dias días';
  }

  static Color _colorVigencia(EstadoVigencia estado) {
    switch (estado) {
      case EstadoVigencia.vigente:
        return _kGreen;
      case EstadoVigencia.porVencer:
        return _kAmber;
      case EstadoVigencia.vencido:
        return _kRed;
    }
  }

  static Color _colorBrevete(EstadoBrevete estado) {
    switch (estado) {
      case EstadoBrevete.vigente:
        return _kGreen;
      case EstadoBrevete.porVencer:
        return _kAmber;
      case EstadoBrevete.vencido:
        return _kRed;
    }
  }
}

/// Botón circular claro (atrás).
class _CircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;

  const _CircleButton({required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        width: 44,
        height: 44,
        decoration: const BoxDecoration(color: _kSoft, shape: BoxShape.circle),
        child: Icon(icon, color: _kInk, size: 20),
      ),
    );
  }
}

/// Celda del grid de datos técnicos (etiqueta + valor).
class _SpecCell extends StatelessWidget {
  final String label;
  final String valor;

  const _SpecCell({required this.label, required this.valor});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11.5,
              color: _kMuted,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            valor,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 16,
              color: _kInk,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// Título de sección con badge opcional a la derecha.
class _SectionTitle extends StatelessWidget {
  final String texto;
  final Widget? trailing;

  const _SectionTitle(this.texto, {this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              texto,
              style: const TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.w800,
                color: _kInk,
              ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// Tarjeta blanca con borde suave.
class _Card extends StatelessWidget {
  final Widget child;

  const _Card({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _kLine),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}

/// Fila etiqueta / valor de una tarjeta.
class _InfoRow extends StatelessWidget {
  final String etiqueta;
  final String valor;
  final Color? valorColor;

  const _InfoRow({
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
          Text(etiqueta, style: const TextStyle(fontSize: 13, color: _kMuted)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              valor,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: valorColor ?? _kInk,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Chip pequeño con texto de color (tipo de propietario, total de deuda…).
class _Chip extends StatelessWidget {
  final String texto;
  final Color color;

  const _Chip({required this.texto, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        texto,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}

/// Badge de estado (brevete o póliza).
class _StatusBadge extends StatelessWidget {
  final String texto;
  final Color color;

  const _StatusBadge({required this.texto, required this.color});

  factory _StatusBadge.brevete(EstadoBrevete estado) {
    switch (estado) {
      case EstadoBrevete.vigente:
        return const _StatusBadge(texto: 'VIGENTE', color: _kGreen);
      case EstadoBrevete.porVencer:
        return const _StatusBadge(texto: 'POR VENCER', color: _kAmber);
      case EstadoBrevete.vencido:
        return const _StatusBadge(texto: 'VENCIDO', color: _kRed);
    }
  }

  factory _StatusBadge.vigencia(EstadoVigencia estado) {
    switch (estado) {
      case EstadoVigencia.vigente:
        return const _StatusBadge(texto: 'VIGENTE', color: _kGreen);
      case EstadoVigencia.porVencer:
        return const _StatusBadge(texto: 'POR VENCER', color: _kAmber);
      case EstadoVigencia.vencido:
        return const _StatusBadge(texto: 'VENCIDA', color: _kRed);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, size: 7, color: color),
          const SizedBox(width: 5),
          Text(
            texto,
            style: TextStyle(
              color: color,
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

/// Mensaje para tarjetas sin datos.
class _EmptyInfo extends StatelessWidget {
  final String mensaje;

  const _EmptyInfo(this.mensaje);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.info_outline, color: _kMuted, size: 18),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            mensaje,
            style: const TextStyle(fontSize: 13.5, color: _kMuted),
          ),
        ),
      ],
    );
  }
}

/// Fila de una deuda pendiente.
class _DeudaRow extends StatelessWidget {
  final Deuda deuda;

  const _DeudaRow({required this.deuda});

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
              color: _kRedSoft,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(_icono, color: _kRed, size: 17),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  deuda.concepto,
                  style: const TextStyle(
                    fontSize: 13.5,
                    color: _kInk,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (deuda.fecha != null)
                  Text(
                    formatFecha(deuda.fecha!),
                    style: const TextStyle(fontSize: 11, color: _kMuted),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            formatBs(deuda.monto),
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              color: _kRed,
            ),
          ),
        ],
      ),
    );
  }
}
