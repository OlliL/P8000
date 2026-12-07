import sys,re,difflib
sys.path.insert(0,'host/tools')
import z8k
from sout import SOut
# idiff.py PROG LO HI OBJ FUNC [-q]: instruction diff of PROG[LO..HI] against function FUNC of OBJ (addresses masked)
def ins(s,lo,hi):
    tsz=s.segs[0]['code']; buf=z8k.Buf(s.image[:tsz],0); out=[]; pc=lo
    while pc<hi:
        i=z8k.decode(buf,pc,False)
        if not i: out.append('.word'); pc+=2; continue
        out.append(re.sub(r'%[0-9A-F]{3,4}','A',z8k.text(i))); pc=i.end
    return out
p=SOut(open('../tmp/wega31_root/usr/bin/'+sys.argv[1],'rb').read())
o=SOut(open(sys.argv[4],'rb').read())
tsz=o.segs[0]['code']
fs=sorted((y['value'],y['name']) for y in o.symbols if (y['type']&0x1f)==2)
lo=[v for v,n in fs if n==sys.argv[5]][0]; nx=[v for v,n in fs if v>lo]; hi=nx[0] if nx else tsz
a=ins(p,int(sys.argv[2],16),int(sys.argv[3],16)); b=ins(o,lo,hi)
d=list(difflib.unified_diff(b,a,'new','orig',n=3,lineterm=''))
print('%s: %d vs %d instructions, %s'%(sys.argv[5],len(b),len(a),'SAME' if not d else '%d diff lines'%len([l for l in d if l[:1] in '+-' and l[:3] not in ('---','+++')])))
if '-q' not in sys.argv:
    for l in d[2:]: print(l)
