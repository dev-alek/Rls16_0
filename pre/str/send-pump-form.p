define input  parameter parparentproc as handle no-undo.
define variable trksend as ibs.th.ref.trksend no-undo.
trksend = new ibs.th.ref.trksend(parparentproc).
wait-for System.Windows.Forms.Application:Run (trksend).
delete object trksend.
