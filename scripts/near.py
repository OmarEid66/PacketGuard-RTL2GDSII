import struct
d = open('physical_design/outputs/final/transceiver_top_pg_striptap.gds', 'rb').read()
X1, Y1, X2, Y2 = 199000, 291500, 202000, 295000
i = 0; cell = ''; kind = None
while i + 4 <= len(d):
    n, t = struct.unpack('>HH', d[i:i+4])
    if n < 4: break
    b = d[i+4:i+n]; i += n
    if t == 0x0606: cell = b.rstrip(b'\0').decode()
    elif t in (0x0800, 0x0900, 0x0A00):
        kind = {0x0800: 'shape', 0x0900: 'path', 0x0A00: 'ref'}[t]; layer = ''; name = ''; w = 0; xy = ()
    elif t == 0x0D02: layer = struct.unpack('>h', b)[0]
    elif t == 0x0F03: w = abs(struct.unpack('>i', b)[0])
    elif t == 0x1206: name = b.rstrip(b'\0').decode()
    elif t == 0x1003 and kind: xy = struct.unpack('>%di' % (len(b) // 4), b)
    elif t == 0x1100:
        if kind and cell == 'transceiver_top_pg' and (kind == 'ref' or layer == 11):
            xs = xy[0::2]; ys = xy[1::2]; h = w // 2
            if min(xs) - h < X2 and max(xs) + h > X1 and min(ys) - h < Y2 and max(ys) + h > Y1:
                print('%s %s %s width=%d xy=%s' % (kind, layer, name, w, list(xy)))
        kind = None
EOF
