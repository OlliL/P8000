import re,sys
# ann2.py BINARY DIS DELTA NAMES: strings at data refs (#%XXXX >= 0x100, file offset = addr + DELTA after the header), call names
b=open(sys.argv[1],'rb').read()[16:]
delta=int(sys.argv[3],16)
N={}
for w in sys.argv[4].split(';'):
    w=w.split()
    if len(w)>=2:
        try: N[int(w[1],16)]=w[0]
        except ValueError: pass
def s(a):
    a+=delta
    if a<0 or a>=len(b): return None
    e=b.find(b'\0',a); t=b[a:e]
    if 1<=len(t)<90 and all(32<=c<127 or c in (9,10,13,27) for c in t): return t.decode()
for line in open(sys.argv[2]):
    line=line.rstrip('\n')
    m=re.search(r'#%([0-9A-F]{4})',line)
    if m and int(m.group(1),16)>=0x100:
        v=s(int(m.group(1),16))
        if v is not None: line+='   ; "'+v.replace('\n','\\n').replace('\t','\\t').replace('\x1b','\\e')+'"'
    m=re.search(r'call\t%([0-9A-F]{4})',line)
    if m and int(m.group(1),16) in N: line+='   ; '+N[int(m.group(1),16)]
    print(line)
