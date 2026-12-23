import json,struct,sys,numpy as np
b=open(sys.argv[1],'rb').read();n=struct.unpack('<I',b[12:16])[0];j=json.loads(b[20:20+n]);bn=b[28+n:]
for m in j['meshes']:
    for p in m['primitives']:
        a=p['attributes'];s=j['materials'][p['material']]['name'];c=''
        if 'COLOR_0' in a:
            ac=j['accessors'][a['COLOR_0']];bv=j['bufferViews'][ac['bufferView']];dt={5126:np.float32,5123:np.uint16,5121:np.uint8}[ac['componentType']];k=4 if ac['type']=='VEC4' else 3
            v=np.frombuffer(bn,dt,ac['count']*k,bv.get('byteOffset',0)).reshape(-1,k).astype(float);c=(ac['componentType'],v.mean(0).round(3).tolist())
        print(f"{s:12} tris {j['accessors'][p['indices']]['count']//3:6} verts {j['accessors'][a['POSITION']]['count']:6}",c,[x for x in a if x not in('POSITION','NORMAL')])
