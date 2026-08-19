from PIL import Image
import os

def process_image(img_path, out_dir):
    os.makedirs(out_dir, exist_ok=True)
    img = Image.open(img_path).convert("RGBA")
    
    # Simple transparent extraction logic using getbbox()
    # But since it's a single image with multiple blobs, we need connected components.
    # Since we can't easily do connected components in pure PIL without scanning,
    # let's just chop the image into 6 rough sectors (2 rows, 3 columns).
    
    w, h = img.size
    count = 0
    
    # We can see 6-7 blobs in the image roughly arranged. Let's do a smart slice.
    # Actually, we can write a simple BFS to find connected non-transparent pixels!
    
    pixels = img.load()
    visited = set()
    blobs = []
    
    for y in range(h):
        for x in range(w):
            if (x,y) not in visited:
                r,g,b,a = pixels[x,y]
                # Consider non-transparent AND not white background (if it's a white bg)
                if a > 10 and not (r > 240 and g > 240 and b > 240):
                    # Found a new blob!
                    blob_pixels = []
                    queue = [(x,y)]
                    visited.add((x,y))
                    
                    min_x, max_x = x, x
                    min_y, max_y = y, y
                    
                    while queue:
                        cx, cy = queue.pop(0)
                        blob_pixels.append((cx, cy))
                        
                        for dx, dy in [(-1,0), (1,0), (0,-1), (0,1)]:
                            nx, ny = cx + dx, cy + dy
                            if 0 <= nx < w and 0 <= ny < h and (nx,ny) not in visited:
                                nr,ng,nb,na = pixels[nx,ny]
                                if na > 10 and not (nr > 240 and ng > 240 and nb > 240):
                                    visited.add((nx,ny))
                                    queue.append((nx,ny))
                                    min_x, max_x = min(min_x, nx), max(max_x, nx)
                                    min_y, max_y = min(min_y, ny), max(max_y, ny)
                                else:
                                    visited.add((nx,ny))
                    
                    if len(blob_pixels) > 200: # filter noise
                        blobs.append((min_x, min_y, max_x, max_y, blob_pixels))
                else:
                    visited.add((x,y))
                    
    for i, (mx, my, M_x, M_y, b_pix) in enumerate(blobs):
        bw = M_x - mx + 1
        bh = M_y - my + 1
        out = Image.new("RGBA", (bw, bh), (0,0,0,0))
        out_pix = out.load()
        for px, py in b_pix:
            out_pix[px - mx, py - my] = pixels[px, py]
            
        out_path = os.path.join(out_dir, f"blob_{i}.png")
        out.save(out_path)
        print(f"Saved {out_path} ({bw}x{bh})")

process_image('assets/images/mood_blobs.png', 'assets/images/blobs')
