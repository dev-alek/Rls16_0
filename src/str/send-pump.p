block-level on error undo, throw.
{ str\trkpump.i}
define input parameter parparentproc as handle   no-undo .
define input parameter idateStart    as datetime no-undo .
define input parameter idateEnd      as datetime no-undo .
define input parameter table for tt-trkpump bind.
define input parameter isilent       as logical  no-undo.

{ cmp/str-glbl.i }
{ gbl/getcntxt.i def }
{ gbl/getcntxt.i get }

define variable mDateTimeStart as datetime  no-undo.
define variable mAllTKROk      as logical   no-undo.
define variable mParam         as character no-undo.
define variable mLogFile       as character no-undo init "loadTrkPump.log".
define variable mLoad          as logical   no-undo.

if idateStart eq ?
then do:
   block-pump:
   for each pump-atd no-lock by pump-atd.ReferenceTime descending:
      leave block-pump.
   end.
   if not available pump-atd
   then
      mDateTimeStart = add-interval (now, -20, "minutes").
   else
      mDateTimeStart = pump-atd.ReferenceTime.
end.
else
   mDateTimeStart = add-interval (idateStart, -20, "minutes").
find first tt-TrkPump no-error.
if not available tt-trkpump 
then do:
   mAllTKROk = true.
   message "Таблица ТРК-пистолет пуста. Хотите загрузить данные по всем ТРК и пистолетам?"
      view-as alert-box question buttons yes-no update mLoad.
   if not mLoad 
   then 
      return .
end.

mparam = substitute ("dateStart=&1,dateEnd=&2,SocetLog=&3", string(mDateTimeStart), string(idateEnd), mLogFile).
subscribe to "checkTrk" anywhere.
run str/diallog.w (
            input parparentproc
          , input this-procedure
          , input "str/send-all.p":U
          , input ( v-cntxt-obj-type + {&delim-par} + string(v-cntxt-obj-code) + {&delim-par} + 'U':U + {&delim-par} + 'pump' + {&delim-par} + 'Запрос счетчиков ТРК':U + {&delim-par} + mparam)
          , input iSilent /*p-auto-go*/
          , input "":U
          , input "Запрос счетчиков ТРК с касс"
        ) no-error.
unsubscribe to "checkTrk".

procedure checkTrk:
   define input  parameter itrk  as integer no-undo.
   define input  parameter ipump as integer no-undo.
   define output parameter oOk   as logical no-undo.
   if mAllTKROk
   then do:
      oOk = true.
      return.
   end.
   
   find first tt-TrkPump where tt-TrkPump.trk  eq itrk
                           and tt-TrkPump.pump eq ipump
   no-error.
   oOk = available tt-trkpump. 
end.     
      