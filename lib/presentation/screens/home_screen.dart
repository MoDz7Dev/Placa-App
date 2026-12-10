import 'package:flutter/material.dart';
import 'package:placa_app/config/theme/app_theme.dart';
import 'package:placa_app/presentation/screens/botones_screen.dart';
import '../widgets/carousel_slider.dart';
import '../widgets/custom_action_button.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Onboarding centrado en lo que hace la app: consultar un vehículo por placa.
  final List<SlideData> _slides = [
    SlideData(
      image: 'assets/images/auto_suzuki.png',
      title: 'Controla el seguro de tu coche',
      subtitle:
          'Resuelve los problemas de tu auto, creando un seguro especial para ti.',
      scale: 1.4,
      color: const Color(0xFF2C5282),
      xOffset: 20.0,
      yOffset: 0.0,
      type: SlideContentType.hero,
      logo: 'assets/images/cultiva_+_blanco.png',
    ),
    SlideData(
      image: 'assets/images/auto_verde.png',
      title: 'Escanea con la cámara',
      subtitle:
          'El OCR lee la placa automáticamente. También puedes elegir una foto desde tu galería.',
      scale: 1.1,
      color: kPrimaryBlue,
      xOffset: -10.0,
    ),
    SlideData(
      image: 'assets/images/auto_blanco.png',
      title: 'Conductor, brevete y deudas',
      subtitle:
          'Revisa el estado del brevete y si el vehículo tiene deudas pendientes, todo en una sola pantalla.',
      scale: 1.0,
      color: const Color(0xFF32598A),
    ),
  ];

  int _currentIndex = 0;

  // true cuando estamos en el último slide del carrusel.
  bool get _isLastSlide => _currentIndex == _slides.length - 1;

  void _onPageChanged(int index, Color color) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Color azulado unico de toda la app.
    const Color appBlue = kPrimaryBlue;

    return Scaffold(
      backgroundColor: kDarkBackground,
      body: SafeArea(
        child: Stack(
          children: [
            // El carrusel ocupa todo el espacio disponible.
            Positioned.fill(
              child: CarouselSlider(
                slides: _slides,
                onPageChanged: _onPageChanged,
                showIndicators: false,
              ),
            ),
            // Puntitos indicadores anclados abajo.
            Positioned(
              left: 0,
              right: 0,
              bottom: 24,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  _slides.length,
                  (index) => AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    height: 8,
                    width: _currentIndex == index ? 24 : 8,
                    decoration: BoxDecoration(
                      color: _currentIndex == index ? appBlue : Colors.white38,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
            ),
            // Boton "Comenzar": aparece solo en el ultimo slide.
            Positioned(
              left: 20,
              right: 20,
              bottom: 20,
              child: AnimatedSlide(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOut,
                offset: _isLastSlide ? Offset.zero : const Offset(0, 1.2),
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 300),
                  opacity: _isLastSlide ? 1.0 : 0.0,
                  child: IgnorePointer(
                    ignoring: !_isLastSlide,
                    child: CustomActionButton(
                      color: appBlue,
                      text: 'Comenzar',
                      icon: Icons.arrow_forward_rounded,
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                OptionsScreen(baseColor: appBlue),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
