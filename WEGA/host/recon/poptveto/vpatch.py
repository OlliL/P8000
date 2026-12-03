import os,sys,subprocess
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'tools'))
import paths
subprocess.run(['patch','-s','-p0',sys.argv[1]],stdin=open((paths.REPO + '/host/recon/poptveto/z21_veto.patch')),check=True)
