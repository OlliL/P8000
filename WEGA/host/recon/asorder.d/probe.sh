# probe.sh NAME... : the order in which /bin/as writes the given external names into its object (module pr, procedure q)
# WEGA_ROOT: the WEGA 3.1 tree; EMU: the emulator (default: host/z8k-emu/z8k-emu of this tree)
# The module needs a name of two characters or more and its "end" (a one-letter name: error 61, and the module and its
# sections are not entered); as enters the sections pr_p and pr_d first (they are left out of the output). Errors of as
# go to stderr.
E=${EMU:-`dirname $0`/../../z8k-emu/z8k-emu}; R=${WEGA_ROOT:?WEGA_ROOT}
{ echo 'pr module'; echo; echo external; for n; do printf '%s\tword\n' $n; done; echo; echo global; echo; echo 'q procedure'; printf '\tentry\n'; for n; do printf '\t\tld\tr2,%s\n' $n; done; printf '\t\tret\nend q\nend pr\n'; } > p.s
timeout 60 $E -r $R /bin/as -u -o p.o p.s > p.err 2>&1 || cat p.err >&2
timeout 20 $E -r $R /bin/nm -p p.o | awk '{print $NF}' | grep -v '^pr_[pd]$\|^q$' | tr '\n' ' '; echo
