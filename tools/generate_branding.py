
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
OUTPUT = ROOT / "assets" / "branding"

BACKGROUND = "#14141C"
ACCENT = "#A99AF5"
HIGHLIGHT = "#DDD6FF"

HEIGHTS = [22, 38, 64, 88, 52, 30, 18]


def generate_logo(
    filename: str,
    size: int,
    scale: float = 1.0,
    background=None,
):
    supersampling = 3
    resolution = size * supersampling

    image = Image.new(
        "RGBA",
        (resolution, resolution),
        background or (0, 0, 0, 0),
    )

    draw = ImageDraw.Draw(image)

    unit = resolution * scale / 120
    center = resolution / 2

    for index, height in enumerate(HEIGHTS):
        x = center + (index - 3) * 11 * unit
        width = 8 * unit
        height = height * unit

        bounds = (
            x - width / 2,
            center - height / 2,
            x + width / 2,
            center + height / 2,
        )

        draw.rounded_rectangle(
            bounds,
            radius=width / 2,
            fill=HIGHLIGHT if index == 3 else ACCENT,
        )

    image = image.resize(
        (size, size),
        Image.Resampling.LANCZOS,
    )

    if background is not None:
        image = image.convert("RGB")

    path = OUTPUT / filename
    image.save(path)

    print(f"Generated: {path.relative_to(ROOT)}")


def main():
    OUTPUT.mkdir(parents=True, exist_ok=True)

    generate_logo(
        "logo.png",
        size=720,
    )

    generate_logo(
        "launcher.png",
        size=1024,
        scale=0.85,
        background=BACKGROUND,
    )

    generate_logo(
        "adaptive_foreground.png",
        size=1024,
        scale=0.65,
    )

    generate_logo(
        "splash_android12.png",
        size=1152,
        scale=0.625,
    )


if __name__ == "__main__":
    main()

