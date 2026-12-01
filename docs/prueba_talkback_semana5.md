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

## Segunda ronda: pruebas pendientes (30 de noviembre de 2026)

- **Dispositivo:** emulador Pixel 8, Android 16 (API 36.1, imagen con Google Play), **RAM 4096 MB**, arranque en frío, navegación con 3 botones. Sistema en español (España).
- **App:** rama `semana5/implementacion-accesible` (commit `b5766bf`), compilación **de perfil** (`flutter build apk --profile`). `flutter test`: 113 tests OK.
- **Voz:** instalada la voz española de Google TTS. Ahora TalkBack habla en español: el registro del sistema dice `TTS dispatch: es-es-x-eee-lstm-embedded` (en la primera ronda salía la voz inglesa). Queda resuelta la limitación anterior.
- **Cómo se registró lo que dice TalkBack:** con «Mostrar salida de voz» activado. Se hicieron capturas en ráfaga tras cada gesto y, en el caso de P2, una grabación de pantalla (`screenrecord`) de la que se sacaron 6 fotogramas por segundo. Las tiras `*_voz.jpg` muestran los fragmentos en el orden en que se dijeron.

### 1. Letra al 200 % (Tamaño de texto al máximo, `font_scale` 2.0)

| Comprobación | Resultado | Evidencia |
|---|---|---|
| P2: «Nombre del viaje», «Tu nombre» y «Otra persona» enteras, sin «…»; «Obligatorio.» debajo | Sí, también con la etiqueta flotante (campo con texto) | `s5_P2_nuevo_viaje_200.png`, `s5_P2_relleno_200.png` |
| P4: «Importe», «Concepto», «Pagó» y «Se reparte entre» enteras; «Obligatorio. En euros…» y «Opcional.» debajo | Sí | `s5_P4_nuevo_gasto_200.png`, `s5_P4_reparto_200.png` |
| «€» sin saltar de línea | Sí en P3, P4, P6 y P7: «12,50 €», «308,64 €», «(12,50 €)». Cuando la línea no cabe, el salto va después del «€», nunca entre la cifra y el «€» | `s5_P3_otras_deudas_200.png`, `s5_P4_reparto_200.png`, `s5_P4_teclado_abierto_200.png`, `s5_P7_marcar_pagada_200.png` |
| Error del importe al 200 % | Se ve entero, sin cortes | `s5_P4_error_importe_200.png` |
| Error de P2 al 200 % | Se ve entero con el teclado cerrado. **Con el teclado abierto queda medio tapado** (ver hallazgo 7) | `s5_P2_error_otra_persona_200.png`, `s5_P2_error_aviso_200.png`, `s5_hallazgo_P2_error_tapado_teclado_200.png` |

Se rehicieron `s5_P4_error_importe_200.png`, `s5_P4_nuevo_gasto_200.png`, `s5_P4_teclado_abierto_200.png` y `s5_P7_marcar_pagada_200.png`. Las de P2 son nuevas.

### 2. R3 sin TalkBack: «Deshacer» durante 5 s

Se marcó como pagada «Luis debe 78,50 € a Ana» y se hicieron capturas con la hora:

| Tiempo desde la pulsación | «Deshacer» |
|---|---|
| 1,7 s | Visible |
| 3,6 s | Visible |
| 5,3 s | Ya no está; el aviso sigue, con «Cerrar» |

Resultado: correcto. Evidencia: `s5_R3_sin_talkback_t1.7s.png`, `…t3.6s.png`, `…t5.3s.png`.

### 3. Con TalkBack y voz española

| Prueba | Lo que dice TalkBack | ¿Correcto? | Evidencia |
|---|---|---|---|
| R3 con TalkBack: «Deshacer» no desaparece | Al confirmar: «Marcada como pagada. Debes 12,50 euros a Ana». A los **más de 30 s**, «Deshacer» sigue: «Deshacer: la deuda «Debes 12,50 euros a Ana» vuelve a estar pendiente» | Sí | `tb15_R3_anuncio_marcada_pagada.png`, `tb12_R3_deshacer_sigue_30s.png` |
| R1: Importe | «Importe», «Cuadro de edición.», «Toca dos veces para editar texto»; después, «Obligatorio. En euros. Puedes usar coma o punto: 12,50». Al editar, «Mostrando Teclado numérico» | Sí | — |
| R1: Pagó | «Pagó: Lucía (tú)», «Botón», «Toca dos veces para cambiar quién pagó» | Sí | `tb16_R1_pago.png` |
| R1: Se reparte entre | «Se reparte entre: Todos (4 personas)», «Botón»; después, «A partes iguales: 12,00 € cada uno» | Sí | `tb17_R1_se_reparte_entre.png`, `tb27_R1_a_partes_iguales_voz.jpg` |
| R1: Guardar gasto | «Guardar gasto», «Botón», «Toca dos veces para activar» | Sí | `tb18_R1_guardar_gasto.png` |
| R1: anuncio | «Gasto guardado. Gasto, 48,00 euros, pagó Lucía» | Sí | `tb19_R1_gasto_guardado.png`, `tb19_R1_gasto_guardado_voz.jpg` |
| Importe erróneo (abc) | «No se ha guardado el gasto. Corrige el importe y vuelve a pulsar «Guardar gasto».» y después «El importe no es válido. Escribe solo números, por ejemplo 12,50.» | Sí | `tb22_P4_error_importe.png`, `tb22_P4_error_importe_voz.jpg` |
| Nuevo viaje sin personas → «Crear viaje» (1.ª pulsación) | «No se ha creado el viaje. Revisa los campos marcados y vuelve a pulsar «Crear viaje».» → «Editando. Cuadro de edición.» → «Otra persona,» → «Añade al menos a otra persona del grupo.» (a los 10,8 s de la pulsación) | Sí | `tb23_P2_crear_viaje_sin_personas_voz.jpg`, `tb24_P2_campo_otra_persona_error.png` |
| «Cerrar» del aviso «Marcada como pagada» | «Cerrar el aviso «Marcada como pagada»», «Botón». Al activarlo, el aviso desaparece; el foco pasa a «Viajes» | Sí (foco: ver problema 3) | `tb13_cerrar_aviso_foco.png`, `tb14_aviso_cerrado.png` |
| «Cerrar» del aviso «Gasto guardado» | «Cerrar el aviso «Gasto guardado»», «Botón». Al activarlo, el aviso desaparece; el foco pasa a «Viajes» | Sí (foco: ver problema 3) | `tb20_cerrar_gasto_guardado.png`, `tb21_gasto_guardado_cerrado.png` |

### Hallazgos nuevos (sin corregir todavía)

| N.º | Problema | Severidad | Evidencia |
|---|---|---|---|
| 7 | P2 al 200 % con el teclado abierto: tras «Crear viaje», el foco va a «Otra persona» y el error «Añade al menos a otra persona del grupo» queda **medio tapado por la barra fija de «Crear viaje»**. Se ve entero al cerrar el teclado. Es el mismo tipo de problema que el n.º 5: la pantalla desplaza el campo, pero no su texto de error. | Media (WCAG 1.4.10 / 3.3.1) | `s5_hallazgo_P2_error_tapado_teclado_200.png` |
| 8 | P2, **segunda pulsación** de «Crear viaje» con el mismo error: TalkBack **no dice nada**. El aviso ya estaba en pantalla con el mismo texto (la región viva no cambia), el campo ya tenía el foco y el foco de TalkBack se queda en «Crear viaje». Quien no ve no sabe que no ha pasado nada. | Media (WCAG 4.1.3) | `tb25_P2_segunda_pulsacion_sin_voz.png`, `tb25_P2_segunda_pulsacion_sin_voz_voz.jpg` |
| 9 | Al cambiar de ventana, TalkBack dice «Ventana fair_share»: lee el `android:label="fair_share"` de `AndroidManifest.xml` (la app usa «Fair Share» como `title`). | Baja | `tb26_ventana_fair_share_voz.jpg` |
| 10 | «A partes iguales: 12,00 € cada uno» usa el símbolo «€» en el texto que se lee, mientras que el resto de la app dice «euros» (`mensajeHablado`). La voz española lo pronuncia, pero es incoherente con el resto. | Baja | `tb27_R1_a_partes_iguales_voz.jpg` |

El problema 3 (el foco salta a «Viajes» cuando desaparece el elemento que lo tenía) también ocurre al pulsar «Cerrar» en los avisos.
