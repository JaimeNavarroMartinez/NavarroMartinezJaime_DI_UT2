# Lista controlada por voz (Actividad 1 · UT2)

App en Flutter con una lista de elementos que se maneja con la voz o con botones. Pulsas el micrófono, dices una orden (añadir, borrar, leer o ayuda) y la app la ejecuta y te contesta en voz alta.

Paquetes: `speech_to_text` y `flutter_tts`. La lógica de las órdenes está en `lib/comandos.dart` y tiene 8 pruebas en `test/comandos_test.dart`. Con `flutter test` pasan todas.

## Capturas

| Con botones | Escuchando |
|---|---|
| ![Lista con dos elementos](capturas/lista_voz_botones.png) | ![Micrófono escuchando](capturas/lista_voz_escuchando.png) |

Las capturas son del emulador Pixel 7a (Android 17). En la primera he usado los botones: tres veces Añadir, una Borrar y una Leer, y la app ha dicho en voz alta cada respuesta. En la segunda se ve el micrófono en rojo y el texto «Escuchando...» mientras espera la orden.

## Reflexión

### 1. ¿El reconocimiento funciona en el dispositivo o en un servidor?

`speech_to_text` no reconoce la voz por sí mismo, usa el servicio de reconocimiento de Android. En el emulador he mirado con adb cuál es y el servicio por defecto es el de Google (`com.google.android.tts`). Además está instalado Android System Intelligence (`com.google.android.as`), que es el que hace el reconocimiento en el propio móvil. O sea, el sistema puede reconocer sin conexión si tiene descargado el paquete de español. Si no lo tiene, manda el audio a los servidores de Google.

Después lo he probado en una tablet Samsung Galaxy Tab S6. Con conexión funcionan todas las órdenes, también dentro de una frase como «por favor añade uno». Luego he puesto el modo avión y ha seguido reconociendo «añade» igual que con conexión, así que en esta tablet el reconocimiento se hace en el propio dispositivo. En el ordenador de clase no lo pude probar hablando porque no tiene micrófono.

- **Privacidad:** si va al servidor, mi voz sale del móvil y la procesa Google. En el dispositivo no sale de él.
- **Coste:** a mí no me cuesta nada en ninguno de los dos casos, pero en servidor gasta datos móviles.
- **Latencia:** en servidor depende de la conexión, y con mala cobertura tarda o falla. En el dispositivo la respuesta es casi inmediata.
- **Plataforma:** depende de lo que traiga cada móvil. En Android cambia según el fabricante y la versión, en iOS lo hace Apple, y en el emulador usa el micrófono del PC. O sea, no controlo del todo dónde se procesa.

### 2. Situaciones en las que no se puede usar la voz

La primera es un sitio con mucho ruido o donde no se puede hablar, por ejemplo en clase o en la biblioteca. Para eso la app tiene los botones Añadir, Borrar y Leer, que hacen lo mismo que las órdenes de voz. Me ha pasado en la práctica: en el PC de clase no hay micrófono y he probado la app entera con los botones.

La segunda es cuando el usuario no ha dado permiso de micrófono o el móvil no tiene servicio de voz. En ese caso el micrófono sale deshabilitado con un texto que explica el motivo, y la app se sigue usando con los botones. Además, si dice algo que no entiende, sale un SnackBar con lo que ha oído y le indica que diga «ayuda».

## Ampliación

He añadido un `DropdownMenu` con los idiomas que devuelve `locales()` (en la captura sale «Spanish (Spain)»). Al elegir uno cambia el idioma del reconocimiento y también el de la voz que responde. Eso sí, las órdenes siguen estando en español.
