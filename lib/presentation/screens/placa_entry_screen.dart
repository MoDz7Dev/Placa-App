import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:placa_app/config/theme/app_theme.dart';
import 'package:placa_app/data/repositories/vehiculo_repository.dart';
import 'package:placa_app/data/repositories/vehiculo_repository_mock.dart';
import 'package:placa_app/presentation/screens/car_info_screen.dart';
import 'package:placa_app/presentation/screens/sin_resultado_screen.dart';
import '../widgets/custom_action_button.dart';

class PlateEntryScreen extends StatefulWidget {
  final Color baseColor; 

  const PlateEntryScreen({super.key, required this.baseColor});

  @override
  State<PlateEntryScreen> createState() => _PlateEntryScreenState();
}

class _PlateEntryScreenState extends State<PlateEntryScreen> {
  final TextEditingController _plateController = TextEditingController();
  
  /// Fuente de datos (por ahora un mock local).
  final VehiculoRepository _repository = VehiculoRepositoryMock();

  /// `true` mientras se ejecuta la consulta.
  bool _buscando = false;

  /// Mensaje de error de validación del campo (o null).
  String? _errorTexto;

  String _selectedCriterio = 'PLACA PTA';

  final List<String> _criterios = [
    'PLACA PTA',
    'POLIZA',
    'PLACA ANTERIOR',
    'COPO',
  ];

  /// Placas de la base de datos de prueba (aparecen como atajos).
  static const List<String> _placasDemo = [
    'ABC123',
    'XYZ456',
    'JKL789',
    'NVB512',
    'TCH845',
    'RSD963',
  ];

  // Función para cambiar el texto de ayuda (hint) según el criterio
  String get _hintText {
    switch (_selectedCriterio) {
      case 'PLACA PTA':
        return 'Ej: ABC123';
      case 'POLIZA':
        return 'Ej: POL-123456';
      case 'PLACA ANTERIOR':
        return 'Ej: XYZ789';
      case 'COPO':
        return 'Ej: 12345678';
      default:
        return 'Ingresa el valor';
    }
  }

  /// Valida el valor según el criterio. Devuelve el mensaje de error o null.
  String? _validar(String texto) {
    final t = texto.trim().toUpperCase();
    if (t.isEmpty) return 'Ingresa un valor para buscar';
    final compacto = t.replaceAll(RegExp(r'[\s-]'), '');
    switch (_selectedCriterio) {
      case 'PLACA PTA':
      case 'PLACA ANTERIOR':
        final ok = RegExp(
          r'^([A-Z]{3}[0-9]{3}|[0-9]{3}[A-Z]{3}|[0-9]{4}[A-Z]{3}|[A-Z]{3}[0-9]{4})$',
        ).hasMatch(compacto);
        return ok ? null : 'Formato de placa inválido (ej. ABC123)';
      case 'POLIZA':
        final ok = RegExp(r'^[A-Z]{2,4}[\s-]?[0-9]{3,10}$').hasMatch(t);
        return ok ? null : 'Formato de póliza inválido (ej. POL-123456)';
      case 'COPO':
        final ok = RegExp(r'^[0-9]{4,12}$').hasMatch(compacto);
        return ok ? null : 'El copo debe ser numérico';
      default:
        return null;
    }
  }

  /// Ejecuta la consulta y navega a la pantalla de resultados.
  Future<void> _buscar() async {
    if (_buscando) return;

    final texto = _plateController.text.trim();
    final error = _validar(texto);
    if (error != null) {
      setState(() => _errorTexto = error);
      return;
    }
    setState(() => _errorTexto = null);

    FocusScope.of(context).unfocus();
    setState(() => _buscando = true);

    final consulta = await _repository.consultarPorPlaca(texto);

    if (!mounted) return;
    setState(() => _buscando = false);

    if (consulta == null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => SinResultadoScreen(
            placa: texto.toUpperCase(),
            baseColor: widget.baseColor,
          ),
        ),
      );
      return;
    }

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

  @override
  void dispose() {
    _plateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Calculamos el espacio que ocupa el teclado para que no tape el campo
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Scaffold(
      backgroundColor: kDarkBackground,
      body: SafeArea(
          child: Column(
            children: [
              // --- AppBar personalizada ---
              Padding(
                padding: const EdgeInsets.only(top: 20, left: 10),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Expanded(
                      child: Text(
                        'Buscar por información',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // --- Formulario ---
              Expanded(
                child: SingleChildScrollView(
                  // Esto ayuda a que al hacer scroll se cierre el teclado
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  // Agregamos el bottomInset para que el teclado no tape el campo
                  padding: EdgeInsets.only(
                    left: 35, 
                    right: 35, 
                    top: 20, 
                    bottom: bottomInset + 20, 
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Busca un vehículo\ningresando su placa',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 40),

                      // Dropdown de Criterio
                      const Text(
                        'Criterio',
                        style: TextStyle(color: Colors.white70, fontSize: 16),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2A2D33),
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(color: Colors.white24),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _selectedCriterio,
                            dropdownColor: const Color(0xFF2A2D33),
                            icon: const Icon(Icons.keyboard_arrow_down, color: Colors.white70),
                            isExpanded: true,
                            // Limitamos la altura del menú para que no se salga de la pantalla
                            menuMaxHeight: 250, 
                            style: const TextStyle(color: Colors.white, fontSize: 16),
                            items: _criterios.map((String value) {
                              return DropdownMenuItem<String>(
                                value: value,
                                child: Text(value),
                              );
                            }).toList(),
                            onChanged: (newValue) {
                              setState(() {
                                _selectedCriterio = newValue!;
                                // Limpiamos el campo cuando cambian el criterio
                                _plateController.clear();
                              });
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 25),

                      // Campo de texto DINÁMICO
                      Text(
                        _selectedCriterio, // <--- CAMBIA DINÁMICAMENTE
                        style: const TextStyle(color: Colors.white70, fontSize: 16),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _plateController,
                        textCapitalization: TextCapitalization.characters,
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                              RegExp(r'[A-Za-z0-9\s-]')),
                          LengthLimitingTextInputFormatter(12),
                        ],
                        onChanged: (_) {
                          if (_errorTexto != null) {
                            setState(() => _errorTexto = null);
                          }
                        },
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            letterSpacing: 2),
                        decoration: InputDecoration(
                          hintText: _hintText,
                          hintStyle: const TextStyle(color: Colors.white30),
                          errorText: _errorTexto,
                          filled: true,
                          fillColor: const Color(0xFF2A2D33),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 18),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: BorderSide.none,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide:
                                BorderSide(color: widget.baseColor, width: 2),
                          ),
                        ),
                      ),
                      // Atajos con las placas cargadas en la BD de prueba.
                      if (_selectedCriterio == 'PLACA PTA') ...[
                        const SizedBox(height: 22),
                        const Text(
                          'Placas de prueba',
                          style:
                              TextStyle(color: Colors.white54, fontSize: 13),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final placa in _placasDemo)
                              ActionChip(
                                label: Text(placa),
                                labelStyle: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 1,
                                ),
                                backgroundColor: const Color(0xFF2A2D33),
                                side: BorderSide(
                                  color: Colors.white.withValues(alpha: 0.18),
                                ),
                                onPressed: () {
                                  setState(() {
                                    _plateController.text = placa;
                                    _errorTexto = null;
                                  });
                                },
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              // --- Botón de Buscar ---
              if (_buscando)
                const Padding(
                  padding: EdgeInsets.only(bottom: 45),
                  child: Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  ),
                )
              else
                CustomActionButton(
                  color: widget.baseColor,
                  text: 'Buscar',
                  icon: Icons.search,
                  onPressed: _buscar,
                ),
            ],
          ),
        ),
    );
  }
}