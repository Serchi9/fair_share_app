# Primera prueba con TalkBack (semana 5)

- **Fecha:** 25 de noviembre de 2026.
- **Dispositivo:** emulador de Android Studio, Pixel 8, Android 16 (API 36), imagen con Google Play. TalkBack 16.0, sistema en español (España).
- **App:** rama `semana5/implementacion-accesible`, compilación de depuración.
- **Recorrido probado:** R3 · Liquidar una deuda, con el viaje de ejemplo «Escapada a Lisboa» (Lucía, tú, debe 12,50 € a Ana).

## Cómo se hizo

- **Gestos:** TalkBack se manejó con gestos táctiles enviados a la pantalla táctil virtual del emulador por su consola (`event mouse`). Es la misma vía que usa un dedo o el ratón sobre la ventana del emulador: deslizar a la derecha o a la izquierda para pasar de elemento, deslizar hacia abajo o hacia arriba para moverse con el control de lectura y doble toque para activar.
- **Por qué no con adb:** los gestos inyectados con `adb shell input` no los reconoce TalkBack.
- **Qué dice TalkBack:** se activó la opción de TalkBack «Mostrar salida de voz» (Ajustes de TalkBack > Ajustes avanzados > Ajustes para desarrolladores). Muestra en pantalla el texto que pronuncia, y se capturó en cada paso junto con el marco verde del foco.
- **Limitación:** el emulador no tenía descargada la voz española de Google TTS. TalkBack enviaba el texto en español a la voz inglesa de respaldo (registro del sistema: `TTS dispatch: en-us-x-iog-lstm-embedded`). Por eso se evalúa el texto que TalkBack manda leer, no la pronunciación. En un móvil con la voz en español instalada se leería en español.
- **Pendiente:** queda para la auditoría de la semana 6 la prueba con una persona usuaria de TalkBack, en un móvil real y escuchando la voz.

## Secuencia registrada

| Paso | Gesto | Lo que dice TalkBack | ¿Correcto? |
|---|---|---|---|
| 1 | Se activa TalkBack en P3 | «Viajes», «Botón», «Toca dos veces para activar» | Sí |
| 2 | Deslizar → | «Escapada a Lisboa» | Sí (sin «Encabezado»: ver problema 1) |
| 3 | Deslizar → | «4 personas: Lucía (tú), Ana, Luis y Marta» | Sí |
| 4 | Deslizar → | «EN TOTAL» | Sí |
| 5 | Deslizar → | «En total debes 12,50 euros» | Sí: frase completa, sin leer la flecha |
| 6 | Deslizar → | «En total te deben 0,00 euros» | Sí |
| 7 | Deslizar → | «Qué tienes que pagar» | Sí |
| 8 | Deslizar → | «Debes 12,50 euros a Ana» | Sí |
| 9 | Deslizar → | «Marcar pagada: Debes 12,50 euros a Ana», «Botón», «Toca dos veces para activar» | Sí: el botón dice qué deuda es |
| 10 | Doble toque | Se abre P7: «Marcar como pagada» (nombre de la pantalla); foco en «Atrás», «Botón» | Sí |
| 11 | Deslizar → (×5) | «Marcar como pagada», «Encabezado» · «Escapada a Lisboa» · «Debes 12,50 euros a Ana» · «La app no hace pagos: solo apunta que esta deuda ya está pagada. Podrás deshacerlo.» · «Marcar como pagada: Debes 12,50 euros a Ana», «Botón» | Sí |
| 12 | Doble toque | Vuelve a P3. Antes de corregir: solo «Escapada a Lisboa» y foco en «Viajes»; **no anunciaba la confirmación** (problema 2). Después de corregir: «Marcada como pagada. Debes 12,50 euros a Ana» y «Escapada a Lisboa» | Sí, tras corregir |
| 13 | Esperar más de 20 s | «Deshacer» sigue en pantalla con TalkBack activo | Sí (H6, WCAG 2.2.1) |
| 14 | Deslizar ← hasta «Deshacer» | «Deshacer: la deuda «Debes 12,50 euros a Ana» vuelve a estar pendiente», «Botón» | Sí |
| 15 | Doble toque | «Se ha deshecho el cambio. La deuda vuelve a estar pendiente.» El balance vuelve a «Debes 12,50 €». Foco en «Viajes» | Sí (ver problema 3) |

También se probó la navegación por encabezados (control de lectura «Encabezados» y deslizar hacia abajo o hacia arriba).

## Problemas encontrados y correcciones

| N.º | Problema | Severidad | Causa | Corrección | Evidencia |
|---|---|---|---|---|---|
| 1 | Con el control «Encabezados», P3 solo tenía 1 encabezado de 5: TalkBack decía «Este es el primer encabezado» y «Este es el último encabezado» en «Qué tienes que pagar». Tampoco decía «Encabezado» en los títulos. | Alta (RNF-A05; quien usa lector de pantalla salta por encabezados) | En Flutter 3.50, el puente de Android solo marca un nodo como encabezado si tiene nivel: `setHeading(node.headingLevel > 0)`. Con `Semantics(header: true)` a secas, Android no lo recibe. | `headingLevel: 1` en el título de cada pantalla, `2` en las secciones y `3` en «EN TOTAL». | Ahora recorre los 5 encabezados y dice «Encabezado». Test «Todos los encabezados de P3 tienen nivel»; falla sin la corrección (nivel 0). Capturas tb03 (antes) y tb04 y tb05 (después). |
| 2 | Al volver de P7 no se anunciaba «Marcada como pagada». Si la persona había bajado hasta la deuda, el aviso quedaba por encima del borde de la pantalla: no se veía y TalkBack no lo leía. | Alta (RNF-A08, B10, B11) | Android solo anuncia las regiones vivas (`liveRegion`) que están en pantalla. En Android, Flutter no permite anuncios directos: `SemanticsService` está desaprobado y Android desaprobó `announceForAccessibility`. | Nuevo componente `HuecoAviso`: cada vez que aparece un aviso, desplaza la pantalla hasta él. Se usa en P3 y P6. | TalkBack anuncia «Marcada como pagada. Debes 12,50 euros a Ana». Test «Tras bajar hasta la última deuda, el aviso queda a la vista» al 100 % y al 200 %; sin la corrección, el aviso quedaba a −372 px y a −1925 px. Capturas tb08 (antes) y tb09 (después). |
| 3 | Tras «Deshacer», el botón desaparece y el foco de TalkBack salta a «Viajes», arriba del todo. | Baja | El elemento que tenía el foco ya no existe. El aviso nuevo sí se anuncia. | Sin cambio por ahora: el cambio se anuncia y no se pierde información. Se revisará en la auditoría de la semana 6. | Captura tb11. |
| 4 | En P4, el símbolo «€» del importe era un nodo suelto en el árbol de accesibilidad de Android. TalkBack se pararía en él. | Media (ruido; RNF-A05) | El `suffixText` del campo genera un nodo aparte en Android. No ocurre en el árbol de los tests de Flutter, por eso se comprobó en el emulador. | El «€» se excluye de la semántica (`ExcludeSemantics`) y la ayuda dice «En euros. Puedes usar coma o punto: 12,50». | Volcado de uiautomator antes (nodo «€» en [956,867][985,935]) y después (sin ese nodo). Test «P4: la ayuda del importe dice «en euros»». |

## Problemas encontrados en el emulador sin TalkBack (también corregidos)

| N.º | Problema | Corrección | Evidencia |
|---|---|---|---|
| 5 | Al volver de P5, el teclado se reabría y tapaba «Guardar gasto», que está fijo abajo. | La barra inferior sube por encima del teclado (`viewInsets`). | Capturas `s5_hallazgo_teclado_tapa_guardar_antes.png` y `s5_P4_teclado_abierto_*.png`. Test «Con el teclado abierto, «Guardar gasto» queda por encima de él»; falla sin la corrección. |
| 6 | P1, la pantalla de inicio, mostraba un «Atrás» que no hacía nada después de guardar un gasto. | Se pregunta a la ruta de la propia pantalla (`ModalRoute.canPop`) y no al `Navigator`. | Test «P1 sigue sin «Atrás» tras cambiar datos en otra pantalla»; falla sin la corrección. |
