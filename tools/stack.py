import sys;sys.path.insert(0,'tools')
from human import *
o=[]
for n in sys.argv[sys.argv.index('--')+1:]: a=pix(__import__('os').environ['TEMP']+'/s_'+n+'.png');o.append(a[...,:4])
save(__import__('os').environ['TEMP']+'/st.png',np.concatenate(o[::-1]))
