"""Calcula ratios de contraste WCAG 2.2 de la paleta de Fair Share.
Uso (desde la raiz del repo):  python tools/contraste.py
Genera docs/contrastes.csv. Si cambias un color en app_colors.dart,
cambialo tambien aqui y vuelve a ejecutar."""
import csv, os

P = {
    "superficie": "#FFFFFF", "fondo": "#F5F7FA", "primario": "#1D4F91",
    "primarioSuave": "#DCE8F8", "sobrePrimarioSuave": "#0F2F5A",
    "texto": "#1A1D21", "textoSecundario": "#454E59", "borde": "#6B7480",
    "error": "#B3261E", "errorFondo": "#FBE9E7", "exito": "#0B6B4F",
    "exitoFondo": "#E3F3EC", "deshabTexto": "#6E7681", "deshabFondo": "#E4E7EB",
    "foco": "#0B3D91", "blanco": "#FFFFFF",
}

def lin(c):
    c /= 255
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4

def lum(h):
    h = h.lstrip("#")
    r, g, b = (int(h[i:i + 2], 16) for i in (0, 2, 4))
    return 0.2126 * lin(r) + 0.7152 * lin(g) + 0.0722 * lin(b)

def ratio(a, b):
    x, y = sorted([lum(a), lum(b)], reverse=True)
    return (x + 0.05) / (y + 0.05)

T, C = ("1.4.3 texto normal", 4.5), ("1.4.11 componente/estado", 3.0)
G = ("1.4.3 texto grande", 3.0)
FILAS = [
    ("Texto principal sobre tarjetas", "texto", "superficie", T),
    ("Texto principal sobre fondo", "texto", "fondo", T),
    ("Texto secundario sobre tarjetas", "textoSecundario", "superficie", T),
    ("Texto secundario sobre fondo", "textoSecundario", "fondo", T),
    ("Texto del boton primario", "blanco", "primario", T),
    ("Texto/enlace primario sobre tarjetas", "primario", "superficie", T),
    ("Texto sobre zona seleccionada", "sobrePrimarioSuave", "primarioSuave", T),
    ("Mensaje de error sobre tarjetas", "error", "superficie", T),
    ("Mensaje de error sobre aviso de error", "error", "errorFondo", T),
    ("Mensaje de exito sobre tarjetas", "exito", "superficie", T),
    ("Mensaje de exito sobre aviso de exito", "exito", "exitoFondo", T),
    ("Texto del aviso (snackbar)", "blanco", "texto", T),
    ("Borde de campo sobre tarjetas", "borde", "superficie", C),
    ("Borde de campo sobre fondo", "borde", "fondo", C),
    ("Boton primario sobre fondo", "primario", "fondo", C),
    ("Anillo de foco sobre tarjetas", "foco", "superficie", C),
    ("Zona seleccionada frente a tarjeta (limite)", "primario", "primarioSuave", C),
    ("Control deshabilitado (decision propia >=3:1; WCAG lo exime)", "deshabTexto", "deshabFondo", C),
    ("Texto grande: titulos de 24 px en negrita sobre fondo", "texto", "fondo", G),
    ("Texto grande: saldo Debes en rojo (24 px negrita) sobre tarjetas", "error", "superficie", G),
    ("Texto grande: saldo Te deben en verde (24 px negrita) sobre tarjetas", "exito", "superficie", G),
    # Semana 5: combinaciones nuevas que aparecen en la app de Flutter.
    ("S5 Boton Deshacer sobre aviso de exito", "primario", "exitoFondo", T),
    ("S5 Boton Empezar de cero sobre aviso informativo", "primario", "primarioSuave", T),
    ("S5 Texto del aviso sobre aviso de exito", "texto", "exitoFondo", T),
    ("S5 Texto del aviso sobre aviso de error", "texto", "errorFondo", T),
    ("S5 Nombre marcado en P5 (primario sobre zona seleccionada)", "primario", "primarioSuave", T),
    ("S5 Marcador 0,00 del importe (texto secundario sobre campo)", "textoSecundario", "superficie", T),
    ("S5 Borde del aviso de error sobre fondo", "error", "fondo", C),
    ("S5 Borde del aviso de exito sobre fondo", "exito", "fondo", C),
]

os.makedirs("docs", exist_ok=True)
with open("docs/contrastes.csv", "w", newline="", encoding="utf-8") as f:
    w = csv.writer(f)
    w.writerow(["Uso", "Primer plano", "Fondo", "Ratio", "Criterio WCAG 2.2", "Umbral", "Resultado"])
    for uso, a, b, (crit, umbral) in FILAS:
        r = ratio(P[a], P[b])
        w.writerow([uso, P[a], P[b], f"{r:.2f}:1", crit, f"{umbral}:1", "PASS" if r >= umbral else "FAIL"])
        print(f"{uso:62} {r:5.2f}  {'PASS' if r >= umbral else 'FAIL'}")
