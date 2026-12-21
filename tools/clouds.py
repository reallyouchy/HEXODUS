"""Seamless texture for the web fog shader."""
from PIL import Image
import numpy as np
from scipy.ndimage import zoom
rng=np.random.default_rng(93)
arr=sum(zoom(rng.standard_normal([n,n]),512/n,order=3,mode='grid-wrap',grid_mode=True)*(.53**i) for i,n in enumerate([8,16,32,64,128,256,512]))
Image.fromarray(np.uint8(np.clip(arr*45+128,0,255))).save('art/vapor.png')
