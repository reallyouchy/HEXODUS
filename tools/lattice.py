"""Random values behind the ground, water and rock patterns: 64 x 64 x 64, laid out as 8 x 8 slices."""
import numpy as np
from PIL import Image

rng = np.random.default_rng(1847)
Image.fromarray(rng.integers(0, 256, (512, 512, 4), dtype=np.uint8), "RGBA").save("art/lattice.png")
