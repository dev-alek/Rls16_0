define input  parameter parparentproc as handle    no-undo .
define variable vss-revision    as character no-undo init "$Revision$":U .
define variable vss-author      as character no-undo init "$Author$":U .
define variable vss-date        as character no-undo init "$Date$":U .
define variable vss-workfile    as character no-undo init "$Workfile$":U .
define variable vss-archive     as character no-undo init "$Archive$":U .
define variable vss-description as character no-undo init "Синхронизация счетчиков документов".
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
DEFINE BUTTON b-cancel AUTO-END-KEY
     LABEL "Отмена"
     SIZE 15 BY 1.14
     BGCOLOR 8 .
DEFINE BUTTON b-ok AUTO-GO
     LABEL "Ввод"
     SIZE 15 BY 1.14
     BGCOLOR 8 .
DEFINE VARIABLE f-chk-doc AS INTEGER FORMAT ">>>>>>>>>9":U INITIAL 0
     LABEL "Чеки"
     VIEW-AS FILL-IN
     SIZE 14 BY 1 NO-UNDO.
DEFINE VARIABLE f-chk-doc-cur AS INTEGER FORMAT ">>>>>>>>>9":U INITIAL 0
     LABEL "(Текущее значение"
     VIEW-AS FILL-IN
     SIZE 14 BY 1 NO-UNDO.
DEFINE VARIABLE f-fin-doc AS INTEGER FORMAT ">>>>>>>>>9":U INITIAL 0
     LABEL "Кассовые ордера"
     VIEW-AS FILL-IN
     SIZE 14 BY 1 NO-UNDO.
DEFINE VARIABLE f-fin-doc-cur AS INTEGER FORMAT ">>>>>>>>>9":U INITIAL 0
     LABEL "(Текущее значение"
     VIEW-AS FILL-IN
     SIZE 14 BY 1 NO-UNDO.
DEFINE VARIABLE f-order-code AS INTEGER FORMAT ">>>>>>>>>9":U INITIAL 0
     LABEL "Заказы"
     VIEW-AS FILL-IN
     SIZE 14 BY 1 NO-UNDO.
DEFINE VARIABLE f-order-code-cur AS INTEGER FORMAT ">>>>>>>>>9":U INITIAL 0
     LABEL "(Текущее значение"
     VIEW-AS FILL-IN
     SIZE 14 BY 1 NO-UNDO.
DEFINE VARIABLE f-trn-doc AS INTEGER FORMAT ">>>>>>>>>9":U INITIAL 0
     LABEL "Складские док-ты/Сверки"
     VIEW-AS FILL-IN
     SIZE 14 BY 1 NO-UNDO.
DEFINE VARIABLE f-trn-doc-cur AS INTEGER FORMAT ">>>>>>>>>9":U INITIAL 0
     LABEL "(Текущее значение"
     VIEW-AS FILL-IN
     SIZE 14 BY 1 NO-UNDO.
DEFINE FRAME Dialog-Frame
     b-ok AT ROW 1.24 COL 2
     b-cancel AT ROW 1.24 COL 17
     f-trn-doc AT ROW 3 COL 27 COLON-ALIGNED WIDGET-ID 2
     f-trn-doc-cur AT ROW 3 COL 64 COLON-ALIGNED WIDGET-ID 12
     f-chk-doc AT ROW 4.52 COL 27 COLON-ALIGNED WIDGET-ID 6
     f-chk-doc-cur AT ROW 4.52 COL 64 COLON-ALIGNED WIDGET-ID 16
     f-fin-doc AT ROW 6 COL 27 COLON-ALIGNED WIDGET-ID 8
     f-fin-doc-cur AT ROW 6 COL 64 COLON-ALIGNED WIDGET-ID 18
     f-order-code AT ROW 7.43 COL 27 COLON-ALIGNED WIDGET-ID 32
     f-order-code-cur AT ROW 7.43 COL 64 COLON-ALIGNED WIDGET-ID 34
     ")" VIEW-AS TEXT
          SIZE 2.6 BY .62 AT ROW 6 COL 80 WIDGET-ID 30
     ")" VIEW-AS TEXT
          SIZE 2.6 BY .62 AT ROW 4.52 COL 80 WIDGET-ID 28
     ")" VIEW-AS TEXT
          SIZE 2.6 BY .62 AT ROW 3 COL 80 WIDGET-ID 26
     ")" VIEW-AS TEXT
          SIZE 2.6 BY .62 AT ROW 7.43 COL 80 WIDGET-ID 36
     SPACE(0.99) SKIP(1.04)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE
         TITLE "Синхронизация счетчиков документов"
         DEFAULT-BUTTON b-ok CANCEL-BUTTON b-cancel WIDGET-ID 100.
ASSIGN
       FRAME Dialog-Frame:SCROLLABLE       = FALSE
       FRAME Dialog-Frame:HIDDEN           = TRUE.
ON WINDOW-CLOSE OF FRAME Dialog-Frame
DO:
  APPLY "END-ERROR":U TO SELF.
END.
ON CHOOSE OF b-ok IN FRAME Dialog-Frame
DO:
  define buffer bf_order for ub.order-doc.
  assign
    f-trn-doc
    f-chk-doc
    f-fin-doc
    f-order-code
  .
  if f-trn-doc > 0 then current-value(s-trn-doc)  = f-trn-doc .
  if f-chk-doc > 0 then current-value(s-chk)      = f-chk-doc .
  if f-fin-doc > 0 then current-value(s-fin-doc)  = f-fin-doc .
  if f-order-code > 0 then do:
     find first bf_order where
                bf_order.doc-code >= f-order-code
            and bf_order.db-num  = v-cntxt-db-num
        no-lock no-error.
     if not available bf_order
     then
        current-value(s-order-code, ub)  = f-order-code .
     else do:
        MESSAGE "Введено некорректное значение"
          VIEW-AS ALERT-BOX.
        return no-apply.
     end.
  end.
END.
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME Dialog-Frame:PARENT eq ?
THEN FRAME Dialog-Frame:PARENT = ACTIVE-WINDOW.
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
  assign
    f-trn-doc-cur = current-value(s-trn-doc)
    f-chk-doc-cur = current-value(s-chk)
    f-fin-doc-cur = current-value(s-fin-doc)
    f-order-code-cur = current-value(s-order-code, ub)
  .
  RUN enable_UI.
  WAIT-FOR GO OF FRAME Dialog-Frame.
END.
RUN disable_UI.
PROCEDURE disable_UI :
  HIDE FRAME Dialog-Frame.
END PROCEDURE.
PROCEDURE enable_UI :
  DISPLAY f-trn-doc f-trn-doc-cur f-chk-doc f-chk-doc-cur f-fin-doc
          f-fin-doc-cur f-order-code f-order-code-cur
      WITH FRAME Dialog-Frame.
  ENABLE b-ok b-cancel f-trn-doc f-trn-doc-cur f-chk-doc f-chk-doc-cur
         f-fin-doc f-fin-doc-cur f-order-code f-order-code-cur
      WITH FRAME Dialog-Frame.
  VIEW FRAME Dialog-Frame.
END PROCEDURE.
