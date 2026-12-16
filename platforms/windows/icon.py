"""Monochrome AlifboX tray glyph, rendered as multi-resolution ICO."""
from struct import pack
from pathlib import Path

def icon(n):
    def ink(x, y):
        return (10 < y < 38 and (4 < x - (38-y)*0.55 < 13 or
                35 < x + (38-y)*0.50 < 43 and y > 14 or
                25 < y and abs(x-24) < (y-25)*0.5))
    image = bytearray()
    mask = bytearray()
    for row in reversed(range(n)):
        bits = 0
        for col in range(n):
            a = sum(ink((col+(i+.5)/4)*48/n, (row+(j+.5)/4)*48/n)
                    for i in range(4) for j in range(4))
            image.extend((0,0,0,255*a//16))
            bits = (bits<<1) | int(not a)
        stride = ((n+31)//32)*4
        mask.extend((bits << (stride*8-n)).to_bytes(stride,'big'))
    return pack('<IIIHHIIIIII',40,n,2*n,1,32,0,len(image),0,0,0,0)+image+mask

sizes = [16,20,24,32,40,48,64]
directory = pack('<HHH',0,1,len(sizes))
payload = bytes()
for size in sizes:
    data = icon(size)
    directory += pack('<BBBBHHII',size,size,0,0,1,32,len(data),6+16*len(sizes)+len(payload))
    payload += data
Path(__file__).with_name('src').joinpath('AlifboX.ico').write_bytes(directory+payload)
