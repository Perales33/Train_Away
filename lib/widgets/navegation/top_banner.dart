import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:train_away/navigation/reserva_reinicio.dart';

// Widget que muestra la barra superior común de la aplicación.
class AppBanner extends StatelessWidget implements PreferredSizeWidget {
  const AppBanner({
    this.onLogoTap, 
    required this.currentPath,
    super.key
  });

  // Acción opcional al pulsar el título
  final VoidCallback? onLogoTap;

  final String currentPath;

  // Altura que la barra ocupa dentro de la estructura de la pantalla.
  @override
  Size get preferredSize => const Size.fromHeight(70);

  // Construye la barra con el título, la acción de navegación y el menú.
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return AppBar(
      toolbarHeight: 70,
      backgroundColor: colors.surface,
      surfaceTintColor: colors.surface,
      elevation: 0,
      automaticallyImplyLeading: false,
      leading: context.canPop()
          ? IconButton(
              icon: Icon(Icons.arrow_back),
              onPressed: () {
                if (context.canPop()) context.pop();
              },
            )
          : null,

      // Logo de la aplicación que permite reiniciar los valores de la reserva y vuelve al formulario inicial
      title: GestureDetector(
        onTap: onLogoTap ?? () => reiniciarReserva(context),
        child: Text(
          'Train Away',
          style: TextStyle(
            color: colors.inversePrimary,
            fontSize: 32,
            fontFamily: 'Corinthia',
            fontStyle: FontStyle.italic,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      // Acciones del menú, que permite acceder al menú de ajustes.
      actions: [
        IconButton(
          icon: Icon(Icons.menu, size: 34, color: colors.onSurface),
          onPressed: () {
            // Navega a los ajustes, pero guardando de forma persistente el lugar de procedencia para volver a él al cerrar los ajustes.
            // Mediante el parámetro 'place' se pasa la ruta actual codificada para que pueda ser decodificada al volver.
            context.push('/ajustes?place=${Uri.encodeComponent(currentPath)}');
          } 
        ),
      ],

      shape: Border(bottom: BorderSide(color: colors.outline, width: 1.5)),
    );
  }
}
