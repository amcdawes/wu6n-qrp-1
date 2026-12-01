import os
from PIL import Image, ImageOps
import pillow_heif

pillow_heif.register_heif_opener()

photos_dir = "/home/dawes/code/wu6n/photos"

for filename in sorted(os.listdir(photos_dir)):
    base, ext = os.path.splitext(filename)
    if ext.lower() in [".heic", ".jpg", ".jpeg"]:
        src_path = os.path.join(photos_dir, filename)
        dst_path = os.path.join(photos_dir, f"{base}.png")
        print(f"Converting {filename} -> {base}.png...")
        try:
            with Image.open(src_path) as img:
                # Transpose according to EXIF orientation tag if present
                img = ImageOps.exif_transpose(img)
                # Convert to RGB if needed (e.g. RGBA or P)
                if img.mode not in ("RGB", "RGBA"):
                    img = img.convert("RGB")
                img.save(dst_path, "PNG")
            print(f"  Done: {base}.png ({os.path.getsize(dst_path)} bytes)")
        except Exception as e:
            print(f"  Error converting {filename}: {e}")

print("All conversions complete!")
