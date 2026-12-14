DEFINE INPUT PARAMETER parparentproc AS WIDGET-HANDLE NO-UNDO .
DEFINE VARIABLE vss-revision    AS CHARACTER NO-UNDO INIT "$Revision: d3f7ea4aa09e, 3307, rls $":U .
DEFINE VARIABLE vss-author      AS CHARACTER NO-UNDO INIT "$Author: DRuban $":U .
DEFINE VARIABLE vss-date        AS CHARACTER NO-UNDO INIT "$Date: 2023/05/19 13:37:07 $":U .
DEFINE VARIABLE vss-workfile    AS CHARACTER NO-UNDO INIT "$Workfile: g-TSDVersion.p $":U .
DEFINE VARIABLE vss-archive     AS CHARACTER NO-UNDO INIT "$Archive: rep/g-TSDVersion.p $":U .
DEFINE VARIABLE vss-description AS CHARACTER NO-UNDO INIT "Отчет по версионности ТСД".
procedure vss-get-info :
  define output parameter p-vss-revision    like vss-revision    no-undo .
  define output parameter p-vss-author      like vss-author      no-undo .
  define output parameter p-vss-date        like vss-date        no-undo .
  define output parameter p-vss-workfile    like vss-workfile    no-undo .
  define output parameter p-vss-archive     like vss-archive     no-undo .
  define output parameter p-vss-description like vss-description no-undo .
  assign
    p-vss-revision    = vss-revision
    p-vss-author      = vss-author
    p-vss-date        = vss-date
    p-vss-workfile    = vss-workfile
    p-vss-archive     = vss-archive
    p-vss-description = vss-description
  .
end procedure.
procedure vss-get-parameters :
  define output parameter p-vss-parameters as character no-undo .
end procedure.
define new global shared variable g#vssrevis-logger as handle    no-undo .
define variable v-vssrevis-logevent                 as logical   no-undo init false .
define variable v-vssrevis-logger                   as handle    no-undo .
procedure vss-logevent :
  define input  parameter p-extra-paramters as character no-undo .
  define variable v-vssrevis-parameters as character no-undo .
  do
  on error undo, return error return-value
  :
    if  valid-handle(v-vssrevis-logger)
    and v-vssrevis-logger :get-signature("logevent") <> ""
    then do:
      run vss-get-parameters in this-procedure
        (output v-vssrevis-parameters
        ).
      run logevent in v-vssrevis-logger
        (input vss-workfile
        ,input vss-revision
        ,input v-vssrevis-parameters
        ,input p-extra-paramters
        ).
    end.
  end.
end procedure.
assign
  v-vssrevis-logger = g#vssrevis-logger
.
if  valid-handle(v-vssrevis-logger)
and v-vssrevis-logger :get-signature("logevent") <> ""
then do:
  assign
    v-vssrevis-logevent = true
  .
  run vss-logevent in this-procedure (input vss-description) .
end.
define new global shared variable g#language as character no-undo .
if g#language <> '' and g#language <> 'rus':U then do:
  undo, return error substitute( '&1. incorrect language&2str-glbl: rus&2db: &3':U, this-procedure :file-name, chr(10), g#language  ).
end.
define new global shared variable g#library  as handle no-undo .
define new global shared variable g#library2 as handle no-undo .
define variable vss-include-info0 as character format "x(65)" no-undo initial "@(#)$Workfile$ $Revision$".
procedure sel-date :
  define input  parameter p-date-handle as handle    no-undo .
  define input  parameter p-description as character no-undo .
  do
  on error undo, return error return-value
  :
    if (can-query (p-date-handle, "sensitive")
      and
      p-date-handle :sensitive = true
      )
    or (can-query (p-date-handle, "read-only")
      and
      p-date-handle :read-only = false
      )
    then do:
      if p-date-handle :handle <> focus :handle
      then do:
        apply "entry":u to p-date-handle .
      end.
      define variable v-ok            as logical no-undo .
      define variable v-curr-sv-date as date no-undo .
      assign
        v-curr-sv-date = date(p-date-handle :screen-value) no-error
      .
      if v-curr-sv-date = ?
      then do:
        run gbl/getcurdt.p
          (output v-curr-sv-date
          ) .
      end.
      if v-curr-sv-date <> ?
      then do:
        run gbl/d-inpday.w
          (input ?
          ,input "Выбор даты"
          ,input p-description
          ,input ""
          ,input-output v-curr-sv-date
          ,output v-ok
          ).
        if v-ok = true
        then do:
          assign
            p-date-handle :screen-value = string(v-curr-sv-date) .
          .
        end.
      end.
    end.
  end.
end procedure.
procedure getValueTrk:
  define input  parameter iObjType      as   character           no-undo .
  define input  parameter iObjCode      as   integer             no-undo .
  define input  parameter iShiftDate    as   date                no-undo .
  define input  parameter iShiftNum     as   integer             no-undo .
  define input  parameter iPumpCode     as   integer             no-undo .
  define input  parameter iNozzleCode   as   integer             no-undo .
  define output parameter oCountValue   as   decimal             no-undo .
  define output parameter oRvsCode      as   character           no-undo .
  define buffer rvs-doc       for ub.rvs-doc.
  define buffer rvs-line-pump for ub.rvs-line-pump.
  for first rvs-doc no-lock where
            rvs-doc.obj-type   = iObjType
        and rvs-doc.obj-code   = iObjCode
        and rvs-doc.shift-date = iShiftDate
        and rvs-doc.shift-num  = iShiftNum
        and rvs-doc.status_    = 'факт':U
        and rvs-doc.rvs-type   = 'смена':U
  :
    for first rvs-line-pump no-lock where
              rvs-line-pump.rvs-code    = rvs-doc.rvs-code
          and rvs-line-pump.pump-code   = iPumpCode
          and rvs-line-pump.nozzle-code = iNozzleCode
    :
      assign
        oCountValue = rvs-line-pump.state-el-cnt
        oRvsCode    = rvs-doc.rvs-code
      .
    end.
  end.
  return.
end procedure.
procedure getPrevShift:
  define input  parameter iObjType      as   character           no-undo .
  define input  parameter iObjCode      as   integer             no-undo .
  define input  parameter iShiftDate    as   date                no-undo .
  define input  parameter iShiftNum     as   integer             no-undo .
  define output parameter oShiftDate    as   date                no-undo .
  define output parameter oShiftNum     as   integer             no-undo .
  define buffer prev_shift-obj     for ub.shift-obj.
  for last prev_shift-obj no-lock where
           prev_shift-obj.obj-type = iObjType
       and prev_shift-obj.obj-code = iObjCode
       and ((prev_shift-obj.shift-date = iShiftDate and
             prev_shift-obj.shift-num < iShiftNum)
           or
             prev_shift-obj.shift-date < iShiftDate)
       and prev_shift-obj.status_    =  'зкр':U
  :
    assign
      oShiftDate = prev_shift-obj.shift-date
      oShiftNum  = prev_shift-obj.shift-num
    .
  end.
  return.
end procedure.
define variable vss-include-info1 as character format "x(65)" no-undo initial "@(#)$Workfile$ $Revision$".
  define variable v-cntxt-db-num        as integer   no-undo .
  define variable v-cntxt-userid        as character no-undo .
  define variable v-cntxt-level         as character no-undo .
  define variable v-cntxt-host-code-obj as integer   no-undo .
  define variable v-cntxt-obj-type      as character no-undo .
  define variable v-cntxt-obj-code      as integer   no-undo .
  define variable v-cntxt-db-num-obj    as integer   no-undo .
  define variable v-cntxt-is-admin      as logical   no-undo .
define temp-table tt-TrkPump no-undo
  field trk as integer
  field pump as integer
  index pump trk pump.
define variable vss-include-info2 as character format "x(65)" no-undo initial "@(#)$Workfile$ $Revision$".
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
define temp-table tt-shift-diff
  field shift-date  as date      format "99/99/9999"      label "Дата смены"
  field shift-num   as integer   format ">9"              label "№ смены"
  field pump-code   as integer   format ">9"              label "ТРК"
  field nozzle-code as integer   format ">9"              label "№ пистолета"
  field gds-name    as character format "X(22)"           label "Вид топлива"
  field diff        as decimal   format "->>>,>>>,>>9.99" label "Расхождение"
  field description as character format "X(80)"           label "Заключение"
  field obj-type    as character help "not_view"
  field obj-code    as integer   help "not_view"
  field gds-code    as integer   help "not_view"
.
define temp-table tt-revise
  field check-date   as date      format "99/99/9999"      label "Дата"
  field check-time-s as character format "X(8)"            label "Время"
  field pump         as integer   format ">9"              label "ТРК"
  field nozzle       as integer   format ">9"              label "Пистолет"
  field trk-val      as decimal   format "->>>,>>>,>>9.99" label "Показания счетчика ТРК"
  field check-val    as decimal   format "->>>,>>>,>>9.99" label "По чеку"
  field itog         as decimal   format "->>>,>>>,>>9.99" label "Всего по чекам"
  field diff         as decimal   format "->>>,>>>,>>9.99" label "Разница"
  field check-num    as character format "X(12)"           label "Номер чека"
  field check-time   as integer   SERIALIZE-HIDDEN
  index check-dt check-date check-time
  index pump pump nozzle
.
define temp-table tt-for-excel like tt-revise.
define stream prt.
DEFINE BUTTON b-date
     IMAGE-UP FILE "btn-down-arrow":U
     IMAGE-DOWN FILE "btn-down-arrow":U
     IMAGE-INSENSITIVE FILE "btn-down-arrow":U
     LABEL "..."
     SIZE 3.6 BY 1.05.
DEFINE BUTTON b-excel
     LABEL "Сохранить в Excel"
     SIZE 22 BY 1.14.
DEFINE BUTTON b-exit AUTO-GO
     LABEL "Выход"
     SIZE 15 BY 1.14.
DEFINE BUTTON b-trk
     LABEL "Сверка с ТРК"
     SIZE 21 BY 1.14 TOOLTIP "Сверка с ТРК".
DEFINE VARIABLE f-shop AS CHARACTER FORMAT "X(256)":U INITIAL "Все"
     LABEL "АЗК"
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Все"
     DROP-DOWN-LIST
     SIZE 16 BY 1 NO-UNDO.
DEFINE VARIABLE f-date AS DATE FORMAT "99/99/99":U
     LABEL "Дата"
     VIEW-AS FILL-IN
     SIZE 14 BY 1 NO-UNDO.
DEFINE VARIABLE f-notdesc AS LOGICAL INITIAL no
     LABEL "только без заключения"
     VIEW-AS TOGGLE-BOX
     SIZE 30 BY .81 NO-UNDO.
DEFINE QUERY br-shift-diff FOR
      tt-shift-diff SCROLLING.
DEFINE BROWSE br-shift-diff
  QUERY br-shift-diff NO-LOCK DISPLAY
      tt-shift-diff.shift-date
      tt-shift-diff.shift-num
      tt-shift-diff.pump-code
      tt-shift-diff.nozzle-code
      tt-shift-diff.gds-name
      tt-shift-diff.diff
      tt-shift-diff.description
    WITH NO-ROW-MARKERS SEPARATORS SIZE 135.2 BY 20.24 ROW-HEIGHT-CHARS .71 FIT-LAST-COLUMN.
DEFINE FRAME Dialog-Frame
     b-exit AT ROW 1.48 COL 4 WIDGET-ID 2
     b-excel AT ROW 1.48 COL 21 WIDGET-ID 4
     b-trk AT ROW 1.48 COL 118 WIDGET-ID 10
     f-date AT ROW 3.14 COL 10 COLON-ALIGNED WIDGET-ID 6
     b-date AT ROW 3.14 COL 26.2 WIDGET-ID 252
     f-shop AT ROW 3.14 COL 37 COLON-ALIGNED WIDGET-ID 8
     f-notdesc AT ROW 3.24 COL 58.6 WIDGET-ID 254
     br-shift-diff AT ROW 4.57 COL 3.8 WIDGET-ID 200
     SPACE(2.19) SKIP(1.13)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE
         TITLE "Журнал заключений по расхождениям"
         CANCEL-BUTTON b-exit WIDGET-ID 100.
ASSIGN
       FRAME Dialog-Frame:SCROLLABLE       = FALSE.
ON WINDOW-CLOSE OF FRAME Dialog-Frame
DO:
  APPLY "END-ERROR":U TO SELF.
END.
ON CHOOSE OF b-date IN FRAME Dialog-Frame
DO:
  run sel-date in this-procedure (
     input f-date :handle
    ,input ""
  ) .
  assign f-date .
  run Reopen in this-procedure.
END.
ON CHOOSE OF b-excel IN FRAME Dialog-Frame
DO:
  define variable vFile as character no-undo.
  run outToExcel in this-procedure
    (input temp-table tt-shift-diff:handle, "", output vFile).
END.
ON CHOOSE OF b-trk IN FRAME Dialog-Frame
DO:
  if not avail tt-shift-diff then return no-apply.
  define variable vTrkValueBeg as decimal  no-undo.
  define variable vTrkDateBeg  as date     no-undo.
  define variable vTrkTimeBeg  as integer  no-undo.
  define variable vTrkDateEnd  as date     no-undo.
  define variable vTrkTimeEnd  as integer  no-undo.
  define variable vPumpFind    as logical  no-undo init no.
  define buffer pump-atd for ub.pump-atd.
  define buffer buf_tt-shift-diff for tt-shift-diff.
output stream prt to check-trk.txt.
output stream prt close.
  empty temp-table tt-revise.
  empty temp-table tt-for-excel.
  empty temp-table tt-TrkPump.
  run getParams in this-procedure (
     output vTrkValueBeg
    ,output vTrkDateBeg
    ,output vTrkTimeBeg
    ,output vTrkDateEnd
    ,output vTrkTimeEnd
  ) no-error.
  if error-status:error then do:
    message return-value view-as alert-box.
    return no-apply.
  end.
  if can-find (
         first pump-atd no-lock where
               pump-atd.ReferenceTime >= datetime(vTrkDateBeg, vTrkTimeBeg * 1000)
           and pump-atd.ReferenceTime <= datetime(vTrkDateEnd, vTrkTimeEnd * 1000)
           and pump-atd.pump          =  tt-shift-diff.pump-code
           and pump-atd.nozzle        =  tt-shift-diff.nozzle-code
         ) then
  do:
    message
      "Данные по ТРК уже есть в БД." skip
      "Запросить данные повторно?"
      view-as alert-box question buttons yes-no
      update vOK as logical
    .
    vPumpFind = true.
  end.
  if vOK or vPumpFind = false then
  do:
    create tt-TrkPump.
    assign
      tt-TrkPump.trk  = tt-shift-diff.pump-code
      tt-TrkPump.pump = tt-shift-diff.nozzle-code
    .
    if tt-shift-diff.description = "" then
    do:
      for each buf_tt-shift-diff no-lock where
               buf_tt-shift-diff.shift-date  =  tt-shift-diff.shift-date
           and buf_tt-shift-diff.shift-num   =  tt-shift-diff.shift-num
           and buf_tt-shift-diff.pump-code   <> tt-shift-diff.pump-code
           and buf_tt-shift-diff.nozzle-code <> tt-shift-diff.nozzle-code
           and buf_tt-shift-diff.description =  ""
      :
        create tt-TrkPump.
        assign
          tt-TrkPump.trk  = buf_tt-shift-diff.pump-code
          tt-TrkPump.pump = buf_tt-shift-diff.nozzle-code
        .
      end.
    end.
    run str/send-pump.p(
       parparentproc
      ,datetime(vTrkDateBeg, vTrkTimeBeg * 1000)
      ,datetime(vTrkDateEnd, vTrkTimeEnd * 1000)
      ,table tt-TrkPump
      ,false
    ) no-error.
    if error-status:error then
    do:
      message
        "Не удалось загрузить счетчики ТРК" skip
        return-value skip
        error-status:get-message(1)
        view-as alert-box.
      return no-apply.
    end.
    if not can-find (
          first pump-atd no-lock where
                pump-atd.ReferenceTime >= datetime(vTrkDateBeg, vTrkTimeBeg * 1000)
            and pump-atd.ReferenceTime <= datetime(vTrkDateEnd, vTrkTimeEnd * 1000)
             and pump-atd.pump          =  tt-shift-diff.pump-code
             and pump-atd.nozzle        =  tt-shift-diff.nozzle-code
           ) then
    do:
      message
        "Не удалось загрузить счетчики ТРК" skip
      view-as alert-box.
      return no-apply.
    end.
  end.
  run checkTrk in this-procedure (
     input vTrkValueBeg
    ,input vTrkDateBeg
    ,input vTrkTimeBeg
    ,input vTrkDateEnd
    ,input vTrkTimeEnd
  ) no-error.
  if error-status:error then
  do:
    message "Ошибка:" return-value "." view-as alert-box.
    return no-apply.
  end.
  run outTrk2Excel in this-procedure.
END.
ON ALT-CTRL-D OF br-shift-diff IN FRAME Dialog-Frame
DO:
  define buffer shift-diff for ub.shift-diff.
  message "Вы хотите безвозвратно очистить содержимое таблицы?"
    view-as alert-box question buttons yes-no
    update vOK as logical.
  if vOK then
  do:
    for each tt-shift-diff no-lock:
      for first shift-diff exclusive-lock where
                shift-diff.obj-type    = tt-shift-diff.obj-type
            and shift-diff.obj-code    = tt-shift-diff.obj-code
            and shift-diff.shift-date  = tt-shift-diff.shift-date
            and shift-diff.shift-num   = tt-shift-diff.shift-num
            and shift-diff.pump-code   = tt-shift-diff.pump-code
            and shift-diff.nozzle-code = tt-shift-diff.nozzle-code
      :
        delete shift-diff.
      end.
    end.
  end.
  run Reopen in this-procedure.
END.
ON LEAVE OF f-date IN FRAME Dialog-Frame
DO:
  if trim(trim(f-date:screen-value,"/")," ") = "" then
    f-date:screen-value = "".
  assign f-date.
  run Reopen in this-procedure.
END.
ON VALUE-CHANGED OF f-notdesc IN FRAME Dialog-Frame
DO:
  assign f-notdesc.
  run Reopen in this-procedure.
END.
ON VALUE-CHANGED OF f-shop IN FRAME Dialog-Frame
DO:
  assign f-shop.
  run Reopen in this-procedure.
END.
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME Dialog-Frame:PARENT eq ?
THEN FRAME Dialog-Frame:PARENT = ACTIVE-WINDOW.
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
  run getTT    in this-procedure.
  run getShops in this-procedure.
  RUN enable_UI.
  apply "entry":U to br-shift-diff in frame Dialog-Frame.
  if v-cntxt-db-num = 0 then
    disable b-trk with frame Dialog-Frame.
  WAIT-FOR GO OF FRAME Dialog-Frame.
END.
RUN disable_UI.
PROCEDURE checkTrk :
  define input parameter iTrkValueBeg    as decimal   no-undo.
  define input parameter iDateBeg        as date      no-undo.
  define input parameter iTimeBeg        as integer   no-undo.
  define input parameter iDateEnd        as date      no-undo.
  define input parameter iTimeEnd        as integer   no-undo.
  define variable vPrevItog as decimal   no-undo.
  define buffer pump-atd   for ub.pump-atd.
  define buffer chk-doc    for ub.chk-doc.
  define buffer chk-gds    for ub.chk-gds.
  define buffer inkas      for ub.inkas.
  define buffer buf_revise for tt-revise.
  for each pump-atd no-lock where
           pump-atd.pump   = tt-shift-diff.pump-code
       and pump-atd.nozzle = tt-shift-diff.nozzle-code
       and pump-atd.ReferenceTime >= datetime(iDateBeg,iTimeBeg * 1000)
       and pump-atd.ReferenceTime <= datetime(iDateEnd,iTimeEnd * 1000)
  :
    output stream prt to check-trk.txt append.
    put stream prt unformatted
      pump-atd.ReferenceTime " "
      tt-shift-diff.pump-code   format ">9"
      tt-shift-diff.nozzle-code format ">9"
      pump-atd.volume           format ">>>,>>>,>>9.99" skip
      fill("-",25) skip
    .
    output stream prt close.
    create tt-revise.
    assign
      tt-revise.check-date = date(pump-atd.ReferenceTime)
      tt-revise.check-time = mtime(pump-atd.ReferenceTime)
      tt-revise.pump       = pump-atd.pump
      tt-revise.nozzle     = pump-atd.nozzle
      tt-revise.trk-val    = pump-atd.volume
    .
  end.
  for each chk-doc no-lock where
           chk-doc.obj-type   = v-cntxt-obj-type
       and chk-doc.obj-code   = v-cntxt-obj-code
       and chk-doc.shift-date = tt-shift-diff.shift-date
       and chk-doc.shift-num  = tt-shift-diff.shift-num
       and chk-doc.chk-date >= iDateBeg
         and chk-doc.chk-date <= iDateEnd
    ,first inkas no-lock where
           inkas.inkas-code = chk-doc.out-code
       ,each chk-gds no-lock where
             chk-gds.doc-code    = chk-doc.doc-code
         and chk-gds.pump        = tt-shift-diff.pump-code
         and chk-gds.nozzle-code = tt-shift-diff.nozzle-code
  :
    if ((chk-doc.chk-date = iDateBeg and chk-doc.chk-time >= iTimeBeg)
         or chk-doc.chk-date > iDateBeg)
       and
       ((chk-doc.chk-date = iDateEnd and chk-doc.chk-time <= iTimeEnd)
         or chk-doc.chk-date < iDateEnd) then
    do:
      if chk-doc.chk-type = integer('1':U) or
         chk-doc.chk-type = integer('17':U) or
         chk-doc.chk-type = integer('6':U) then
      do:
        output stream prt to check-trk.txt append.
        put stream prt unformatted
          chk-doc.chk-date    format "99/99/9999" " "
          string(chk-doc.chk-time,"HH:MM:SS") " "
          chk-gds.pump        format ">9"
          chk-gds.nozzle-code format ">9" " "
          (if chk-doc.chk-type = integer('1':U) then "Продажа"
           else if chk-doc.chk-type = integer('6':U) then "Возврат"
           else "Тех.пролив") format "X(10)" " "
          chk-doc.doc-code    format "X(20)"
          chk-gds.doc-qnty    format "->>>,>>9.99" skip
          fill("-",25) skip
        .
        output stream prt close.
        create tt-revise.
        assign
          tt-revise.check-date = chk-doc.chk-date
          tt-revise.check-time = chk-doc.chk-time * 1000
          tt-revise.pump       = chk-gds.pump
          tt-revise.nozzle     = chk-gds.nozzle-code
          tt-revise.check-val  = chk-gds.doc-qnty
          tt-revise.check-num  = chk-doc.doc-code
        .
      end.
    end.
  end.
  for each tt-revise
      by tt-revise.check-date by tt-revise.check-time
  :
    if tt-revise.trk-val = 0 then
    do:
      find first buf_revise no-lock where
        rowid(buf_revise) = rowid(tt-revise).
      find prev buf_revise no-lock use-index check-dt no-error.
      if avail buf_revise
      then do:
        tt-revise.trk-val = buf_revise.trk-val.
      end.
      else do:
        find first buf_revise no-lock where
          rowid(buf_revise) = rowid(tt-revise).
        find next buf_revise no-lock use-index check-dt no-error.
        if avail buf_revise then
          tt-revise.trk-val = buf_revise.trk-val.
      end.
    end.
    assign
      tt-revise.itog         = vPrevItog + tt-revise.check-val
      tt-revise.diff         = tt-revise.trk-val - iTrkValueBeg - tt-revise.itog
      vPrevItog              = tt-revise.itog
      tt-revise.check-time-s = string(int(truncate(tt-revise.check-time / 1000,0)),"HH:MM:SS")
    no-error.
    if error-status:error then
      return error error-status:get-message(1).
  end.
END PROCEDURE.
PROCEDURE disable_UI :
  HIDE FRAME Dialog-Frame.
END PROCEDURE.
PROCEDURE enable_UI :
  DISPLAY f-date f-shop f-notdesc
      WITH FRAME Dialog-Frame.
  ENABLE b-exit b-excel b-trk f-date b-date f-shop f-notdesc br-shift-diff
      WITH FRAME Dialog-Frame.
  OPEN QUERY br-shift-diff FOR EACH tt-shift-diff NO-LOCK INDEXED-REPOSITION.
END PROCEDURE.
PROCEDURE getControlValueTime :
  define input  parameter iRvsCode        as character no-undo.
  define output parameter oTrkValue       as decimal   no-undo.
  define output parameter oDate           as date      no-undo.
  define output parameter oTime           as integer   no-undo.
  define variable vRvsControl        as character no-undo.
  define buffer rvs-doc       for ub.rvs-doc.
  define buffer rvs-line-pump for ub.rvs-line-pump.
  find first rvs-doc no-lock where
             rvs-doc.rvs-code = iRvsCode
       no-error.
  if num-entries(rvs-doc.ps,"№") = 2 then
  do:
    vRvsControl = right-trim(trim(entry(2,rvs-doc.ps,"№")),".").
    if vRvsControl <> "" then
    do:
      for first rvs-doc no-lock where
                rvs-doc.rvs-code = vRvsControl
         ,first rvs-line-pump no-lock where
                rvs-line-pump.rvs-code    = rvs-doc.rvs-code
            and rvs-line-pump.pump-code   = tt-shift-diff.pump-code
            and rvs-line-pump.nozzle-code = tt-shift-diff.nozzle-code
      :
        assign
          oTrkValue = rvs-line-pump.state-el-cnt
          oDate     = rvs-doc.fact-date
          oTime     = rvs-doc.fact-time
        .
      end.
    end.
  end.
END PROCEDURE.
PROCEDURE getParams :
  define output parameter oTrkValueBeg    as decimal   no-undo.
  define output parameter oDateBeg        as date      no-undo.
  define output parameter oTimeBeg        as integer   no-undo.
  define output parameter oDateEnd        as date      no-undo.
  define output parameter oTimeEnd        as integer   no-undo.
  define variable vPrevShiftDate  as date      no-undo.
  define variable vPrevShiftNum   as integer   no-undo.
  define variable vRvsCode        as character no-undo.
  define variable vTrkValueEnd    as decimal   no-undo.
  define buffer rbs-doc       for ub.rvs-doc.
  define buffer rbs-line-pump for ub.rvs-line-pump.
  define buffer pump-atd for ub.pump-atd.
  run getPrevShift in this-procedure (
     input v-cntxt-obj-type
    ,input v-cntxt-obj-code
    ,input tt-shift-diff.shift-date
    ,input tt-shift-diff.shift-num
    ,output vPrevShiftDate
    ,output vPrevShiftNum
  ).
  if vPrevShiftDate <> ? then
  do:
    run getValueTrk in this-procedure (
       input v-cntxt-obj-type
      ,input v-cntxt-obj-code
      ,input vPrevShiftDate
      ,input vPrevShiftNum
      ,input tt-shift-diff.pump-code
      ,input tt-shift-diff.nozzle-code
      ,output oTrkValueBeg
      ,output vRvsCode
    ).
    run getControlValueTime in this-procedure (
       input vRvsCode
      ,output oTrkValueBeg
      ,output oDateBeg
      ,output oTimeBeg
    ).
  end.
  if oDateBeg = ? then
  do:
    return error
      substitute("Не найдена контрольная сверка для сменной сверки &1 предыдущей смены.", vRvsCode).
  end.
  run getValueTrk in this-procedure (
     input v-cntxt-obj-type
    ,input v-cntxt-obj-code
    ,input tt-shift-diff.shift-date
    ,input tt-shift-diff.shift-num
    ,input tt-shift-diff.pump-code
    ,input tt-shift-diff.nozzle-code
    ,output vTrkValueEnd
    ,output vRvsCode
  ).
  run getControlValueTime in this-procedure (
     input vRvsCode
    ,output vTrkValueEnd
    ,output oDateEnd
    ,output oTimeEnd
  ).
  if oDateBeg = ? then
  do:
    return error
      substitute("Не найдена контрольная сверка для сменной сверки &1 анализируемой смену.", vRvsCode).
  end.
  output stream prt to check-trk.txt append.
  put stream prt unformatted
    tt-shift-diff.shift-date format "99/99/9999" "/"
    string(tt-shift-diff.shift-num) skip
    string(tt-shift-diff.pump-code) " " string(tt-shift-diff.nozzle-code) skip
    oTrkValueBeg skip
    datetime(oDateBeg, oTimeBeg * 1000) skip
    datetime(oDateEnd, oTimeEnd * 1000) skip
    fill("-",25) skip
  .
  output stream prt close.
  return.
END PROCEDURE.
PROCEDURE getShops :
define buffer shop for ub.shop.
for each shop no-lock:
  f-shop:add-last(string(shop.obj-code)) in frame Dialog-Frame.
end.
END PROCEDURE.
PROCEDURE getTitle :
  define output parameter oTitle as character no-undo.
  define variable v-host-code    as integer no-undo.
  define variable v-host-name    as character no-undo.
  define variable v-obj-name     as character no-undo.
  define variable vPrevShiftDate as date      no-undo.
  define variable vPrevShiftNum  as integer   no-undo.
  define buffer rbs-doc       for ub.rvs-doc.
  define buffer rbs-line-pump for ub.rvs-line-pump.
  define buffer pump-atd for ub.pump-atd.
  define buffer buf_clients for ub.clients.
  find first buf_clients no-lock where
             buf_clients.obj-type = v-cntxt-obj-type
         and buf_clients.obj-code = v-cntxt-obj-code
  .
  v-obj-name = buf_clients.obj-name.
define variable vss-include-info3 as character format "x(65)" no-undo initial "@(#)$Workfile$ $Revision$".
if (valid-handle(g#library) <> true) then do:   run gbl/library.p persistent no-error .   if error-status :error or (valid-handle(g#library) <> true) then do:     message       "Error starting library.p" skip       g#library skip       g#library :type skip       g#library :file-name skip       error-status :get-message(1) skip       return-value skip       view-as alert-box error .     stop .   end. end. run hostcode in g#library
  (input  v-cntxt-obj-type
  ,input  v-cntxt-obj-code
  ,output v-host-code
  )  .
  find first buf_clients no-lock where
             buf_clients.obj-type = 'орг':U
         and buf_clients.obj-code = v-host-code
  .
  v-host-name = buf_clients.obj-name.
  run getPrevShift in this-procedure (
     input v-cntxt-obj-type
    ,input v-cntxt-obj-code
    ,input tt-shift-diff.shift-date
    ,input tt-shift-diff.shift-num
    ,output vPrevShiftDate
    ,output vPrevShiftNum
  ).
oTitle = substitute(
'<b>По фирме: &2</b>&1~
<span>Выбор объекта: &3</span>&1~
<span>Cмена № &4 от &5<span>&1~
<span>Выбор ТРК: &6</span>&1~
<span>Выбор пистолета: &7</span>'
  ,"<br>"
  ,v-host-name
  ,v-obj-name
  ,tt-shift-diff.shift-num
  ,string(tt-shift-diff.shift-date,"99.99.9999")
  ,tt-shift-diff.pump-code
  ,tt-shift-diff.nozzle-code
).
END PROCEDURE.
PROCEDURE getTT :
  define variable vBuffer   as handle    no-undo.
  define variable vBufferTT as handle    no-undo.
  define variable vQuery    as handle    no-undo.
  define variable vWhere    as character no-undo.
  empty temp-table tt-shift-diff.
  create buffer vBufferTT for table "tt-shift-diff".
  create buffer vBuffer   for table "shift-diff".
  create query vQuery.
  vWhere = substitute ("&1.&2 = '&3'",vBuffer:name, "obj-type", 'маг':U).
  if f-shop <> "Все"
  then do:
    vWhere =  vWhere + " and " + substitute ("&1.&2 = &3",vBuffer:name, "obj-code", f-shop).
  end.
  if f-date <> ?
  then do:
    if vWhere ne "" then vWhere = vWhere + " and ".
    vWhere =  vWhere + substitute ("&1.&2 = &3",vBuffer:name, "shift-date", date(f-date)).
  end.
  if f-notdesc = true
  then do:
     if vWhere ne "" then vWhere = vWhere + " and ".
     vWhere =  vWhere + substitute ("&1.&2 = '&3'",vBuffer:name, "description", "").
  end.
  do transaction:
   vQuery:set-buffers(vBuffer).
   vQuery:query-prepare("preselect EACH " + vBuffer:name + " where " + vWhere + " no-lock").
   vQuery:query-open().
   vQuery:get-first().
   do while vBuffer:available:
      vBufferTT:buffer-create().
      vBufferTT:buffer-copy(vBuffer).
      vQuery:get-next().
   end.
   vQuery:query-close().
   delete object vQuery.
   delete object vBuffer.
   delete object vBufferTT.
 end.
END PROCEDURE.
PROCEDURE outToExcel :
  define input  parameter iTT    as handle    no-undo.
  define input  parameter iTitle as character no-undo.
  define output parameter oFile  as character no-undo.
  define variable vOK       as logical   no-undo.
  define variable vFileName as character no-undo.
  system-dialog get-file        vFileName
              title             "Сохранить как"
              filters           "Файл Excel (*.xls)" "*.xls"
              ask-overwrite
              create-test-file
              save-as
              use-filename
              default-extension "txt"
              update            vOK
  .
  if vOK <> yes then return.
  vFileName = trim(vFileName).
  if index(vFileName," ") > 0 then
  do:
  message "Имя файла не может содержать пробелы."
      view-as alert-box.
  return no-apply.
  end.
  define variable exlim as class ibs.th.bge.execlimpexp no-undo.
  exlim = new ibs.th.bge.execlimpexp ().
  entry(2,vFileName,".")  = "".
  exlim:expToExcel(iTT, vFileName + "html", iTitle ).
  delete object exlim.
  oFile = vFileName + "xlsx".
  if search(oFile) = ? then
    message "Неизвестная ошибка при выгрузке." view-as alert-box.
END PROCEDURE.
PROCEDURE outTrk2Excel :
define variable vFile     as character no-undo.
define variable vTitle    as character no-undo.
define variable vExcelApp as component-handle no-undo.
output stream prt to check-trk.txt append.
for each tt-revise no-lock
    by tt-revise.check-date
    by tt-revise.check-time
:
  create tt-for-excel.
  buffer-copy tt-revise to tt-for-excel.
  put stream prt unformatted
    tt-for-excel.check-date format "99/99/9999" " "
    tt-for-excel.check-time-s format "X(8)" " "
    tt-for-excel.pump format ">9" " "
    tt-for-excel.nozzle format ">9" " "
    tt-for-excel.trk-val format "->>>,>>>,>>9.99" " "
    tt-for-excel.check-val format "->>>,>>>,>>9.99" " "
    tt-for-excel.itog format "->>>,>>>,>>9.99" " "
    tt-for-excel.diff format "->>>,>>>,>>9.99" " "
    tt-for-excel.check-num format "X(12)" skip
  .
end.
output stream prt close.
run getTitle in this-procedure (output vTitle).
run outToExcel in this-procedure
  (input temp-table tt-for-excel:handle, input vTitle, output vFile).
if vFile <> "" and search(vFile) <> ? then do:
  create "Excel.Application":U vExcelApp no-error.
  if error-status :error then do:
    message "Не удалось открыть выгруженный файл" vFile "." view-as alert-box.
  end.
  else do:
    vExcelApp:Workbooks:Open(vFile).
    vExcelApp:Visible = TRUE.
    release object vExcelApp.
  end.
end.
END PROCEDURE.
PROCEDURE Reopen :
do with frame Dialog-Frame:
  close query br-shift-diff.
  run getTT    in this-procedure.
  OPEN QUERY br-shift-diff FOR EACH tt-shift-diff NO-LOCK INDEXED-REPOSITION.
  if can-find(first tt-shift-diff) then
  do:
    reposition br-shift-diff to row 1.
    apply "entry":U to br-shift-diff.
  end.
end.
END PROCEDURE.
