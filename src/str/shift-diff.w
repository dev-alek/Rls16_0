&ANALYZE-SUSPEND _VERSION-NUMBER AB_v10r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Dialog-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Dialog-Frame 
DEFINE INPUT PARAMETER parparentproc AS WIDGET-HANDLE NO-UNDO .
DEFINE VARIABLE vss-revision    AS CHARACTER NO-UNDO INIT "$Revision: d3f7ea4aa09e, 3307, rls $":U .
DEFINE VARIABLE vss-author      AS CHARACTER NO-UNDO INIT "$Author: DRuban $":U .
DEFINE VARIABLE vss-date        AS CHARACTER NO-UNDO INIT "$Date: 2023/05/19 13:37:07 $":U .
DEFINE VARIABLE vss-workfile    AS CHARACTER NO-UNDO INIT "$Workfile: g-TSDVersion.p $":U .
DEFINE VARIABLE vss-archive     AS CHARACTER NO-UNDO INIT "$Archive: rep/g-TSDVersion.p $":U .
DEFINE VARIABLE vss-description AS CHARACTER NO-UNDO INIT "Отчет по версионности ТСД".

{ cmp\vssrevis.i }

{ cmp\str-glbl.i }
{ cmp\library.i }
{ gbl\sel-date.i }
{ bge\shift-diff-prev.i }
{ gbl\getcntxt.i def }
{ str\trkpump.i}

{ gbl\getcntxt.i get }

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

&scoped-define PRT_OPEN  output stream prt to check-trk.txt
&scoped-define PRT_CLOSE output stream prt close
&scoped-define PRT_PUT   put stream prt unformatted

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Dialog-Box
&Scoped-define DB-AWARE no

/* Name of designated FRAME-NAME and/or first browse and/or first query */
&Scoped-define FRAME-NAME Dialog-Frame
&Scoped-define BROWSE-NAME br-shift-diff

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES tt-shift-diff

/* Definitions for BROWSE br-shift-diff                                 */
&Scoped-define FIELDS-IN-QUERY-br-shift-diff tt-shift-diff.shift-date tt-shift-diff.shift-num tt-shift-diff.pump-code tt-shift-diff.nozzle-code tt-shift-diff.gds-name tt-shift-diff.diff tt-shift-diff.description   
&Scoped-define ENABLED-FIELDS-IN-QUERY-br-shift-diff   
&Scoped-define SELF-NAME br-shift-diff
&Scoped-define QUERY-STRING-br-shift-diff FOR EACH tt-shift-diff NO-LOCK INDEXED-REPOSITION
&Scoped-define OPEN-QUERY-br-shift-diff OPEN QUERY {&SELF-NAME} FOR EACH tt-shift-diff NO-LOCK INDEXED-REPOSITION.
&Scoped-define TABLES-IN-QUERY-br-shift-diff tt-shift-diff
&Scoped-define FIRST-TABLE-IN-QUERY-br-shift-diff tt-shift-diff


/* Definitions for DIALOG-BOX Dialog-Frame                              */
&Scoped-define OPEN-BROWSERS-IN-QUERY-Dialog-Frame ~
    ~{&OPEN-QUERY-br-shift-diff}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS b-exit b-excel b-trk f-date b-date f-shop ~
f-notdesc br-shift-diff 
&Scoped-Define DISPLAYED-OBJECTS f-date f-shop f-notdesc 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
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

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY br-shift-diff FOR 
      tt-shift-diff SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE br-shift-diff
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS br-shift-diff Dialog-Frame _FREEFORM
  QUERY br-shift-diff NO-LOCK DISPLAY
      tt-shift-diff.shift-date
      tt-shift-diff.shift-num
      tt-shift-diff.pump-code
      tt-shift-diff.nozzle-code
      tt-shift-diff.gds-name
      tt-shift-diff.diff
      tt-shift-diff.description
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 135.2 BY 20.24 ROW-HEIGHT-CHARS .71 FIT-LAST-COLUMN.


/* ************************  Frame Definitions  *********************** */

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


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: Dialog-Box
   Allow: Basic,Browse,DB-Fields,Query
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Dialog-Frame
   FRAME-NAME                                                           */
/* BROWSE-TAB br-shift-diff f-notdesc Dialog-Frame */
ASSIGN 
       FRAME Dialog-Frame:SCROLLABLE       = FALSE.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE br-shift-diff
/* Query rebuild information for BROWSE br-shift-diff
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH tt-shift-diff NO-LOCK INDEXED-REPOSITION.
     _END_FREEFORM
     _Options          = "NO-LOCK INDEXED-REPOSITION"
     _Where[1]         = "obj-type = v-cntxt-obj-type and
obj-code = v-cntxt-obj-code and 
(if f-date = ? then true else shift-date = f-date)
and
(if f-shop = ""Все"" then true else obj-code = integer(f-shop))"
     _Query            is OPENED
*/  /* BROWSE br-shift-diff */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Dialog-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Dialog-Frame Dialog-Frame
ON WINDOW-CLOSE OF FRAME Dialog-Frame /* Журнал заключений по расхождениям */
DO:
  APPLY "END-ERROR":U TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME b-date
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL b-date Dialog-Frame
ON CHOOSE OF b-date IN FRAME Dialog-Frame /* ... */
DO:
  run sel-date in this-procedure (
     input f-date :handle
    ,input ""
  ) .
  
  assign f-date .  
  run Reopen in this-procedure.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME b-excel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL b-excel Dialog-Frame
ON CHOOSE OF b-excel IN FRAME Dialog-Frame /* Сохранить в Excel */
DO:
  define variable vFile as character no-undo.
  
  run outToExcel in this-procedure 
    (input temp-table tt-shift-diff:handle, "", output vFile).
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME b-trk
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL b-trk Dialog-Frame
ON CHOOSE OF b-trk IN FRAME Dialog-Frame /* Сверка с ТРК */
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

{&PRT_OPEN}.
{&PRT_CLOSE}.
  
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
    /* Если заключение не известно, то запрашиваем показания счетчиков */
    /* и по остальным пистолета без заключения за эту смену            */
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

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME br-shift-diff
&Scoped-define SELF-NAME br-shift-diff
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL br-shift-diff Dialog-Frame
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

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME f-date
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL f-date Dialog-Frame
ON LEAVE OF f-date IN FRAME Dialog-Frame /* Дата */
DO:
  
  if trim(trim(f-date:screen-value,"/")," ") = "" then
    f-date:screen-value = "".
  assign f-date.
  
  run Reopen in this-procedure.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME f-notdesc
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL f-notdesc Dialog-Frame
ON VALUE-CHANGED OF f-notdesc IN FRAME Dialog-Frame /* только без заключения */
DO:
  assign {&self-name}.
  run Reopen in this-procedure.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME f-shop
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL f-shop Dialog-Frame
ON VALUE-CHANGED OF f-shop IN FRAME Dialog-Frame /* АЗК */
DO:
  assign f-shop.
  run Reopen in this-procedure.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Dialog-Frame 


/* ***************************  Main Block  *************************** */

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.


/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
  run getTT    in this-procedure.
  run getShops in this-procedure.
  
  RUN enable_UI.
  
  apply "entry":U to br-shift-diff in frame {&frame-name}.
  if v-cntxt-db-num = 0 then
    disable b-trk with frame {&frame-name}.
  WAIT-FOR GO OF FRAME {&FRAME-NAME}.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE checkTrk Dialog-Frame 
PROCEDURE checkTrk :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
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
    {&PRT_OPEN} append.
    {&PRT_PUT}
      pump-atd.ReferenceTime " "
      tt-shift-diff.pump-code   format ">9"
      tt-shift-diff.nozzle-code format ">9"
      pump-atd.volume           format ">>>,>>>,>>9.99" skip
      fill("-",25) skip
    .
    {&PRT_CLOSE}.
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
      if chk-doc.chk-type = integer({&rcpt-sale}) or 
         chk-doc.chk-type = integer({&rcpt-tech-refuell}) or
         chk-doc.chk-type = integer({&rcpt-return}) then
      do:
        {&PRT_OPEN} append.
        {&PRT_PUT}
          chk-doc.chk-date    format "99/99/9999" " "
          string(chk-doc.chk-time,"HH:MM:SS") " "
          chk-gds.pump        format ">9"
          chk-gds.nozzle-code format ">9" " "
          (if chk-doc.chk-type = integer({&rcpt-sale}) then "Продажа"
           else if chk-doc.chk-type = integer({&rcpt-return}) then "Возврат"
           else "Тех.пролив") format "X(10)" " "
          chk-doc.doc-code    format "X(20)"
          chk-gds.doc-qnty    format "->>>,>>9.99" skip
          fill("-",25) skip
        .
        {&PRT_CLOSE}.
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

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI Dialog-Frame  _DEFAULT-DISABLE
PROCEDURE disable_UI :
/*------------------------------------------------------------------------------
  Purpose:     DISABLE the User Interface
  Parameters:  <none>
  Notes:       Here we clean-up the user-interface by deleting
               dynamic widgets we have created and/or hide 
               frames.  This procedure is usually called when
               we are ready to "clean-up" after running.
------------------------------------------------------------------------------*/
  /* Hide all frames. */
  HIDE FRAME Dialog-Frame.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI Dialog-Frame  _DEFAULT-ENABLE
PROCEDURE enable_UI :
/*------------------------------------------------------------------------------
  Purpose:     ENABLE the User Interface
  Parameters:  <none>
  Notes:       Here we display/view/enable the widgets in the
               user-interface.  In addition, OPEN all queries
               associated with each FRAME and BROWSE.
               These statements here are based on the "Other 
               Settings" section of the widget Property Sheets.
------------------------------------------------------------------------------*/
  DISPLAY f-date f-shop f-notdesc 
      WITH FRAME Dialog-Frame.
  ENABLE b-exit b-excel b-trk f-date b-date f-shop f-notdesc br-shift-diff 
      WITH FRAME Dialog-Frame.
  {&OPEN-BROWSERS-IN-QUERY-Dialog-Frame}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE getControlValueTime Dialog-Frame 
PROCEDURE getControlValueTime :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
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
  /* По сменной сверке вычисляем контрольную */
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

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE getParams Dialog-Frame 
PROCEDURE getParams :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
  /* Возвращает начальной значение счетчика и временной интервал */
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
  
  /* ищем предыдущую смену */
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
    /* Получаем сменную сверку предыдущей смены */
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

  /* Получаем сменную сверку текущей смены */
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

  {&PRT_OPEN} append.
  {&PRT_PUT}
    tt-shift-diff.shift-date format "99/99/9999" "/" 
    string(tt-shift-diff.shift-num) skip
    string(tt-shift-diff.pump-code) " " string(tt-shift-diff.nozzle-code) skip
    oTrkValueBeg skip
    datetime(oDateBeg, oTimeBeg * 1000) skip
    datetime(oDateEnd, oTimeEnd * 1000) skip
    fill("-",25) skip
  .
  {&PRT_CLOSE}.

  return.
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE getShops Dialog-Frame 
PROCEDURE getShops :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
define buffer shop for ub.shop.

for each shop no-lock:
  f-shop:add-last(string(shop.obj-code)) in frame {&frame-name}.       
end.



END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE getTitle Dialog-Frame 
PROCEDURE getTitle :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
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

  { gbl/hostcode.i
    v-cntxt-obj-type
    v-cntxt-obj-code
    v-host-code
  }

  /*Своя фирма*/
  find first buf_clients no-lock where 
             buf_clients.obj-type = {&cmp}
         and buf_clients.obj-code = v-host-code
  .
  v-host-name = buf_clients.obj-name.

  /* ищем предыдущую смену */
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

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE getTT Dialog-Frame 
PROCEDURE getTT :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
  define variable vBuffer   as handle    no-undo.
  define variable vBufferTT as handle    no-undo.
  define variable vQuery    as handle    no-undo.
  define variable vWhere    as character no-undo.

  empty temp-table tt-shift-diff.

  create buffer vBufferTT for table "tt-shift-diff".
  create buffer vBuffer   for table "shift-diff".
  create query vQuery.

  vWhere = substitute ("&1.&2 = '&3'",vBuffer:name, "obj-type", {&shop}).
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

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE outToExcel Dialog-Frame 
PROCEDURE outToExcel :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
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

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE outTrk2Excel Dialog-Frame 
PROCEDURE outTrk2Excel :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
define variable vFile     as character no-undo.
define variable vTitle    as character no-undo.
define variable vExcelApp as component-handle no-undo.

{&PRT_OPEN} append.
/* пересортируем данные для вывода */
for each tt-revise no-lock
    by tt-revise.check-date 
    by tt-revise.check-time
:
  create tt-for-excel.  
  buffer-copy tt-revise to tt-for-excel.
  {&PRT_PUT}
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
{&PRT_CLOSE}.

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

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE Reopen Dialog-Frame 
PROCEDURE Reopen :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
do with frame {&frame-name}:
  close query br-shift-diff.
  run getTT    in this-procedure.
  {&OPEN-BROWSERS-IN-QUERY-Dialog-Frame}
  
  if can-find(first tt-shift-diff) then
  do:
    reposition br-shift-diff to row 1.
    apply "entry":U to br-shift-diff.
  end.
end.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

