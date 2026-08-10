from PIL import Image, ImageDraw, ImageFilter
import os

# Paths
input_path = "assets/images/jalialogo.jpg"
splash_out = "assets/images/logo_splash.png"
launcher_out = "assets/images/launcher_icon.png"

# Load image
try:
    img = Image.open(input_path).convert("RGBA")
except Exception as e:
    print(f"Error loading image: {e}")
    exit(1)

# Generate Launcher Icon (Square, white background)
size = 1024
launcher_bg = Image.new("RGBA", (size, size), (255, 255, 255, 255))
# Calculate scale to fit with padding (e.g., 80% of size)
img_ratio = img.width / img.height
target_w = int(size * 0.8)
target_h = int(target_w / img_ratio)
if target_h > size * 0.8:
    target_h = int(size * 0.8)
    target_w = int(target_h * img_ratio)

resized_img = img.resize((target_w, target_h), Image.Resampling.LANCZOS)
offset = ((size - target_w) // 2, (size - target_h) // 2)
launcher_bg.paste(resized_img, offset, resized_img)
# Save as PNG without transparency for iOS compatibility
launcher_bg.convert("RGB").save(launcher_out)
print(f"Saved {launcher_out}")

# Generate Splash Screen Icon (Rounded box with shadow)
box_size = 800
canvas_size = 1024 # Larger canvas for shadow
canvas = Image.new("RGBA", (canvas_size, canvas_size), (0, 0, 0, 0))

# Create shadow
shadow_size = int(box_size * 0.95)
shadow = Image.new("RGBA", (canvas_size, canvas_size), (0, 0, 0, 0))
shadow_draw = ImageDraw.Draw(shadow)
shadow_offset_y = 30
shadow_box = [
    (canvas_size - shadow_size) // 2, 
    (canvas_size - shadow_size) // 2 + shadow_offset_y,
    (canvas_size + shadow_size) // 2, 
    (canvas_size + shadow_size) // 2 + shadow_offset_y
]
shadow_draw.rounded_rectangle(shadow_box, radius=80, fill=(0, 0, 0, 60))
shadow = shadow.filter(ImageFilter.GaussianBlur(40))

# Create white rounded box
box = Image.new("RGBA", (canvas_size, canvas_size), (0, 0, 0, 0))
box_draw = ImageDraw.Draw(box)
box_coords = [
    (canvas_size - box_size) // 2, 
    (canvas_size - box_size) // 2,
    (canvas_size + box_size) // 2, 
    (canvas_size + box_size) // 2
]
box_draw.rounded_rectangle(box_coords, radius=100, fill=(255, 255, 255, 255))

# Combine shadow and box
canvas = Image.alpha_composite(canvas, shadow)
canvas = Image.alpha_composite(canvas, box)

# Paste logo inside the box
# Logo size inside the box
logo_target_w = int(box_size * 0.8)
logo_target_h = int(logo_target_w / img_ratio)
if logo_target_h > box_size * 0.8:
    logo_target_h = int(box_size * 0.8)
    logo_target_w = int(logo_target_h * img_ratio)

resized_logo = img.resize((logo_target_w, logo_target_h), Image.Resampling.LANCZOS)
logo_offset = ((canvas_size - logo_target_w) // 2, (canvas_size - logo_target_h) // 2)

# Create a temporary image for the logo to use alpha_composite
logo_layer = Image.new("RGBA", (canvas_size, canvas_size), (0, 0, 0, 0))
logo_layer.paste(resized_logo, logo_offset, resized_logo)
canvas = Image.alpha_composite(canvas, logo_layer)

canvas.save(splash_out)
print(f"Saved {splash_out}")
