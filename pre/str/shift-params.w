define input parameter p-obj-type as character no-undo .
define input parameter p-obj-code as integer no-undo .
define input parameter p-shift-date like ub.shift-obj.shift-date no-undo .
define input parameter p-shift-num like ub.shift-obj.shift-num no-undo .
define input parameter p-shift-name like ub.shift-obj.shift-name no-undo .
define buffer buf_reportShift for ub.reportShift .
define buffer buf_report      for ub.reportShift .
define new global shared variable g#language as character no-undo .
if g#language <> '' and g#language <> 'rus':U then do:
  undo, return error substitute( '&1. incorrect language&2str-glbl: rus&2db: &3':U, this-procedure :file-name, chr(10), g#language  ).
end.
procedure proc-alt-shift-f2:
  if not ibs.th.gbl.gbl-var:rcode
then
  run gbl\inidebug.p .
end.
procedure proc-alt-shift-f3:
  run gbl/prvssinf.p
    ( input this-procedure
    ) .
end.
define variable v-inform-launched as logical no-undo initial false .
procedure proc-alt-shift-f4:
  define variable v-action as character no-undo .
  if v-inform-launched = false then do:
    assign
      v-inform-launched = true
    .
    run gbl/d-inform.w
      (  input self
      ,  input this-procedure
      , output v-action
      ) no-error .
    run gbl/infrmact.p (input self, input this-procedure, input v-action) no-error .
    assign
      v-inform-launched = false
    .
  end.
end.
procedure proc-alt-f1:
  run gbl/corrhelp.p
    (input this-procedure
    ) .
end .
on alt-shift-f2 anywhere do:
  run proc-alt-shift-f2.
end.
on alt-shift-f3 anywhere do:
  run proc-alt-shift-f3 in this-procedure .
end.
on alt-shift-f4 anywhere do:
  run proc-alt-shift-f4 in this-procedure.
end.
on alt-f1 anywhere do:
  run proc-alt-f1 in this-procedure .
end.
DEFINE BUTTON b-quit AUTO-END-KEY
    LABEL "&Выход"
    SIZE 10 BY 1 TOOLTIP "Выход"
    BGCOLOR 8 .
DEFINE VARIABLE Dev-paid-trans AS CHARACTER
    VIEW-AS FILL-IN
    SIZE 8.5 BY 1
    NO-UNDO.
DEFINE VARIABLE mLitr AS CHARACTER FORMAT "X(2)" INITIAL "л."
    VIEW-AS TEXT
    SIZE 3 BY 1
    NO-UNDO.
DEFINE VARIABLE f-shift        AS CHARACTER FORMAT "X(256)":U INITIAL "Смена: 19/08/2024 Номер: 1 Порядок: 1"
    VIEW-AS FILL-IN
    SIZE 39.5 BY 1 NO-UNDO.
DEFINE VARIABLE id-check       AS CHARACTER  FORMAT "X(38)"
    VIEW-AS FILL-IN
    SIZE 40 BY 1
    NO-UNDO.
DEFINE VARIABLE id-shift       AS CHARACTER FORMAT "X(38)"
    VIEW-AS FILL-IN
    SIZE 40 BY 1
    NO-UNDO.
DEFINE VARIABLE Prc-dev-mass   AS CHARACTER
    VIEW-AS FILL-IN
    SIZE 8.5 BY 1
    NO-UNDO.
DEFINE VARIABLE mPerc AS CHARACTER FORMAT "X(2)" INITIAL "%"
    VIEW-AS TEXT
    SIZE 3 BY 1
    NO-UNDO.
DEFINE RECTANGLE RECT-1
    EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL
    SIZE 80 BY 7.75.
DEFINE FRAME Dialog-Frame
    b-quit AT ROW 1 COL 1 WIDGET-ID 24
    f-shift AT ROW 1 COL 12 COLON-ALIGNED NO-LABEL WIDGET-ID 4
    "Процент допустимого отклонения массы топлива" VIEW-AS TEXT
    SIZE 45 BY 1 AT ROW 3 COL 2.5 WIDGET-ID 14
    "на конец смены" VIEW-AS TEXT
    SIZE 45 BY .58 AT ROW 4 COL 2.5 WIDGET-ID 16
    "Допустимое отклонение между объемом продаж" VIEW-AS TEXT
    SIZE 45 BY 1 AT ROW 5.04 COL 2.5 WIDGET-ID 20
    Prc-dev-mass AT ROW 3 COL 58 RIGHT-ALIGNED NO-LABEL WIDGET-ID 6
    mPerc        AT ROW 3 COL 62 RIGHT-ALIGNED NO-LABEL WIDGET-ID 12
    "топлива на кассе и объемом по счетчик" VIEW-AS TEXT
    SIZE 45 BY .58 AT ROW 6.04 COL 2.5 WIDGET-ID 22
    Dev-paid-trans AT ROW 5.04 COL 58 RIGHT-ALIGNED NO-LABEL WIDGET-ID 8
    mLitr          AT ROW 5.04 COL 62 RIGHT-ALIGNED NO-LABEL WIDGET-ID 10
    "Идентификатор чек-листа" VIEW-AS TEXT
    SIZE 45 BY 1 AT ROW 7.33 COL 2.5 WIDGET-ID 28
    id-check AT ROW 7.33 COL 75 RIGHT-ALIGNED NO-LABEL WIDGET-ID 32
    "Идентификатор сменного отчета" VIEW-AS TEXT
    SIZE 45 BY 1 AT ROW 8.79 COL 2.5 WIDGET-ID 30
    id-shift AT ROW 8.79 COL 75 RIGHT-ALIGNED NO-LABEL WIDGET-ID 34
    RECT-1 AT ROW 2.5 COL 1.5 WIDGET-ID 26
    SPACE(1.62) SKIP(0.32)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER
    SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE
    TITLE "Параметры по смене" WIDGET-ID 100.
ASSIGN
    FRAME Dialog-Frame:SCROLLABLE = FALSE
    FRAME Dialog-Frame:HIDDEN     = TRUE.
ON WINDOW-CLOSE OF FRAME Dialog-Frame
    DO:
        APPLY "END-ERROR":U TO SELF.
    END.
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME Dialog-Frame:PARENT eq ?
    THEN FRAME Dialog-Frame:PARENT = ACTIVE-WINDOW.
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
    ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
    f-shift = "Смена: " + string(p-shift-date,"99/99/9999") + " Номер: " + string(p-shift-num) + " Порядок: " + string(p-shift-name) .
    find first ub.shift-obj no-lock where
               ub.shift-obj.obj-type = p-obj-type
           and ub.shift-obj.obj-code = p-obj-code
           and ub.shift-obj.shift-date = p-shift-date
           and ub.shift-obj.shift-num = p-shift-num
           and ub.shift-obj.shift-name = p-shift-name
         no-error .
    find first ub.shift-param no-lock where
               ub.shift-param.obj-type = p-obj-type
           and ub.shift-param.obj-code = p-obj-code
           and ub.shift-param.shift-num = p-shift-num
           and ub.shift-param.shift-date = p-shift-date
           and ub.shift-param.shift-name = p-shift-name
           and  ub.shift-param.gds-code = 0
           and ub.shift-param.pl-code = 0
    no-error .
    if available (ub.shift-param) then
    do:
      assign
        dev-paid-trans = string(ub.shift-param.dev-paid-trans, "->9.99")
        prc-dev-mass   = string(ub.shift-param.prc-dev-mass, "->9.99")
      .
    end.
    find first buf_reportShift no-lock where
               buf_reportShift.obj-code = p-obj-code
           and buf_reportShift.obj-type = p-obj-type
           and buf_reportShift.shift-date = p-shift-date
           and buf_reportShift.shift-num = p-shift-num
           and buf_reportShift.report-type = 1
         no-error .
    if available (buf_reportShift) then
    do:
      id-shift = buf_reportShift.guid .
    end.
    else id-shift = "" .
    find first buf_reportShift no-lock where
               buf_reportShift.obj-code = p-obj-code
           and buf_reportShift.obj-type = p-obj-type
           and buf_reportShift.shift-date = p-shift-date
           and buf_reportShift.shift-num = p-shift-num
           and buf_reportShift.report-type = 0
         no-error .
    if available (buf_reportShift) then
    do:
      id-check = buf_reportShift.guid.
    end.
    else id-check = "" .
    RUN enable_UI.
    if ub.shift-obj.status_ <> 'зкр':U then do:
        hide id-check id-shift in frame Dialog-Frame .
    end.
    if Prc-dev-mass = "" then do:
        hide mLitr mPerc in frame Dialog-Frame .
    end.
    WAIT-FOR GO OF FRAME Dialog-Frame.
END.
RUN disable_UI.
PROCEDURE disable_UI :
    HIDE FRAME Dialog-Frame.
END PROCEDURE.
PROCEDURE enable_UI :
    DISPLAY f-shift Prc-dev-mass Dev-paid-trans id-check id-shift mLitr mPerc
        WITH FRAME Dialog-Frame.
    ENABLE b-quit RECT-1
        WITH FRAME Dialog-Frame.
    VIEW FRAME Dialog-Frame.
END PROCEDURE.
