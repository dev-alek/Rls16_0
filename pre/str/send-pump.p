block-level on error undo, throw.
define temp-table tt-TrkPump no-undo
  field trk as integer
  field pump as integer
  index pump trk pump.
define input parameter parparentproc as handle   no-undo .
define input parameter idateStart    as datetime no-undo .
define input parameter idateEnd      as datetime no-undo .
define input parameter table for tt-trkpump bind.
define input parameter isilent       as logical  no-undo.
define new global shared variable g#language as character no-undo .
if g#language <> '' and g#language <> 'rus':U then do:
  undo, return error substitute( '&1. incorrect language&2str-glbl: rus&2db: &3':U, this-procedure :file-name, chr(10), g#language  ).
end.
define variable vss-include-info0 as character format "x(65)" no-undo initial "@(#)$Workfile$ $Revision$".
  define variable v-cntxt-db-num        as integer   no-undo .
  define variable v-cntxt-userid        as character no-undo .
  define variable v-cntxt-level         as character no-undo .
  define variable v-cntxt-host-code-obj as integer   no-undo .
  define variable v-cntxt-obj-type      as character no-undo .
  define variable v-cntxt-obj-code      as integer   no-undo .
  define variable v-cntxt-db-num-obj    as integer   no-undo .
  define variable v-cntxt-is-admin      as logical   no-undo .
define variable vss-include-info1 as character format "x(65)" no-undo initial "@(#)$Workfile$ $Revision$".
  run mainmenu_getcntxt in parparentproc
    (output v-cntxt-db-num
    ,output v-cntxt-userid
    ,output v-cntxt-level
    ,output v-cntxt-host-code-obj
    ,output v-cntxt-obj-type
    ,output v-cntxt-obj-code
    ,output v-cntxt-db-num-obj
    ,output v-cntxt-is-admin
    ) .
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
          , input ( v-cntxt-obj-type + chr(4) + string(v-cntxt-obj-code) + chr(4) + 'U':U + chr(4) + 'pump' + chr(4) + 'Запрос счетчиков ТРК':U + chr(4) + mparam)
          , input iSilent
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
