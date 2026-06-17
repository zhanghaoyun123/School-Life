"""
Generate Android app icon from the source image at all required resolutions.
Source: 趣生活 icon (Claymorphism style with blue book + green pencil)
Output: 5 resolutions for Android mipmap
  - mdpi: 48x48
  - hdpi: 72x72
  - xhdpi: 96x96
  - xxhdpi: 144x144
  - xxxhdpi: 192x192
"""
from PIL import Image, ImageDraw
from pathlib import Path

SRC = Path(r'E:\Android xiangmu\school life\assets\images\app_icon_source.png')
OUT = Path(r'E:\Android xiangmu\school_life\android\app\src\main\res')

# 5 mipmap densities and their sizes
densities = {
    'mipmap-mdpi':     48,
    'mipmap-hdpi':     72,
    'mipmap-xhdpi':    96,
    'mipmap-xxhdpi':  144,
    'mipmap-xxxhdpi': 192,
}

# Adaptive icon (Android 8.0+): foreground/background
adaptive_densities = {
    'mipmap-mdpi':     108,
    'mipmap-hdpi':     162,
    'mipmap-xhdpi':    216,
    'mipmap-xxhdpi':  324,
    'mipmap-xxxhdpi': 432,
}

# Open the source image
if not SRC.exists():
    print(f'ERROR: Source image not found at {SRC}')
    print('Please save the 趣生活 icon image to:')
    print(f'  {SRC}')
    raise SystemExit(1)

src_img = Image.open(SRC).convert('RGBA')
print(f'Source image: {src_img.size}')

# Square center crop
w, h = src_img.size
side = min(w, h)
left = (w - side) // 2
top = (h - side) // 2
src_square = src_img.crop((left, top, left + side, top + side))
print(f'Square crop: {src_square.size}')

# ── 1. Generate standard launcher icons (all densities) ──
for folder, size in densities.items():
    target_dir = OUT / folder
    target_dir.mkdir(parents=True, exist_ok=True)

    resized = src_square.resize((size, size), Image.LANCZOS)

    # Apply rounded square mask (icon shape)
    mask = Image.new('L', (size, size), 0)
    draw = ImageDraw.Draw(mask)
    radius = int(size * 0.22)  # Android adaptive icon corner radius
    draw.rounded_rectangle((0, 0, size - 1, size - 1), radius=radius, fill=255)

    output = Image.new('RGBA', (size, size), (249, 249, 248, 255))  # #F9F9F8 background
    output.paste(resized, (0, 0), resized)
    # Apply rounded mask
    result = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    result.paste(output, (0, 0), mask)

    fn = target_dir / 'ic_launcher.png'
    result.save(fn, 'PNG')
    print(f'  [OK] {fn.relative_to(OUT.parent.parent)} ({size}x{size})')

# ── 2. Generate adaptive icon (Android 8.0+) ──
# Foreground: the icon with safe zone padding
# Background: solid color
for folder, size in adaptive_densities.items():
    target_dir = OUT / folder
    target_dir.mkdir(parents=True, exist_ok=True)

    # Foreground (108dp = 72dp visible, 18dp safe zone each side)
    fg_size = size
    fg_inner = int(size * (72 / 108))  # 72/108 = visible area
    pad = (fg_size - fg_inner) // 2

    fg_resized = src_square.resize((fg_inner, fg_inner), Image.LANCZOS)
    fg = Image.new('RGBA', (fg_size, fg_size), (0, 0, 0, 0))
    fg.paste(fg_resized, (pad, pad), fg_resized)
    fg.save(target_dir / 'ic_launcher_foreground.png', 'PNG')

    # Background (solid #0EA5E9 - primary color)
    bg = Image.new('RGBA', (fg_size, fg_size), (14, 165, 233, 255))
    bg.save(target_dir / 'ic_launcher_background.png', 'PNG')

    print(f'  [OK] {folder}/ic_launcher_foreground.png + background.png ({fg_size}x{fg_size})')

# ── 3. Update mipmap-anydpi-v26 adaptive icon XML ──
mipmap_any = OUT / 'mipmap-anydpi-v26'
mipmap_any.mkdir(parents=True, exist_ok=True)

# ic_launcher.xml
xml_launcher = '''<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@mipmap/ic_launcher_background" />
    <foreground android:drawable="@mipmap/ic_launcher_foreground" />
    <monochrome android:drawable="@mipmap/ic_launcher_foreground" />
</adaptive-icon>
'''
(mipmap_any / 'ic_launcher.xml').write_text(xml_launcher, encoding='utf-8')
(mipmap_any / 'ic_launcher_round.xml').write_text(xml_launcher, encoding='utf-8')
print(f'  [OK] mipmap-anydpi-v26/ic_launcher.xml (adaptive icon)')

print('\nDone! App icon replaced.')