define input parameter parparentproc as widget-handle no-undo .
define variable vss-revision    as character no-undo init "$Revision$":U .
define variable vss-author      as character no-undo init "$Author$":U .
define variable vss-date        as character no-undo init "$Date$":U .
define variable vss-Workfile    as character no-undo init "$Workfile$":U .
define variable vss-archive     as character no-undo init "$Archive$":U .
define variable vss-description as character no-undo init "Передача данных для ТС ПИоТ" .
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
define   shared variable g#auto as logical no-undo.
define   shared variable g#news as logical no-undo.
define   shared variable g#oxml as logical no-undo.
define   shared variable g#esys as logical no-undo.
define   shared variable g#news-source-db as integer no-undo.
define   shared variable g#esys-source-esys as integer no-undo.
define   shared variable g#db-num as integer   no-undo .
define   shared variable g#userid as character no-undo .
define   shared variable g#passwd as character no-undo .
define variable vss-include-info0 as character format "x(65)" no-undo initial "@(#)$Workfile$ $Revision$".
function prepare-path returns character ( input p-nonprepared-path as character ):
define variable v-prepared-path as character no-undo .
assign
v-prepared-path = replace(p-nonprepared-path, chr(92), chr(47))
v-prepared-path = right-trim(v-prepared-path, chr(47))
.
return v-prepared-path.
END FUNCTION.
function prepare-path2 returns character ( input p-nonprepared-path as character ):
define variable v-prepared-path as character no-undo .
assign
v-prepared-path = replace(p-nonprepared-path, chr(47), chr(92))
v-prepared-path = right-trim(v-prepared-path, chr(92))
.
return v-prepared-path.
END FUNCTION.
function quote-spaces returns character ( input p-full-path as character):
define variable v-ii as integer no-undo .
define variable v-result as character no-undo .
do v-ii = 1 to num-entries(p-full-path, chr(92)):
  v-result = v-result + (if v-ii = 1 then '' else chr(92)) +
             (if index(entry(v-ii, p-full-path, chr(92)), chr(32)) > 0
             then  substitute("&1&2&1", chr(34), entry(v-ii, p-full-path, chr(92)))
             else entry(v-ii, p-full-path, chr(92))
             )
  .
end.
return v-result.
end function.
define variable vss-include-info1 as character format "x(65)" no-undo initial "@(#)$Workfile$ $Revision$".
procedure cur-time :
   define output parameter p-today as date      no-undo .
   define output parameter p-time  as integer   no-undo .
  do
  on error undo, return error
  :
    define variable v-date1 as date      no-undo .
    define variable v-date2 as date      no-undo .
    define variable v-time  as integer   no-undo .
    assign
      v-date1 = today
      v-time  = time
      v-date2 = today
    .
    if v-date1 <> v-date2
    then do:
      assign
        v-date1 = today
        v-time  = v-time
      .
    end.
    assign
      p-today = v-date1
      p-time  = v-time
    .
  end.
end.
function cur-time-date returns character
:
  return string(today, '99/99/9999':U) .
end.
function cur-time-mjd returns decimal
:
  define variable v-date as date      no-undo .
  define variable v-time as integer   no-undo .
  run cur-time in this-procedure
    (output v-date
    ,output v-time
    ) .
  return integer(v-date) - 2400002 + (v-time / 86400) .
end.
function cur-time-get-ending-index returns integer
(input p-number as integer
)
:
  if p-number < 0
  or p-number = ?
  then do:
    return 1 .
  end.
  define variable v-rest as integer   no-undo .
  assign
    p-number = p-number modulo 100
  .
  if p-number < 20
  then do:
    assign
      v-rest = p-number
    .
  end.
  else do:
    assign
      v-rest = p-number modulo 10
    .
  end.
  case v-rest :
    when 1
    then do:
      return 2 .
    end.
    when 2 or
    when 3 or
    when 4
    then do:
      return 3 .
    end.
    otherwise do:
      return 1 .
    end.
  end case .
end.
procedure cur-time-mjd-to-date :
   define input  parameter i-mjd-diff as decimal no-undo.
   define output parameter o-Date     as date    no-undo.
   define output parameter o-Time     as integer no-undo.
   define variable v-day-number as integer   no-undo .
   if    i-mjd-diff < 0
      or i-mjd-diff = ?
   then do:
      return "?" .
   end.
   assign
      v-day-number = truncate(i-mjd-diff,0).
      o-Date = date(v-day-number + 2400002).
      o-Time = truncate((i-mjd-diff - v-day-number) * 86400, 0)
  .
end.
function cur-time-mjd-to-string returns character
(input p-mjd-diff as decimal
)
:
  define variable v-day-number as integer   no-undo .
  define variable v-seconds    as integer   no-undo .
  define variable v-hour       as integer   no-undo .
  define variable v-min        as integer   no-undo .
  define variable v-day-name    as character no-undo extent 3 initial [   "дней",    "день",     "дня" ] .
  define variable v-hour-name   as character no-undo extent 3 initial [  "часов",     "час",    "часа" ] .
  define variable v-min-name    as character no-undo extent 3 initial [  "минут",  "минута",  "минуты" ] .
  define variable v-second-name as character no-undo extent 3 initial [ "секунд", "секунда", "секунды" ] .
  if p-mjd-diff < 0
  or p-mjd-diff = ?
  then do:
    return "?" .
  end.
  assign
    v-day-number = integer(truncate(p-mjd-diff,0))
    v-seconds    = truncate((p-mjd-diff - v-day-number) * 86400, 0)
  .
  if v-seconds > 86400
  then do:
    assign
      v-seconds = 86400 - 1
    .
  end.
  if v-seconds < 0
  then do:
    assign
      v-seconds = 0
    .
  end.
  assign
    v-hour = truncate(v-seconds / 3600, 0)
  .
  assign
    v-seconds = v-seconds modulo 3600
  .
  assign
    v-min = truncate(v-seconds / 60, 0)
  .
  assign
    v-seconds = v-seconds modulo 60
  .
  return
      (if v-day-number <> 0
        then string(v-day-number) + " " + v-day-name[cur-time-get-ending-index(v-day-number)] + " "
        else ""
      )
    + (if v-day-number <> 0 or v-hour <> 0
        then string(v-hour) + " " + v-hour-name[cur-time-get-ending-index(v-hour)] + " "
        else ""
      )
    + (if v-day-number <> 0 or v-hour <> 0 or v-min <> 0
        then string(v-min) + " " + v-min-name[cur-time-get-ending-index(v-min)] + " "
        else ""
      )
    + string(v-seconds) + " " + v-second-name[cur-time-get-ending-index(v-seconds)]
    .
end.
function cur-time-string returns character
:
  define variable v-date as date      no-undo .
  define variable v-time as integer   no-undo .
  run cur-time in this-procedure
    (output v-date
    ,output v-time
    ) .
  return string(v-date, '99/99/9999':U) + ' ':u + string(v-time, 'HH:MM':U) .
end.
function cur-time-string-sec returns character
:
  define variable v-date as date      no-undo .
  define variable v-time as integer   no-undo .
  run cur-time in this-procedure
    (output v-date
    ,output v-time
    ) .
  return string(v-date, '99/99/9999':U) + ' ':u + string(v-time, 'HH:MM:SS':U) .
end.
function cur-time-custom  returns character
(input p-prefix as character
,input p-date-format as character
,input p-delimiter as character
,input p-time-format as character
,input p-suffix as character
)
:
  define variable v-date as date      no-undo .
  define variable v-time as integer   no-undo .
  run cur-time in this-procedure
    (output v-date
    ,output v-time
    ) .
  return
    p-prefix
    + string(v-date, p-date-format)
    + p-delimiter
    + string(v-time, p-time-format)
    + p-suffix
    .
end.
function cur-time-print  returns character
:
  define variable v-date as date      no-undo .
  define variable v-time as integer   no-undo .
  run cur-time in this-procedure
    (output v-date
    ,output v-time
    ) .
  return "Дата печати : " + string(v-date, '99.99.9999':U) + ' , ':U + string(v-time, 'HH:MM':U) .
end.
function cur-time-datetime returns datetime
:
  define variable v-char as character no-undo .
  define variable v-datetime as datetime no-undo .
  v-char = cur-time-string().
  v-datetime = datetime(v-char).
  return  v-datetime.
end.
function cur-time-string-msec returns character
:
  define variable v-date as datetime  no-undo .
  v-date = now.
  return string(v-date) .
end.
define variable vss-include-info2 as character format "x(65)" no-undo initial "@(#)$Workfile$ $Revision$".
  define variable v-cntxt-db-num        as integer   no-undo .
  define variable v-cntxt-userid        as character no-undo .
  define variable v-cntxt-level         as character no-undo .
  define variable v-cntxt-host-code-obj as integer   no-undo .
  define variable v-cntxt-obj-type      as character no-undo .
  define variable v-cntxt-obj-code      as integer   no-undo .
  define variable v-cntxt-db-num-obj    as integer   no-undo .
  define variable v-cntxt-is-admin      as logical   no-undo .
define variable v_file_lic        as character no-undo .
define variable v_file_sert       as character no-undo .
DEFINE VARIABLE ctd               AS CHARACTER NO-UNDO INITIAL ?.
define variable v-file-source-arj as character no-undo .
DEFINE NEW SHARED TEMP-TABLE tt-db NO-UNDO LIKE ub.db.
DEFINE NEW SHARED TEMP-TABLE tt-ext-file NO-UNDO LIKE ub.ext-file.
DEFINE NEW SHARED TEMP-TABLE tt-ext-file-par NO-UNDO LIKE ub.ext-file-par.
DEFINE BUFFER X_db FOR ub.db.
define variable p-db-num as integer no-undo init ?.
DEFINE BUTTON B-all-deselect
    LABEL "&-Все"
    SIZE 10 BY 1.
DEFINE BUTTON B-all-select
    LABEL "&+Все"
    SIZE 10 BY 1.
DEFINE BUTTON B-exit AUTO-GO
    LABEL "&Ввод"
    SIZE 10 BY 1.
DEFINE BUTTON B-file
    IMAGE-UP FILE "btn-down-arrow":U
    IMAGE-DOWN FILE "btn-down-arrow":U
    IMAGE-INSENSITIVE FILE "btn-down-arrow":U
    LABEL ""
    SIZE 3 BY 1.
DEFINE BUTTON B-file-sert
    IMAGE-UP FILE "btn-down-arrow":U
    IMAGE-DOWN FILE "btn-down-arrow":U
    IMAGE-INSENSITIVE FILE "btn-down-arrow":U
    LABEL ""
    SIZE 3 BY 1.
DEFINE BUTTON b-mark
    LABEL "&*"
    SIZE 4 BY 1.
DEFINE BUTTON B-quit AUTO-END-KEY
    LABEL "&Отмена"
    SIZE 10 BY 1.
DEFINE VARIABLE file-lic  AS CHARACTER FORMAT "X(256)":U
    LABEL "Файл лицензии ТС ПИоТ"
    VIEW-AS FILL-IN
    SIZE 35.75 BY 1 NO-UNDO.
DEFINE VARIABLE file-sert AS CHARACTER FORMAT "X(256)":U
    LABEL "Сертификат УЦ"
    VIEW-AS FILL-IN
    SIZE 35.75 BY 1 NO-UNDO.
DEFINE RECTANGLE RECT-1
    EDGE-PIXELS 2 GRAPHIC-EDGE  NO-FILL
    SIZE 70.38 BY 13.5.
DEFINE QUERY BR-db FOR
    X_db,
    tt-db SCROLLING.
DEFINE BROWSE BR-db
    QUERY BR-db NO-LOCK DISPLAY
    (if available tt-db then "*" else "":U) FORMAT "X(1)":U WIDTH 2
    X_db.db-num FORMAT ">>>>9":U WIDTH 6
    X_db.db-name FORMAT "X(40)":U WIDTH 22
    WITH NO-ROW-MARKERS SEPARATORS SIZE 33.25 BY 8.67
         TITLE "Список БД" ROW-HEIGHT-CHARS .67 FIT-LAST-COLUMN.
DEFINE FRAME Dialog-Frame
    B-exit AT ROW 1 COL 1
    B-quit AT ROW 1 COL 11
    file-lic AT ROW 2.75 COL 65.38 RIGHT-ALIGNED WIDGET-ID 16
    B-file AT ROW 2.75 COL 67.38 WIDGET-ID 20
    file-sert AT ROW 4 COL 65.38 RIGHT-ALIGNED WIDGET-ID 142
    B-file-sert AT ROW 4 COL 67.38 WIDGET-ID 140
    b-mark AT ROW 5.5 COL 44.38 WIDGET-ID 148
    B-all-select AT ROW 5.5 COL 48.38 WIDGET-ID 146
    B-all-deselect AT ROW 5.5 COL 56 WIDGET-ID 144
    BR-db AT ROW 6.5 COL 32.75 WIDGET-ID 200
    RECT-1 AT ROW 2.25 COL 1.63 WIDGET-ID 116
    SPACE(1.39) SKIP(0.41)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER
    SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE
    TITLE "Передача данных для ТС ПИоТ"
    DEFAULT-BUTTON B-exit CANCEL-BUTTON B-quit WIDGET-ID 100.
ASSIGN
    FRAME Dialog-Frame:SCROLLABLE = FALSE
    FRAME Dialog-Frame:HIDDEN     = TRUE.
ON WINDOW-CLOSE OF FRAME Dialog-Frame
    DO:
        APPLY "END-ERROR":U TO SELF.
    END.
ON CHOOSE OF B-all-deselect IN FRAME Dialog-Frame
    DO:
        run proc-b-all-deselect IN THIS-PROCEDURE NO-ERROR.
        IF ERROR-STATUS:ERROR THEN RETURN NO-APPLY.
    END.
ON CHOOSE OF B-all-select IN FRAME Dialog-Frame
    DO:
        run proc-b-all-select IN THIS-PROCEDURE NO-ERROR.
        IF ERROR-STATUS:ERROR THEN RETURN NO-APPLY.
    END.
ON CHOOSE OF B-exit IN FRAME Dialog-Frame
    DO:
        run main-proc in this-procedure no-error.
        if error-status :error then return no-apply.
    END.
ON CHOOSE OF B-file IN FRAME Dialog-Frame
    DO:
        DEF VAR ll_commit AS LOG NO-UNDO INIT NO.
        SYSTEM-DIALOG GET-FILE v_file_lic
            TITLE "Выберите файл лицензии"
            FILTERS "файл (*.yaml)" "*.yaml"
            MUST-EXIST
            USE-FILENAME
            .
        ASSIGN
            file-lic = ( IF SEARCH( v_file_lic ) = ? THEN v_file_lic ELSE SEARCH( v_file_lic ) ).
        DISP file-lic WITH FRAME Dialog-Frame.
    END.
ON CHOOSE OF B-file-sert IN FRAME Dialog-Frame
    DO:
        DEF VAR ll_commit AS LOG NO-UNDO INIT NO.
        SYSTEM-DIALOG GET-FILE v_file_sert
            TITLE "Выберите сертификат УЦ"
            FILTERS "Сертификат (*.crt)" "*.crt"
            MUST-EXIST
            USE-FILENAME
            .
        ASSIGN
            file-sert = ( IF SEARCH( v_file_sert ) = ? THEN v_file_sert ELSE SEARCH( v_file_sert ) ).
        DISP file-sert WITH FRAME Dialog-Frame.
    END.
ON CHOOSE OF b-mark IN FRAME Dialog-Frame
    DO:
        run proc-mark-db IN THIS-PROCEDURE NO-ERROR.
        IF ERROR-STATUS:ERROR  THEN RETURN NO-APPLY.
    END.
ON LEAVE OF file-lic IN FRAME Dialog-Frame
    DO:
        ASSIGN file-lic.
        IF SEARCH( file-lic ) <> ? AND SEARCH( file-lic ) <> "":U THEN
        DO:
            ASSIGN
                FILE-INFO:FILE-NAME = file-lic.
            IF FILE-INFO:FULL-PATHNAME <> ? THEN ASSIGN file-lic = FILE-INFO:FULL-PATHNAME.
            DISP file-lic WITH FRAME Dialog-Frame.
        END.
    END.
ON LEAVE OF file-sert IN FRAME Dialog-Frame
    DO:
        ASSIGN file-sert.
        IF SEARCH( file-sert ) <> ? AND SEARCH( file-sert ) <> "":U THEN
        DO:
            ASSIGN
                FILE-INFO:FILE-NAME = file-sert.
            IF FILE-INFO:FULL-PATHNAME <> ? THEN ASSIGN file-sert = FILE-INFO:FULL-PATHNAME.
            DISP file-sert WITH FRAME Dialog-Frame.
        END.
    END.
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME Dialog-Frame:PARENT eq ?
    THEN FRAME Dialog-Frame:PARENT = ACTIVE-WINDOW.
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
    ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
define variable vss-include-info3 as character format "x(65)" no-undo initial "@(#)$Workfile$ $Revision$".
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
    if v-cntxt-db-num > 0 then
    do:
        message "Передача данных для ТС ПиОТ осуществляется только с ТБД"
            view-as alert-box.
        return no-apply .
    end.
    ASSIGN
        ctd = file-info:full-pathname .
    if ctd = "" or ctd = ? then
    do:
        ctd = CAPS( SESSION :TEMP-DIRECTORY ) .
    end.
    RUN enable_UI.
    WAIT-FOR GO OF FRAME Dialog-Frame.
END.
RUN disable_UI.
PROCEDURE disable_UI :
    HIDE FRAME Dialog-Frame.
END PROCEDURE.
PROCEDURE enable_UI :
    DISPLAY file-lic file-sert
        WITH FRAME Dialog-Frame.
    ENABLE B-exit RECT-1 B-quit file-lic B-file file-sert B-file-sert b-mark
        B-all-select B-all-deselect BR-db
        WITH FRAME Dialog-Frame.
    VIEW FRAME Dialog-Frame.
    IF p-db-num = ? THEN DO:   IF v-cntxt-db-num = 0 THEN DO:      OPEN QUERY BR-db FOR EACH X_db NO-LOCK WHERE X_db.db-num > 0,                  EACH tt-db OF X_db OUTER-JOIN NO-LOCK .   END.   ELSE DO:     OPEN QUERY BR-db FOR EACH X_db NO-LOCK WHERE X_db.db-num = 0,                  EACH tt-db OF X_db OUTER-JOIN NO-LOCK .    END. END. ELSE DO:     IF v-cntxt-db-num = 0 THEN DO:        OPEN QUERY BR-db FOR EACH X_db NO-LOCK WHERE X_db.db-num = p-db-num,                    EACH tt-db OF X_db OUTER-JOIN NO-LOCK .     END. END.
END PROCEDURE.
PROCEDURE proc-b-all-deselect :
    DEFINE BUFFER buf_tt-db FOR tt-db.
    FOR EACH buf_tt-db:
        DELETE buf_tt-db.
    END.
    IF p-db-num = ? THEN DO:   IF v-cntxt-db-num = 0 THEN DO:      OPEN QUERY BR-db FOR EACH X_db NO-LOCK WHERE X_db.db-num > 0,                  EACH tt-db OF X_db OUTER-JOIN NO-LOCK .   END.   ELSE DO:     OPEN QUERY BR-db FOR EACH X_db NO-LOCK WHERE X_db.db-num = 0,                  EACH tt-db OF X_db OUTER-JOIN NO-LOCK .    END. END. ELSE DO:     IF v-cntxt-db-num = 0 THEN DO:        OPEN QUERY BR-db FOR EACH X_db NO-LOCK WHERE X_db.db-num = p-db-num,                    EACH tt-db OF X_db OUTER-JOIN NO-LOCK .     END. END.
END PROCEDURE.
PROCEDURE proc-b-all-select :
    DEFINE BUFFER buf_tt-db FOR tt-db.
    GET first br-db no-lock.
    DO WHILE available X_db :
        GET prev br-db no-lock.
    END.
    GET next br-db no-lock.
    DO WHILE available X_db :
        FIND FIRST buf_tt-db NO-LOCK WHERE
            buf_tt-db.db-num = X_db.db-num NO-ERROR.
        IF NOT AVAILABLE buf_tt-db THEN
        DO:
            CREATE buf_tt-db.
            BUFFER-COPY X_db TO buf_tt-db.
            RELEASE buf_Tt-db.
        END.
        GET next br-db no-lock.
    END.
    GET first br-db no-lock.
    IF p-db-num = ? THEN DO:   IF v-cntxt-db-num = 0 THEN DO:      OPEN QUERY BR-db FOR EACH X_db NO-LOCK WHERE X_db.db-num > 0,                  EACH tt-db OF X_db OUTER-JOIN NO-LOCK .   END.   ELSE DO:     OPEN QUERY BR-db FOR EACH X_db NO-LOCK WHERE X_db.db-num = 0,                  EACH tt-db OF X_db OUTER-JOIN NO-LOCK .    END. END. ELSE DO:     IF v-cntxt-db-num = 0 THEN DO:        OPEN QUERY BR-db FOR EACH X_db NO-LOCK WHERE X_db.db-num = p-db-num,                    EACH tt-db OF X_db OUTER-JOIN NO-LOCK .     END. END.
END PROCEDURE.
PROCEDURE proc-mark-db :
    DEFINE VARIABLE v-deleted-db-num AS INTEGER NO-UNDO.
    DEFINE VARIABLE v-new-db-num     AS INTEGER NO-UNDO.
    DEFINE BUFFER buf_tt-db FOR tt-db.
    DEFINE BUFFER buf_db    FOR ub.db.
    IF NOT AVAILABLE X_db THEN RETURN.
    IF AVAILABLE tt-db THEN
    DO:
        FIND FIRST buf_tt-db WHERE
            RECID(buf_tt-db) = RECID(tt-db).
        v-deleted-db-num = tt-db.db-num.
        DELETE buf_tt-db.
        IF p-db-num = ? THEN DO:   IF v-cntxt-db-num = 0 THEN DO:      OPEN QUERY BR-db FOR EACH X_db NO-LOCK WHERE X_db.db-num > 0,                  EACH tt-db OF X_db OUTER-JOIN NO-LOCK .   END.   ELSE DO:     OPEN QUERY BR-db FOR EACH X_db NO-LOCK WHERE X_db.db-num = 0,                  EACH tt-db OF X_db OUTER-JOIN NO-LOCK .    END. END. ELSE DO:     IF v-cntxt-db-num = 0 THEN DO:        OPEN QUERY BR-db FOR EACH X_db NO-LOCK WHERE X_db.db-num = p-db-num,                    EACH tt-db OF X_db OUTER-JOIN NO-LOCK .     END. END.
        FIND first buf_db NO-LOCK WHERE
            buf_db.db-num > v-deleted-db-num NO-ERROR.
        IF AVAILABLE buf_db THEN
        DO:
            REPOSITION br-db TO RECID RECID(buf_db).
        END.
        else
        do:
            FIND first buf_db NO-LOCK WHERE
                buf_db.db-num = v-deleted-db-num NO-ERROR.
            IF AVAILABLE buf_db THEN
            DO:
                REPOSITION br-db TO RECID RECID(buf_db).
            END.
            else
            do:
                FIND first buf_db NO-LOCK NO-ERROR.
                REPOSITION br-db TO RECID RECID(buf_db).
            end.
        end.
    END.
    ELSE
    DO:
        CREATE buf_tt-db.
        BUFFER-COPY X_db TO buf_tt-db.
        v-new-db-num = X_db.db-num.
        RELEASE buf_tt-db.
        IF p-db-num = ? THEN DO:   IF v-cntxt-db-num = 0 THEN DO:      OPEN QUERY BR-db FOR EACH X_db NO-LOCK WHERE X_db.db-num > 0,                  EACH tt-db OF X_db OUTER-JOIN NO-LOCK .   END.   ELSE DO:     OPEN QUERY BR-db FOR EACH X_db NO-LOCK WHERE X_db.db-num = 0,                  EACH tt-db OF X_db OUTER-JOIN NO-LOCK .    END. END. ELSE DO:     IF v-cntxt-db-num = 0 THEN DO:        OPEN QUERY BR-db FOR EACH X_db NO-LOCK WHERE X_db.db-num = p-db-num,                    EACH tt-db OF X_db OUTER-JOIN NO-LOCK .     END. END.
        FIND FIRST buf_db NO-LOCK WHERE
            buf_db.db-num > v-new-db-num NO-ERROR.
        IF AVAILABLE buf_db THEN
        DO:
            REPOSITION br-db TO RECID RECID(buf_db).
        END.
        else
        do:
            FIND first buf_db NO-LOCK WHERE
                buf_db.db-num = v-new-db-num NO-ERROR.
            IF AVAILABLE buf_db THEN
            DO:
                REPOSITION br-db TO RECID RECID(buf_db).
            END.
        end.
    END.
END PROCEDURE.
PROCEDURE main-proc :
    define variable lic_       as character no-undo .
    define variable sert_      as character no-undo .
    define variable path_lic   as character no-undo .
    define variable path_sert  as character no-undo .
    define variable v-arh-name as character no-undo .
    path_lic = ctd + "\" + "licenses.yaml".
    path_sert = ctd + "\" + "gismt_base.crt" .
    os-copy value(file-lic) value(path_lic)  .
    os-copy value(file-sert) value(path_sert)  .
    assign
        v-arh-name = search( "exe/7z.exe":U )
        .
    if v-arh-name = ? then
    do:
        assign
            v-arh-name = search( "exe/7za.exe":U )
            .
    end.
    if v-arh-name = ? then
    do:
        return error substitute( "&1. Программа архиватор не найдена!", vss-workfile ).
    end.
    assign
        v-file-source-arj = ctd + "\" + "licenses"
        .
    os-command silent
        value( substitute( "&1 a -ttar -y &2 &3":U, v-arh-name, v-file-source-arj, path_lic ) )
    .
    os-delete value(path_lic) .
    assign
        v-file-source-arj = ctd + "\" + "licenses.tar.gz"
        path_lic          = ctd + "\" + "licenses.tar"
        .
    os-command silent
        value( substitute( "&1 a -tgzip -y &2 &3":U, v-arh-name, v-file-source-arj, path_lic ) )
    .
    os-delete value(path_lic) .
    assign
        v-file-source-arj = ctd + "\" + "gismt_base"
        .
    os-command silent
        value( substitute( "&1 a -ttar -y &2 &3":U, v-arh-name, v-file-source-arj, path_sert ) )
    .
    os-delete value(path_sert) .
    assign
        v-file-source-arj = ctd + "\" + "gismt_base.tar.gz"
        path_sert         = ctd + "\" + "gismt_base.tar"
        .
    os-command silent
        value( substitute( "&1 a -tgzip -y &2 &3":U, v-arh-name, v-file-source-arj, path_sert ) )
    .
    os-delete value(path_sert) .
    path_sert = ctd + "\" + "gismt_base.tar.gz" .
    path_lic = ctd + "\" + "licenses.tar.gz" .
    define variable v_os-file          AS CHAR      NO-UNDO INIT "licenses.tar.gz|gismt_base.tar.gz".
    define variable v-full-path        as character no-undo .
    define variable v-path             as character no-undo .
    define variable v-file-name        as character no-undo .
    define variable v-file-name-no-ext as character no-undo .
    define variable v-file-name-ext    as character no-undo .
    DEFINE VARIABLE v-md5-signature    AS CHARACTER NO-undo.
    DEFINE VARIABLE ii                 AS INTEGER   NO-UNDO.
    define buffer buf_tt-ext-file for tt-ext-file.
    DEFINE VARIABLE v-today    as date    no-undo .
    DEFINE VARIABLE v-time     as integer no-undo .
    DEFINE VARIABLE v-file-num AS INTEGER NO-UNDO.
    _ii:
    DO ii = 1 TO NUM-ENTRIES (v_os-file, "|"):
        run gbl/filename.p (
            input  entry(ii, v_os-file, '|')
            ,output v-full-path
            ,output v-path
            ,output v-file-name
            ,output v-file-name-no-ext
            ,output v-file-name-ext
            ) no-error .
        if error-status:error  = ? then
        do:
            message
                substitute("Ошибка при поиске файла файла &1&2" +
                "возможно файл уже удален"
                , v-full-path
                , chr(10))
                view-as alert-box error .
            next _ii.
        end.
        assign
            v-full-path = prepare-path(v-full-path).
        FIND FIRST buf_tt-ext-file NO-LOCK WHERE
            buf_tt-ext-file.FILE-NAME = v-full-path NO-ERROR.
        IF AVAILABLE buf_tt-ext-file THEN
        DO:
            MESSAGE
                substitute("В списке выбранных файлов уже есть файл &1&2&1" +
                "Дата файла &3, время файла &4")
                VIEW-AS ALERT-BOX.
        END.
        file-info:FILE-NAME = v-full-path.
        run gbl/md5.p (
            input  v-full-path
            ,output v-md5-signature
            ) no-error.
        if error-status:error then
        do:
            message
                substitute("Ошибка при выполнении подсчета КС файла &1&2" +
                "&3&2&4"
                , v-full-path
                , chr(10)
                , error-status:get-message(1)
                , return-value )
                view-as alert-box error .
            next _ii.
        end.
        run cur-time in this-procedure ( output v-today, output v-time).
        CREATE buf_tt-ext-file.
        ASSIGN
            buf_tt-ext-file.FILE-NAME           = v-full-path
            buf_tt-ext-file.file-num            = v-file-num + 1
            v-file-num                          = v-file-num + 1
            buf_tt-ext-file.create-sys-date     = file-info:FILE-mod-DATE
            buf_tt-ext-file.create-sys-time     = STRING(file-info:FILE-mod-TIME, "HH:MM:SS")
            buf_tt-ext-file.create-sys-time-INT = file-info:FILE-mod-TIME
            buf_tt-ext-file.update-sys-date     = v-today
            buf_tt-ext-file.update-sys-time     = STRING(v-time, "HH:MM:SS")
            buf_tt-ext-file.update-sys-time-INT = file-info:FILE-MOD-TIME
            buf_tt-ext-file.file-size           = FILE-INFO:FILE-SIZE
            buf_tt-ext-file.crc-field           = v-md5-signature
            .
        RELEASE buf_tt-ext-file.
    END.
    run str/diallog.w (
        INPUT parparentproc
        , INPUT this-procedure:HANDLE
        , INPUT 'nws/sndfnwr.p':U
        , INPUT ('save-disk':U + chr(4) +
        string(1) + chr(4) +
        "C:\Trade_House16x\Settings\TSPIOT" + chr(4) +
        "")
        , INPUT no
        , input 'Прервать'
        , INPUT 'Передача данных для ТС ПИоТ') no-error .
    os-delete value(path_lic) .
    os-delete value(path_sert) .
END PROCEDURE.
