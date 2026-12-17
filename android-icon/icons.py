"""Replace the default Android launcher icons with the black and purple dumbbell icon."""
import os, shutil
from PIL import Image
res = 'android/app/src/main/res'
shutil.rmtree(os.path.join(res, 'mipmap-anydpi-v26'), ignore_errors=True)
src = Image.open('android-icon/icon.png').convert('RGB')
for name, size in {'mdpi': 48, 'hdpi': 72, 'xhdpi': 96, 'xxhdpi': 144, 'xxxhdpi': 192}.items():
    folder = os.path.join(res, 'mipmap-' + name)
    os.makedirs(folder, exist_ok=True)
    img = src.resize((size, size), Image.LANCZOS)
    for f in ('ic_launcher.png', 'ic_launcher_round.png', 'ic_launcher_foreground.png'):
        img.save(os.path.join(folder, f))
