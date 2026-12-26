import struct
p = 'physical_design/submission_hold/transceiver_top_pg_hold'
src = open(p + '.gds', 'rb').read()
i = 0; out = []; buf = None; drop = False
while i + 4 <= len(src):
    n, t = struct.unpack('>HH', src[i:i+4])
    if n < 4: break
    rec = src[i:i+n]; i += n
    if t == 0x0502: buf = [rec]; drop = False
    elif buf is not None:
        buf.append(rec)
        if t == 0x0606: drop = rec[4:].rstrip(b'\0') == b'TAP'
        elif t == 0x0700:
            if not drop: out += buf
            buf = None
    else: out.append(rec)
open(p + '_striptap.gds', 'wb').write(b''.join(out) + src[i:])
