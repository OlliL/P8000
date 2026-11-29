# probe.sh NAME... : the order in which /bin/as writes the given external names into its object (module p, procedure q)
# WEGA_ROOT: the WEGA 3.1 tree; EMU: the emulator (default: host/z8k-emu/z8k-emu of this tree)
E=${EMU:-`dirname $0`/../../z8k-emu/z8k-emu}; R=${WEGA_ROOT:?WEGA_ROOT}
{ echo 'p module'; echo; echo external; for n; do printf '%s\tword\n' $n; done; echo; echo global; echo; echo 'q procedure'; printf '\tentry\n'; for n; do printf '\t\tld\tr2,%s\n' $n; done; printf '\t\tret\nend q\n'; } > p.s
timeout 60 $E -r $R /bin/as -u -o p.o p.s > /dev/null 2>&1
timeout 20 $E -r $R /bin/nm -p p.o | awk '{print $NF}' | grep -v '^p_[pd]$\|^q$' | tr '\n' ' '; echo
