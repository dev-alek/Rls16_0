define variable trkdel as ibs.th.ref.trkdel no-undo.
trkdel = new ibs.th.ref.trkdel().
wait-for System.Windows.Forms.Application:Run (trkdel).
delete object trkdel.
