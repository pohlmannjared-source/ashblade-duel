"""One leaf of the great gate. Its hinge is at the origin, the leaf runs along +X. The other is the same, turned."""
import sys,os;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from scenery import *
W=2.36
for i in range(6): slab(V(.02+W*(i+.5)/6,2.45,0),(W/12-.008,2.45-.03*(i%2),.11),.025,0,'darkwood',jag=.006)
for y in(.55,1.75,3.0,4.3):
    slab(V(W/2,y,.13),(W/2-.03,.11,.035),.02,0,'iron');slab(V(W/2,y,-.13),(W/2-.03,.11,.035),.02,0,'iron')
    for i in range(6): add(dome(V(.2+.39*i,y,.165),V(0,0,1),.055,.8,8,3),'bronze')
a=np.linspace(0,6.283,20);add(tube([V(W-.42+math.sin(t)*.17,2.2+math.cos(t)*.17,.24) for t in a],.03,6,cap=False),'bronze');add(dome(V(W-.42,2.40,.14),V(0,0,1),.11,.8,10,4),'bronze')
done('fort_leaf',.8)
