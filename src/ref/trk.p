define input  parameter parparent as handle no-undo.
define variable mTrk as class   ibs.th.ref.trkform no-undo.
define variable hQuery as handle no-undo.
create query hQuery.
hQuery:set-buffers(buffer pump-atd:HANDLE). 
hQuery:query-prepare("FOR EACH pump-atd by pump-atd.ReferenceTime desc").
hQuery:query-open.

mTrk = new ibs.th.ref.trkform(hQuery).
wait-for  System.Windows.Forms.Application:Run (mTrk) .

  finally:
    delete object mTrk.
  end finally.