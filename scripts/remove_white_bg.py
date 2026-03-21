#!/usr/bin/env python3
"""
Quita el fondo blanco de una imagen y lo hace transparente.
Requiere: pip install Pillow

Uso: python3 scripts/remove_white_bg.py <imagen_entrada> [imagen_salida]
Ejemplo: python3 scripts/remove_white_bg.py assets/logo/app_icon.png assets/logo/app_icon_transparent.png
"""

import sys

try:
    from PIL import Image
except ImportError:
    print("Error: Necesitas instalar Pillow. Ejecuta: pip install Pillow")
    sys.exit(1)


def remove_white_background(input_path: str, output_path: str = None, fuzz: int = 15) -> None:
    """
    Convierte píxeles blancos (y cercanos) a transparentes.
    fuzz: tolerancia 0-255. 15 = blanco puro y tonos muy claros.
    """
    if output_path is None:
        base, ext = input_path.rsplit(".", 1)
        output_path = f"{base}_transparent.{ext}"

    img = Image.open(input_path).convert("RGBA")
    data = img.getdata()

    new_data = []
    for item in data:
        r, g, b, a = item
        # Si el píxel es blanco o muy cercano a blanco, hacerlo transparente
        if r >= 255 - fuzz and g >= 255 - fuzz and b >= 255 - fuzz:
            new_data.append((255, 255, 255, 0))
        else:
            new_data.append(item)

    img.putdata(new_data)
    img.save(output_path, "PNG")
    print(f"Guardado: {output_path}")


if __name__ == "__main__":
    if len(sys.argv) < 2:
        print(__doc__)
        sys.exit(1)

    input_file = sys.argv[1]
    output_file = sys.argv[2] if len(sys.argv) > 2 else None
    remove_white_background(input_file, output_file)
