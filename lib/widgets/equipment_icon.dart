import 'package:material_ui/material_ui.dart';

class EquipmentIcon extends StatelessWidget {
  const EquipmentIcon({super.key, required this.categoria, this.size = 48});

  final String categoria;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final icon = switch (categoria) {
      'Laptop' => Icons.laptop_outlined,
      'Computadora' => Icons.desktop_windows_outlined,
      'Proyector' => Icons.videocam_outlined,
      'Herramienta' => Icons.handyman_outlined,
      'Instrumento' => Icons.science_outlined,
      _ => Icons.devices_other_outlined,
    };

    return Container(
      height: size,
      width: size,
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      alignment: Alignment.center,
      child: Icon(icon, size: size * 0.55, color: colors.onPrimaryContainer),
    );
  }
}
