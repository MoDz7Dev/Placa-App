import 'package:flutter/material.dart';
import 'package:placa_app/config/theme/app_theme.dart';
import 'package:placa_app/data/models/consulta_vehiculo.dart';
import 'package:placa_app/data/repositories/vehiculo_repository.dart';
import 'package:placa_app/data/repositories/vehiculo_repository_mock.dart';
import 'package:placa_app/presentation/screens/car_info_screen.dart';
import '../widgets/custom_action_button.dart';

/// Pantalla para registrar un vehículo + conductor localmente.
/// Al guardar, se "sube" a la base de datos (persistencia local).
class RegistroScreen extends StatefulWidget {
  final Color baseColor;
  const RegistroScreen({super.key, required this.baseColor});

  @override
  State<RegistroScreen> createState() => _RegistroScreenState();
}

class _RegistroScreenState extends State<RegistroScreen> {
  final _formKey = GlobalKey<FormState>();
  final VehiculoRepository _repository = VehiculoRepositoryMock();

  final _placa = TextEditingController();
  final _marca = TextEditingController();
  final _modelo = TextEditingController();
  final _anio = TextEditingController();
  final _color = TextEditingController();
  final _nombre = TextEditingController();
  final _ci = TextEditingController();
  final _telefono = TextEditingController();
  final _brevete = TextEditingController();

  String _tipo = 'Automóvil';
  String _categoria = 'Particular';
  DateTime _vencimiento = DateTime.now().add(const Duration(days: 365));
  bool _guardando = false;

  static const List<String> _tipos = [
    'Automóvil',
    'Camioneta',
    'Motocicleta',
    'Vagoneta',
    'Otro',
  ];
  static const List<String> _categorias = ['Particular', 'Profesional'];

  @override
  void dispose() {
    for (final c in [
      _placa,
      _marca,
      _modelo,
      _anio,
      _color,
      _nombre,
      _ci,
      _telefono,
      _brevete,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _elegirFecha() async {
    final fecha = await showDatePicker(
      context: context,
      initialDate: _vencimiento,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
    );
    if (fecha != null) setState(() => _vencimiento = fecha);
  }

  Future<void> _guardar() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _guardando = true);

    final consulta = ConsultaVehiculo(
      vehiculo: Vehiculo(
        placa: _placa.text.trim().toUpperCase(),
        marca: _marca.text.trim(),
        modelo: _modelo.text.trim(),
        anio: int.parse(_anio.text.trim()),
        color: _color.text.trim(),
        tipo: _tipo,
      ),
      conductor: Conductor(
        nombreCompleto: _nombre.text.trim(),
        ci: _ci.text.trim(),
        telefono:
            _telefono.text.trim().isNotEmpty ? _telefono.text.trim() : null,
        brevete: Brevete(
          numero: _brevete.text.trim().toUpperCase(),
          categoria: _categoria,
          vencimiento: _vencimiento,
        ),
      ),
      // El registrante queda como propietario del vehículo.
      propietario: Propietario(
        nombreCompleto: _nombre.text.trim(),
        ci: _ci.text.trim(),
        telefono:
            _telefono.text.trim().isNotEmpty ? _telefono.text.trim() : null,
      ),
    );

    final ok = await _repository.registrarVehiculo(consulta);
    if (!mounted) return;
    setState(() => _guardando = false);

    if (!ok) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Vehículo registrado correctamente')),
    );
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CarInfoScreen(
          consulta: consulta,
          baseColor: widget.baseColor,
        ),
      ),
    );
  }
InputDecoration _dec(String hint) => InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white30),
        filled: true,
        fillColor: const Color(0xFF2A2D33),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: widget.baseColor, width: 2),
        ),
      );

  Widget _campo(
    TextEditingController c,
    String label,
    String hint, {
    String? Function(String?)? val,
    TextInputType? kb,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(color: Colors.white70, fontSize: 15)),
        const SizedBox(height: 8),
        TextFormField(
          controller: c,
          keyboardType: kb,
          textCapitalization: TextCapitalization.characters,
          style: const TextStyle(
              color: Colors.white, fontSize: 16, letterSpacing: 1),
          validator: val,
          decoration: _dec(hint),
        ),
      ],
    );
  }

  String? _requerido(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Campo requerido' : null;

  String? _valAnio(String? v) {
    if (v == null || v.trim().isEmpty) return 'Campo requerido';
    final n = int.tryParse(v.trim());
    if (n == null || n < 1900 || n > 2100) return 'Año inválido';
    return null;
  }
@override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kDarkBackground,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 8, left: 6, right: 16),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new,
                        color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Text(
                    'Registrar vehículo',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(28, 8, 28, 16),
                  children: [
                    const Text('Datos del vehículo',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    _campo(_placa, 'Placa', 'Ej: ABC123', val: _requerido),
                    const SizedBox(height: 16),
                    _campo(_marca, 'Marca', 'Ej: Toyota', val: _requerido),
                    const SizedBox(height: 16),
                    _campo(_modelo, 'Modelo', 'Ej: Corolla',
                        val: _requerido),
                    const SizedBox(height: 16),
                    _campo(_anio, 'Año', 'Ej: 2020',
                        val: _valAnio, kb: TextInputType.number),
                    const SizedBox(height: 16),
                    _campo(_color, 'Color', 'Ej: Blanco', val: _requerido),
                    const SizedBox(height: 16),
                    const Text('Tipo',
                        style:
                            TextStyle(color: Colors.white70, fontSize: 15)),
                    const SizedBox(height: 8),
                    DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _tipo,
                        isExpanded: true,
                        dropdownColor: const Color(0xFF2A2D33),
                        style: const TextStyle(
                            color: Colors.white, fontSize: 16),
                        items: _tipos
                            .map((t) => DropdownMenuItem(
                                value: t, child: Text(t)))
                            .toList(),
                        onChanged: (v) => setState(() => _tipo = v!),
                      ),
                    ),
const SizedBox(height: 24),
                    const Text('Datos del conductor',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    _campo(_nombre, 'Nombre completo', 'Ej: Juan Pérez',
                        val: _requerido),
                    const SizedBox(height: 16),
                    _campo(_ci, 'Carnet (CI)', 'Ej: 1234567 SC',
                        val: _requerido),
                    const SizedBox(height: 16),
                    _campo(_telefono, 'Teléfono (opcional)',
                        'Ej: +591 700-12345'),
                    const SizedBox(height: 16),
                    _campo(_brevete, 'N° de brevete', 'Ej: SC-123456',
                        val: _requerido),
                    const SizedBox(height: 16),
                    const Text('Categoría',
                        style:
                            TextStyle(color: Colors.white70, fontSize: 15)),
                    const SizedBox(height: 8),
                    DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _categoria,
                        isExpanded: true,
                        dropdownColor: const Color(0xFF2A2D33),
                        style: const TextStyle(
                            color: Colors.white, fontSize: 16),
                        items: _categorias
                            .map((c) => DropdownMenuItem(
                                value: c, child: Text(c)))
                            .toList(),
                        onChanged: (v) => setState(() => _categoria = v!),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        const Text('Vencimiento brevete',
                            style: TextStyle(
                                color: Colors.white70, fontSize: 15)),
                        const Spacer(),
                        TextButton.icon(
                          onPressed: _elegirFecha,
                          icon: const Icon(Icons.event, color: Colors.white),
                          label: Text(
                            '${_vencimiento.day.toString().padLeft(2, '0')}/${_vencimiento.month.toString().padLeft(2, '0')}/${_vencimiento.year}',
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (_guardando)
              const Padding(
                padding: EdgeInsets.only(bottom: 35),
                child: Center(
                    child: CircularProgressIndicator(color: Colors.white)),
              )
            else
              CustomActionButton(
                color: widget.baseColor,
                text: 'Guardar registro',
                icon: Icons.cloud_upload,
                onPressed: _guardar,
              ),
          ],
        ),
      ),
    );
  }
}