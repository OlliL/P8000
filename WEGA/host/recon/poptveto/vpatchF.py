import os,sys,subprocess
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'tools'))
import paths
subprocess.run(['patch','-s','-p0',sys.argv[1]],stdin=open((paths.REPO + '/host/recon/poptveto/z21_veto.patch')),check=True)
p=sys.argv[1]; s=open(p).read()
old='''	do
		if ((p1 = p1->back) == 0)
			return p;
	while (p1 != p3);'''
assert s.count(old)==1
s=s.replace(old,'''	do
		if ((p1 = p1->back) == 0) {
			if (!vetoed('F', p->labno))
				return p;
			break;
		}
	while (p1 != p3);''')
open(p,'w').write(s)
