&ANALYZE-SUSPEND _VERSION-NUMBER AB_v10r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Dialog-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Dialog-Frame 
/*

$Revision$
$Author$
$Date$
$Workfile$
$Archive$

Передача данных для ТС ПИоТ

Автор: Шкляр Елена Львовна
Дата создания: 15/11/03
Author: Elena Shklyar
Creation date: 15/11/03

This .W file was created with the Progress AppBuilder.

*/
define input parameter parparentproc as widget-handle no-undo .

define variable vss-revision    as character no-undo init "$Revision$":U .
define variable vss-author      as character no-undo init "$Author$":U .
define variable vss-date        as character no-undo init "$Date$":U .
define variable vss-Workfile    as character no-undo init "$Workfile$":U .
define variable vss-archive     as character no-undo init "$Archive$":U .
define variable vss-description as character no-undo init "Передача данных для ТС ПИоТ" .
{ cmp/vssrevis.i }
{ cmp/trg-def.i  }
{ gbl/fileslsh.i }
{ gbl/cur-time.i }
{ gbl/getcntxt.i def }

define variable v_file_lic        as character no-undo .
define variable v_file_sert       as character no-undo .
DEFINE VARIABLE ctd               AS CHARACTER NO-UNDO INITIAL ?.
define variable v-file-source-arj as character no-undo .

DEFINE NEW SHARED TEMP-TABLE tt-db NO-UNDO LIKE ub.db.
DEFINE NEW SHARED TEMP-TABLE tt-ext-file NO-UNDO LIKE ub.ext-file.
DEFINE NEW SHARED TEMP-TABLE tt-ext-file-par NO-UNDO LIKE ub.ext-file-par.
DEFINE BUFFER X_db FOR ub.db.
define variable p-db-num as integer no-undo init ?.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Dialog-Box
&Scoped-define DB-AWARE no

/* Name of designated FRAME-NAME and/or first browse and/or first query */
&Scoped-define FRAME-NAME Dialog-Frame
&Scoped-define BROWSE-NAME BR-db

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES X_db tt-db

/* Definitions for BROWSE BR-db                                         */
&Scoped-define FIELDS-IN-QUERY-BR-db (if available tt-db then "*" else "":U) X_db.db-num X_db.db-name   
&Scoped-define ENABLED-FIELDS-IN-QUERY-BR-db   
&Scoped-define SELF-NAME BR-db
&Scoped-define OPEN-QUERY-BR-db IF p-db-num = ? THEN DO:   IF v-cntxt-db-num = 0 THEN DO:      OPEN QUERY {&SELF-NAME} FOR EACH X_db NO-LOCK WHERE X_db.db-num > 0, ~
                 EACH tt-db OF X_db OUTER-JOIN NO-LOCK .   END.   ELSE DO:     OPEN QUERY {&SELF-NAME} FOR EACH X_db NO-LOCK WHERE X_db.db-num = 0, ~
                 EACH tt-db OF X_db OUTER-JOIN NO-LOCK .    END. END. ELSE DO:     IF v-cntxt-db-num = 0 THEN DO:        OPEN QUERY {&SELF-NAME} FOR EACH X_db NO-LOCK WHERE X_db.db-num = p-db-num, ~
                   EACH tt-db OF X_db OUTER-JOIN NO-LOCK .     END. END.
&Scoped-define TABLES-IN-QUERY-BR-db X_db tt-db
&Scoped-define FIRST-TABLE-IN-QUERY-BR-db X_db
&Scoped-define SECOND-TABLE-IN-QUERY-BR-db tt-db


/* Definitions for DIALOG-BOX Dialog-Frame                              */
&Scoped-define OPEN-BROWSERS-IN-QUERY-Dialog-Frame ~
    ~{&OPEN-QUERY-BR-db}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B-exit RECT-1 B-quit file-lic B-file ~
file-sert B-file-sert b-mark B-all-select B-all-deselect BR-db 
&Scoped-Define DISPLAYED-OBJECTS file-lic file-sert 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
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

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY BR-db FOR 
    X_db, 
    tt-db SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE BR-db
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS BR-db Dialog-Frame _FREEFORM
    QUERY BR-db NO-LOCK DISPLAY
    (if available tt-db then "*" else "":U) FORMAT "X(1)":U WIDTH 2
    X_db.db-num FORMAT ">>>>9":U WIDTH 6
    X_db.db-name FORMAT "X(40)":U WIDTH 22
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 33.25 BY 8.67
         TITLE "Список БД" ROW-HEIGHT-CHARS .67 FIT-LAST-COLUMN.


/* ************************  Frame Definitions  *********************** */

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
/* BROWSE-TAB BR-db B-all-deselect Dialog-Frame */
ASSIGN 
    FRAME Dialog-Frame:SCROLLABLE = FALSE
    FRAME Dialog-Frame:HIDDEN     = TRUE.

/* SETTINGS FOR FILL-IN file-lic IN FRAME Dialog-Frame
   ALIGN-R                                                              */
/* SETTINGS FOR FILL-IN file-sert IN FRAME Dialog-Frame
   ALIGN-R                                                              */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE BR-db
/* Query rebuild information for BROWSE BR-db
     _START_FREEFORM
IF p-db-num = ? THEN DO:
  IF v-cntxt-db-num = 0 THEN DO:

    OPEN QUERY {&SELF-NAME} FOR EACH X_db NO-LOCK WHERE X_db.db-num > 0,
          EACH tt-db OF X_db OUTER-JOIN NO-LOCK .
  END.
  ELSE DO:
    OPEN QUERY {&SELF-NAME} FOR EACH X_db NO-LOCK WHERE X_db.db-num = 0,
          EACH tt-db OF X_db OUTER-JOIN NO-LOCK .

  END.
END.
ELSE DO:
    IF v-cntxt-db-num = 0 THEN DO:

      OPEN QUERY {&SELF-NAME} FOR EACH X_db NO-LOCK WHERE X_db.db-num = p-db-num,
            EACH tt-db OF X_db OUTER-JOIN NO-LOCK .
    END.
END.
     _END_FREEFORM
     _Options          = "NO-LOCK INDEXED-REPOSITION"
     _TblOptList       = ", OUTER"
     _Query            is OPENED
*/  /* BROWSE BR-db */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Dialog-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Dialog-Frame Dialog-Frame
ON WINDOW-CLOSE OF FRAME Dialog-Frame /* Передача данных для ТС ПИоТ */
    DO:
        APPLY "END-ERROR":U TO SELF.
    END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B-all-deselect
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B-all-deselect Dialog-Frame
ON CHOOSE OF B-all-deselect IN FRAME Dialog-Frame /* -Все */
    DO:
        run proc-b-all-deselect IN THIS-PROCEDURE NO-ERROR.
        IF ERROR-STATUS:ERROR THEN RETURN NO-APPLY.

    END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B-all-select
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B-all-select Dialog-Frame
ON CHOOSE OF B-all-select IN FRAME Dialog-Frame /* +Все */
    DO:
        run proc-b-all-select IN THIS-PROCEDURE NO-ERROR.
        IF ERROR-STATUS:ERROR THEN RETURN NO-APPLY.
    END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B-exit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B-exit Dialog-Frame
ON CHOOSE OF B-exit IN FRAME Dialog-Frame /* Ввод */
    DO:
        run main-proc in this-procedure no-error.
        if error-status :error then return no-apply.
    END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B-file
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B-file Dialog-Frame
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
        DISP file-lic WITH FRAME {&FRAME-NAME}.

    END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B-file-sert
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B-file-sert Dialog-Frame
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
        DISP file-sert WITH FRAME {&FRAME-NAME}.

    END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME b-mark
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL b-mark Dialog-Frame
ON CHOOSE OF b-mark IN FRAME Dialog-Frame /* * */
    DO:
        run proc-mark-db IN THIS-PROCEDURE NO-ERROR.
        IF ERROR-STATUS:ERROR  THEN RETURN NO-APPLY.
    END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME file-lic
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL file-lic Dialog-Frame
ON LEAVE OF file-lic IN FRAME Dialog-Frame /* Файл лицензии ТС ПИоТ */
    DO:
        ASSIGN file-lic.
        IF SEARCH( file-lic ) <> ? AND SEARCH( file-lic ) <> "":U THEN 
        DO:
            ASSIGN 
                FILE-INFO:FILE-NAME = file-lic.
            IF FILE-INFO:FULL-PATHNAME <> ? THEN ASSIGN file-lic = FILE-INFO:FULL-PATHNAME.

            DISP file-lic WITH FRAME {&FRAME-NAME}.
        END.
    END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME file-sert
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL file-sert Dialog-Frame
ON LEAVE OF file-sert IN FRAME Dialog-Frame /* Сертификат УЦ */
    DO:
        ASSIGN file-sert.
        IF SEARCH( file-sert ) <> ? AND SEARCH( file-sert ) <> "":U THEN 
        DO:
            ASSIGN 
                FILE-INFO:FILE-NAME = file-sert.
            IF FILE-INFO:FULL-PATHNAME <> ? THEN ASSIGN file-sert = FILE-INFO:FULL-PATHNAME.

            DISP file-sert WITH FRAME {&FRAME-NAME}.
        END.
    END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME BR-db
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
    { gbl/getcntxt.i get }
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

    WAIT-FOR GO OF FRAME {&FRAME-NAME}.

END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME



/* **********************  Internal Procedures  *********************** */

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
    DISPLAY file-lic file-sert 
        WITH FRAME Dialog-Frame.
    ENABLE B-exit RECT-1 B-quit file-lic B-file file-sert B-file-sert b-mark 
        B-all-select B-all-deselect BR-db 
        WITH FRAME Dialog-Frame.
    VIEW FRAME Dialog-Frame.
    {&OPEN-BROWSERS-IN-QUERY-Dialog-Frame}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE proc-b-all-deselect Dialog-Frame 
PROCEDURE proc-b-all-deselect :
    DEFINE BUFFER buf_tt-db FOR tt-db.
    FOR EACH buf_tt-db:
        DELETE buf_tt-db.
    END.
    {&OPEN-QUERY-br-db}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE proc-b-all-select Dialog-Frame 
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
    {&OPEN-QUERY-br-db}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE proc-mark-db Dialog-Frame 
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
        {&OPEN-QUERY-br-db}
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
        {&OPEN-QUERY-br-db}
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

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE main-proc Dialog-Frame 
PROCEDURE main-proc :
    define variable lic_       as character no-undo .
    define variable sert_      as character no-undo .
    define variable path_lic   as character no-undo .
    define variable path_sert  as character no-undo .
    define variable v-arh-name as character no-undo .
    /*    DEFINE BUFFER buf_tt-db FOR tt-db.*/
    /*    DEFINE BUFFER buf_db    FOR ub.db.*/

    /*3.1.2.3.  Перед отправкой утилита должна сохранять во временной папке рабочего каталога файл, указанный в первом параметре, 
    с именем licenses.yaml, помещать его в архив licenses.tar.gz, а файл, указанный во втором параметре, с именем gismt_base.crt, 
    помещать его в архив gismt_base.tar.gz.*/
        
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
       
    /*    for each buf_db no-lock where       */
    /*        buf_db.db-num > 0:              */
    /*        create buf_tt-db.               */
    /*        buffer-copy buf_db to buf_tt-db.*/
    /*    end.                                */
    define variable v_os-file          AS CHAR      NO-UNDO INIT "licenses.tar.gz|gismt_base.tar.gz".
    /*define variable ll_commit AS LOG    NO-UNDO INIT NO.     */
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
                , {&new-line})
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
            ,output v-md5-signature /* p-md5-signature */
            ) no-error.
        if error-status:error then 
        do:
            message
                substitute("Ошибка при выполнении подсчета КС файла &1&2" +
                "&3&2&4"
                , v-full-path
                , {&new-line}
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
        , INPUT ({&save-disk} + {&delim-par} +
        string(1) + {&delim-par} +
        "C:\Trade_House16x\Settings\TSPIOT" + {&delim-par} +
        "")
        , INPUT no /*p-auto-go*/
        , input 'Прервать'
        , INPUT 'Передача данных для ТС ПИоТ') no-error .  
        
    os-delete value(path_lic) .
    os-delete value(path_sert) .
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME



