// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get subtitle => 'Fase 0: prueba en Xiaomi';

  @override
  String get deviceTitle => '1. Este teléfono';

  @override
  String get deviceXiaomi =>
      'Es un Xiaomi. Esta prueba averigua si acepta fuentes locales.';

  @override
  String get deviceOther =>
      'Este teléfono no es Xiaomi. Puedes crear el paquete, pero no aplicarlo aquí.';

  @override
  String get deviceSystem => 'Sistema';

  @override
  String get deviceRegion => 'Región';

  @override
  String get deviceThemes => 'App Temas';

  @override
  String get notFound => 'No encontrada';

  @override
  String get fontsTabHidden =>
      'La pestaña Fuentes puede estar oculta en esta región. Algunos usuarios indican que aparece al cambiar la región a India o Indonesia. Eso también cambia la tienda, la moneda y los servicios regionales. Solo tú puedes cambiarla, en Ajustes.';

  @override
  String get fontTitle => '2. Fuente';

  @override
  String get fontVariable => 'variable';

  @override
  String get fontStatic => 'fija';

  @override
  String get fontPick => 'Elegir un archivo TTF u OTF';

  @override
  String get fontRights => 'Tengo derecho a usar esta fuente';

  @override
  String get fontNoLicense => 'Este archivo no declara una licencia.';

  @override
  String get includeLicense => 'Incluir la licencia dentro del paquete';

  @override
  String get includeLicenseHint =>
      'Si Temas no importa el paquete, prueba de nuevo sin ella.';

  @override
  String get sampleText => '¿Qué tal, Íñigo? ¡El pingüino comió piña! 0123';

  @override
  String get createTitle => '3. Paquete';

  @override
  String get createButton => 'Crear y guardar en Descargas';

  @override
  String created(String name) {
    return 'Guardado en Descargas: $name';
  }

  @override
  String get applyTitle => '4. Aplicar en Temas';

  @override
  String get beforeApply =>
      'Para volver atrás: Temas > Mi cuenta > Fuentes > Local, abre la fuente predeterminada (MiSans o Roboto) y toca Aplicar.';

  @override
  String get step1 => 'Abre Temas y entra en Mi cuenta.';

  @override
  String get step2 =>
      'Toca Temas, no Fuentes. Abajo, toca Importar desde la tarjeta SD.';

  @override
  String step3(String name) {
    return 'Abre Descargas y elige $name.';
  }

  @override
  String step4(String title) {
    return 'Vuelve a Mi cuenta y entra en Fuentes > Local. Abre $title, al final de la lista.';
  }

  @override
  String get step5 => 'Toca Aplicar y vuelve aquí.';

  @override
  String get stepsNote =>
      'Los nombres pueden variar según la versión de Temas.';

  @override
  String get openThemes => 'Abrir Temas';

  @override
  String get themesMissing => 'No se pudo abrir la app Temas en este teléfono.';

  @override
  String get checkTitle => '5. Comprobar';

  @override
  String get checkButton => 'Comprobar de nuevo';

  @override
  String get stateApplied => 'Detectada como aplicada';

  @override
  String get stateNotApplied => 'No detectada';

  @override
  String get stateReverted =>
      'La fuente se revirtió. Puedes aplicarla otra vez desde el paso 4.';

  @override
  String get stateInconclusive =>
      'Sin conclusión: el sistema ya se veía como esta fuente.';

  @override
  String get askTester => 'Ahora mira Ajustes. ¿Qué ves?';

  @override
  String get answerApplied => 'La fuente nueva';

  @override
  String get answerNotApplied => 'La fuente de siempre';

  @override
  String get answerRejected => 'Xiaomi la rechazó (402)';

  @override
  String get restartHint =>
      'Si Ajustes cambió pero no se detecta, cierra esta app por completo y ábrela de nuevo.';

  @override
  String get rejectedHelp =>
      'Los servidores de Xiaomi no autorizaron el paquete. Prueba una cosa a la vez:\n• Desactiva la VPN o el proxy y alterna entre wifi y datos móviles.\n• Cierra la sesión de Xiaomi en Temas, o iníciala si no la tenías.\n• En Temas > Ajustes > Privacidad, permite el ID del dispositivo.\n• Borra la caché de Temas, importa de nuevo y aplica.';

  @override
  String get reportTitle => '6. Reporte';

  @override
  String get reportNote =>
      'No se envía nada. Cópialo y compártelo tú. Repite la comprobación a las 24 horas y a los 7 días.';

  @override
  String get copyReport => 'Copiar reporte';

  @override
  String get copied => 'Reporte copiado';

  @override
  String get errorDamaged =>
      'El archivo está dañado o no es una fuente TTF u OTF.';

  @override
  String get errorCollection =>
      'Es una colección TTC. Primero separa sus fuentes.';

  @override
  String get errorTooLarge => 'El archivo supera los 50 MB.';

  @override
  String get errorAndroid =>
      'Guardar en Descargas requiere Android 10 o posterior.';

  @override
  String errorGeneric(String detail) {
    return 'No se pudo completar: $detail';
  }
}
