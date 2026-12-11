"""Resize the approved brand artwork into each platform's icon assets."""
from pathlib import Path
import json
from PIL import Image

root = Path(__file__).resolve().parents[1]
rounded = Image.open(root / 'design/icons/fastcat-icon-rounded.png').convert('RGBA')
source = Image.open(root / 'design/icons/fastcat-icon-concept-v1.png').convert('RGB')
def save(path, size, artwork=None):
    path.parent.mkdir(parents=True, exist_ok=True)
    (artwork if artwork is not None else source).resize((size, size), Image.Resampling.LANCZOS).save(path)
for platform in ['macos', 'ios']:
    folder = root / platform / 'Runner/Assets.xcassets/AppIcon.appiconset'
    for entry in json.loads((folder / 'Contents.json').read_text())['images']:
        if 'filename' in entry:
            size = round(float(entry['size'].split('x')[0]) * float(entry['scale'][:-1]))
            save(folder / entry['filename'], size, rounded if platform == 'macos' else source)
for density, size in [('mdpi',48),('hdpi',72),('xhdpi',96),('xxhdpi',144),('xxxhdpi',192)]:
    save(root / f'android/app/src/main/res/mipmap-{density}/ic_launcher.png', size)
source.resize((256,256), Image.Resampling.LANCZOS).save(
    root / 'windows/runner/resources/app_icon.ico', format='ICO',
    sizes=[(n,n) for n in [16,24,32,48,64,128,256]])
save(root / 'assets/branding/fastcat.png', 256, rounded)
print('Generated macOS, iOS, Android, Windows and in-app brand icons.')
