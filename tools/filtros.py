"""Genera <P>_original/grises/deuteranopia/protanopia.png a partir de una imagen.

Uso: python -I filtros.py <imagen_entrada> <prefijo> <carpeta_salida>
Ej.: python -I filtros.py P3.png P3 salida/

Simulacion de daltonismo: Machado, Oliveira y Fernandes (2009), severidad 1.0,
aplicada en RGB lineal. Grises: luminancia relativa (Rec. 709 / WCAG).
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image

MATRICES = {
    "protanopia": np.array([
        [0.152286, 1.052583, -0.204868],
        [0.114503, 0.786281, 0.099216],
        [-0.003882, -0.048116, 1.051998],
    ]),
    "deuteranopia": np.array([
        [0.367322, 0.860646, -0.227968],
        [0.280085, 0.672501, 0.047413],
        [-0.011820, 0.042940, 0.968881],
    ]),
}


def a_lineal(c):
    return np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)


def a_srgb(c):
    c = np.clip(c, 0, 1)
    return np.where(c <= 0.0031308, c * 12.92, 1.055 * c ** (1 / 2.4) - 0.055)


def guardar(arr_srgb, ruta):
    Image.fromarray((np.clip(arr_srgb, 0, 1) * 255 + 0.5).astype(np.uint8)).save(ruta)


def main(entrada, prefijo, salida):
    salida = Path(salida)
    salida.mkdir(parents=True, exist_ok=True)
    img = Image.open(entrada).convert("RGB")
    srgb = np.asarray(img).astype(np.float64) / 255
    lin = a_lineal(srgb)

    img.save(salida / f"{prefijo}_original.png")

    lum = lin @ np.array([0.2126, 0.7152, 0.0722])
    guardar(np.repeat(a_srgb(lum)[..., None], 3, axis=2), salida / f"{prefijo}_grises.png")

    for nombre, m in MATRICES.items():
        guardar(a_srgb(lin @ m.T), salida / f"{prefijo}_{nombre}.png")

    print(f"{prefijo}: 4 imagenes en {salida}")


if __name__ == "__main__":
    main(*sys.argv[1:4])
