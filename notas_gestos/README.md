# Agitar para deshacer (Actividad 2 · UT2)

App de notas en Flutter. Las notas se borran deslizándolas o con el botón de la papelera, y la última nota borrada se recupera con el botón «Deshacer» del SnackBar o agitando el móvil.

Paquete: `sensors_plus`. La detección de la sacudida está en `lib/detector_agitado.dart` y tiene 5 pruebas en `test/detector_agitado_test.dart`. Con `flutter test` pasan todas.

## Capturas

| Agitar activado | Agitar desactivado |
|---|---|
| ![Nota recuperada al agitar](capturas/notas_agitar-30.png) | ![Con el interruptor apagado no se recupera](capturas/notas_desactivado-30.png) |

Las he hecho en el emulador Pixel 7a. He borrado «Entregar tarea UT2» y he simulado una sacudida de 30 m/s² en el eje x con `adb emu sensor set acceleration`. Con el interruptor encendido la nota vuelve a su sitio (en medio, no al final) y sale «Nota recuperada al agitar». Con el interruptor apagado la misma sacudida no hace nada, y la nota solo vuelve al pulsar «Deshacer».

## Reflexión

### 1. Umbral elegido

En el emulador he comprobado que una sacudida de 30 m/s² se detecta y que, gracias a la pausa de 1 segundo, el gesto cuenta una sola vez aunque haya varias lecturas fuertes seguidas. Las pruebas unitarias también lo cubren: 15 m/s² justos no cuentan y 17 sí.

Después lo he probado en una tablet Samsung Galaxy Tab S6, caminando con ella en la mano. Con 10 la nota borrada se recuperaba sola solo con andar, sin agitar, así que daba falsos positivos. Con 25 costaba mucho que saltara y había que agitar la tablet muy fuerte. Con 15 no saltaba al caminar y con una sacudida normal sí lo detectaba, por eso me quedo con 15.

### 2. ¿Por qué `userAccelerometerEventStream` y no `accelerometerEventStream`?

`accelerometerEventStream` incluye la gravedad. En el emulador, con el móvil quieto, el acelerómetro marca 0, 9,78 y 0,81 m/s² (x, y, z), o sea unos 9,8 m/s² solo por estar de pie. `userAccelerometerEventStream` usa el sensor de aceleración lineal, que quita la gravedad, y en reposo marca 0, 0, 0 (lo he visto con `adb shell dumpsys sensorservice`). Con el primero, un umbral de 10 detectaría una sacudida con el móvil en reposo.

### 3. Condiciones de WCAG 2.5.4 que cumple la app

El criterio 2.5.4 (Activación mediante movimiento) pide que lo que se hace moviendo el dispositivo también se pueda hacer con la interfaz, y que el movimiento se pueda desactivar para no lanzarlo sin querer.

- **Alternativa con la interfaz:** recuperar una nota agitando el móvil también se puede hacer con el botón «Deshacer» del SnackBar. Lo he probado con el gesto desactivado y la nota vuelve igual.
- **Se puede desactivar:** el interruptor «Agitar para deshacer» apaga el gesto y el icono de la AppBar cambia. Cuando está apagado, la app cancela la suscripción y deja de leer el acelerómetro, así que no se puede activar por accidente (segunda captura).
