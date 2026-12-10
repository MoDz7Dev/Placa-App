import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:placa_app/config/formatters.dart';
import 'package:placa_app/config/vehiculo_assets.dart';
import 'package:placa_app/data/models/consulta_vehiculo.dart';
import 'package:placa_app/data/services/historial_store.dart';
import 'package:placa_app/presentation/screens/car_info_screen.dart';

// Misma paleta clara que la ficha del vehículo.
const Color _kInk = Color(0xFF14181F);
const Color _kMuted = Color(0xFF8A9099);
const Color _kSoft = Color(0xFFF5F6F8);
const Color _kLine = Color(0xFFE8EAEE);
const Color _kGreen = Color(0xFF12B76A);
const Color _kRed = Color(0xFFE5484D);

/// Historial de vehículos consultados en una cuadrícula con su imagen.
/// Al tocar una tarjeta se abre la ficha del vehículo consultado.
class HistorialScreen extends StatefulWidget {
  final Color baseColor;

  /// Permite inyectar el almacenamiento (útil en tests).
  final HistorialStore? store;

  const HistorialScreen({super.key, required this.baseColor, this.store});

  @override
  State<HistorialScreen> createState() => _HistorialScreenState();
}

class _HistorialScreenState extends State<HistorialScreen> {
  late final HistorialStore _store = widget.store ?? HistorialStore();
  List<ConsultaVehiculo> _consultas = const [];
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    final lista = await _store.cargar();
    if (!mounted) return;
    setState(() {
      _consultas = lista;
      _cargando = false;
    });
  }

  Future<void> _abrir(ConsultaVehiculo consulta) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            CarInfoScreen(consulta: consulta, baseColor: widget.baseColor),
      ),
    );
    // Al volver, la consulta puede haber cambiado de posición.
    await _cargar();
  }

  Future<void> _limpiar() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Borrar el historial?'),
        content: const Text(
          'Se quitarán todos los vehículos consultados de este dispositivo.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Borrar'),
          ),
        ],
      ),
    );

    if (confirmar != true) return;
    await _store.limpiar();
    await _cargar();
  }

  @override
  Widget build(BuildContext context) {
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
          child: Column(
            children: [
              _buildTopBar(),
              Expanded(
                child: _cargando
                    ? const Center(
                        child: CircularProgressIndicator(color: _kInk),
                      )
                    : _consultas.isEmpty
                    ? _buildVacio()
                    : _buildGrid(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 8, 6),
      child: Row(
        children: [
          _CircleButton(
            icon: Icons.arrow_back,
            onTap: () => Navigator.pop(context),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Historial',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: _kInk,
                letterSpacing: -0.4,
              ),
            ),
          ),
          if (_consultas.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: _kSoft,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${_consultas.length}',
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: _kMuted,
                ),
              ),
            ),
            IconButton(
              tooltip: 'Borrar historial',
              onPressed: _limpiar,
              icon: const Icon(Icons.delete_outline, color: _kMuted),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildGrid() {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 26),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 14,
        crossAxisSpacing: 14,
        childAspectRatio: 0.8,
      ),
      itemCount: _consultas.length,
      itemBuilder: (context, index) {
        final consulta = _consultas[index];
        return _TarjetaHistorial(
          consulta: consulta,
          onTap: () => _abrir(consulta),
        );
      },
    );
  }

  Widget _buildVacio() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: const BoxDecoration(
                color: _kSoft,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.history, size: 38, color: _kMuted),
            ),
            const SizedBox(height: 16),
            const Text(
              'Aún no has consultado vehículos',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: _kInk,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Busca un vehículo por su placa y aparecerá aquí.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13.5, color: _kMuted, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tarjeta de la cuadrícula: imagen del auto, placa, modelo y estado.
class _TarjetaHistorial extends StatelessWidget {
  final ConsultaVehiculo consulta;
  final VoidCallback onTap;

  const _TarjetaHistorial({required this.consulta, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final v = consulta.vehiculo;
    final String? ruta = imagenVehiculo(v);
    final bool debe = consulta.tieneDeudas;

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: _kLine),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Center(
                  child: ruta != null
                      ? Image.asset(ruta, fit: BoxFit.contain)
                      : Icon(
                          esMotocicleta(v)
                              ? Icons.two_wheeler
                              : Icons.directions_car,
                          size: 46,
                          color: _kLine,
                        ),
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  // Placa con estilo de matrícula.
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: _kInk,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        v.placa,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  // Estado de deudas: se encoge (con puntos suspensivos) si
                  // la tarjeta es angosta, para no desbordar la fila.
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: (debe ? _kRed : _kGreen).withValues(
                            alpha: 0.12,
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          debe ? formatBs(consulta.totalDeuda) : 'Al día',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                            color: debe ? _kRed : _kGreen,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '${v.marca} ${v.modelo}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: _kInk,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${v.anio} · ${v.tipo}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 11, color: _kMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Botón circular claro.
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
