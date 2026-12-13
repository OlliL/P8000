// arhdr_libp.s: the magic and the member headers of the shipped libp, in the order of the archive (ar(5): name 14,
// date 4, uid, gid, mode 2, size 4 bytes); mkar.sh joins them with the members. Written by hand after host/recon/libsetup.py.
	.psec
	.data
_arhdr::
	.byte	%ff,%65
// PLZ.IO.N.o
	.byte	%50,%4c,%5a,%2e,%49,%4f,%2e,%4e,%2e,%6f,%00,%00,%00
	.byte	%00,%16,%be,%fa,%f7,%36,%00,%81,%a4,%00,%00,%0e,%f8
// bgetseq.o
	.byte	%62,%67,%65,%74,%73,%65,%71,%2e,%6f,%00,%00,%00,%00
	.byte	%00,%16,%4d,%99,%ec,%36,%00,%81,%b4,%00,%00,%01,%0c
// bputseq.o
	.byte	%62,%70,%75,%74,%73,%65,%71,%2e,%6f,%00,%00,%00,%00
	.byte	%00,%16,%4d,%99,%f3,%36,%00,%81,%b4,%00,%00,%01,%0c
// bstream.o
	.byte	%62,%73,%74,%72,%65,%61,%6d,%2e,%6f,%00,%00,%00,%00
	.byte	%00,%16,%4d,%99,%fc,%36,%00,%81,%b4,%00,%00,%01,%48
// LuTable.o
	.byte	%4c,%75,%54,%61,%62,%6c,%65,%2e,%6f,%00,%00,%00,%00
	.byte	%00,%16,%4d,%9a,%03,%36,%00,%81,%b4,%00,%00,%01,%12
// Exit.o
	.byte	%45,%78,%69,%74,%2e,%6f,%00,%00,%00,%00,%00,%00,%00
	.byte	%00,%16,%4d,%9a,%09,%36,%00,%81,%b4,%00,%00,%00,%c8
