&ANALYZE-SUSPEND _VERSION-NUMBER AB_v10r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ub               PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Dialog-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Dialog-Frame 
/*
Роли пользователя
*/

/* ***************************  Definitions  ************************** */

DEFINE INPUT  PARAMETER parparentproc      AS WIDGET-HANDLE NO-UNDO.
DEFINE INPUT  PARAMETER p-db-num           AS INTEGER       NO-UNDO.
DEFINE INPUT  PARAMETER p-action-head-code AS INTEGER       NO-UNDO.
DEFINE INPUT  PARAMETER p-user-id          AS CHARACTER     NO-UNDO.
DEFINE INPUT  PARAMETER p-user-name        AS CHARACTER     NO-UNDO.
DEFINE OUTPUT PARAMETER p-changed          AS LOGICAL       NO-UNDO.

/* роли пока глобальные а не в разрезе БД */
p-db-num = 0.

define variable vss-revision    as character no-undo init "":U .
define variable vss-author      as character no-undo init "":U .
define variable vss-date        as character no-undo init "":U .
define variable vss-workfile    as character no-undo init "$Workfile: arole-user.w $":U .
define variable vss-archive     as character no-undo init "$Archive: str/arole-user.w $":U .
define variable vss-description as character no-undo init "Роли пользователя".
{ cmp/vssrevis.i }
{ cmp/str-glbl.i }
{ cmp/library.i  }
{ cmp/showinf.i  }
{ gbl/getcntxt.i def }
{ gbl/onewin.i   }
{ gbl/color.i    }

define variable v-accepted    as logical   no-undo .
define variable v-cur-ext-key as character no-undo .

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Dialog-Box
&Scoped-define DB-AWARE no
&Scoped-define FRAME-NAME Dialog-Frame
&Scoped-define BROWSE-NAME browse-user-roles
&Scoped-define INTERNAL-TABLES action-post-user-login action-post
&Scoped-define FIELDS-IN-QUERY-browse-user-roles action-post.action-post-code action-post.action-post-name
&Scoped-define ENABLED-FIELDS-IN-QUERY-browse-user-roles   
&Scoped-define SELF-NAME browse-user-roles
&Scoped-define OPEN-QUERY-browse-user-roles RUN refresh-browse-user-roles IN THIS-PROCEDURE .
&Scoped-define TABLES-IN-QUERY-browse-user-roles action-post-user-login ~
action-post
&Scoped-define FIRST-TABLE-IN-QUERY-browse-user-roles action-post-user-login
&Scoped-define OPEN-BROWSERS-IN-QUERY-Dialog-Frame {&OPEN-QUERY-browse-user-roles}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS b-ok b-cancel b-help b-add-role b-del-role ~
browse-user-roles
&Scoped-Define DISPLAYED-OBJECTS

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME

/* ***********************  Control Definitions  ********************** */

DEFINE BUTTON b-ok 
    LABEL "&ОК" 
    SIZE 10 BY 1.

DEFINE BUTTON b-cancel AUTO-END-KEY 
    LABEL "&Отмена" 
    SIZE 10 BY 1
    BGCOLOR 8 .

DEFINE BUTTON b-help 
    LABEL "&Помощь" 
    SIZE 10 BY 1
    BGCOLOR 8 .

DEFINE BUTTON b-add-role 
    LABEL "&Добавить" 
    SIZE 10 BY 1 TOOLTIP "Прикрепить роль".

DEFINE BUTTON b-del-role 
    LABEL "&Удалить" 
    SIZE 10 BY 1 TOOLTIP "Открепить роль".

&ANALYZE-SUSPEND
DEFINE QUERY browse-user-roles FOR
    action-post-user-login,
    action-post SCROLLING.
&ANALYZE-RESUME

DEFINE BROWSE browse-user-roles
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS browse-user-roles Dialog-Frame _FREEFORM
    QUERY browse-user-roles DISPLAY
    action-post.action-post-code          COLUMN-LABEL "Код"  format ">9"
    action-post.action-post-name          COLUMN-LABEL "Роль" format "x(40)"
    &ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 45 BY 8 ROW-HEIGHT-CHARS .53.

/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Dialog-Frame
    b-ok AT ROW 1 COL 1
    b-cancel AT ROW 1 COL 11
    b-help AT ROW 1 COL 37.5
    b-add-role AT ROW 2 COL 1
    b-del-role AT ROW 2 COL 11
    browse-user-roles AT ROW 3.25 COL 1
    SPACE(0.00) SKIP(0.28)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
    SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
    TITLE "Роли пользователя"
    DEFAULT-BUTTON b-ok CANCEL-BUTTON b-cancel.

/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
ASSIGN 
    FRAME Dialog-Frame:SCROLLABLE = FALSE
    FRAME Dialog-Frame:HIDDEN     = TRUE.
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE browse-user-roles
RUN refresh-browse-user-roles IN THIS-PROCEDURE .
&ANALYZE-RESUME

/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Dialog-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Dialog-Frame Dialog-Frame
ON WINDOW-CLOSE OF FRAME Dialog-Frame /* Роли пользователя */
    DO:
        APPLY "END-ERROR":U TO SELF.
    END.
&ANALYZE-RESUME


&Scoped-define SELF-NAME b-ok
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL b-ok Dialog-Frame
ON CHOOSE OF b-ok IN FRAME Dialog-Frame /* ОК */
    DO:
        APPLY "GO":U TO FRAME Dialog-Frame.
    END.
&ANALYZE-RESUME


&Scoped-define SELF-NAME b-cancel
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL b-cancel Dialog-Frame
ON CHOOSE OF b-cancel IN FRAME Dialog-Frame /* Отмена */
    DO:
    END.
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL b-add-role Dialog-Frame
ON CHOOSE OF b-add-role IN FRAME Dialog-Frame /* Добавить роль */
DO:
        RUN add-role-to-user IN THIS-PROCEDURE NO-ERROR.
        IF ERROR-STATUS:ERROR THEN
        DO:
            MESSAGE
                ERROR-STATUS:GET-MESSAGE(1)
                VIEW-AS ALERT-BOX ERROR.
            RETURN NO-APPLY.
        END.
        RUN refresh-browse-user-roles IN THIS-PROCEDURE.
    END.
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL b-del-role Dialog-Frame
ON CHOOSE OF b-del-role IN FRAME Dialog-Frame /* Удалить роль */
DO:
        find first action-post-user-login exclusive-lock
            where action-post-user-login.db-num           = p-db-num
              and action-post-user-login.action-head-code = p-action-head-code
              and action-post-user-login.action-post-code = action-post.action-post-code
              and action-post-user-login.user-id          = p-user-id
            no-error.
        if available action-post-user-login then
        do:
            delete action-post-user-login.
            assign
                p-changed = yes
                .
        end.
        RUN refresh-browse-user-roles IN THIS-PROCEDURE.
    END.
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Dialog-Frame 

/* ***************************  Main Block  *************************** */

IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
    THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

{ gbl/getcntxt.i get }
{ gbl/app_help.i }

MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
    ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:

    ASSIGN
        FRAME Dialog-Frame:TITLE = SUBSTITUTE( "Роли пользователя &1"
            , IF p-user-name = "":U THEN p-user-id ELSE p-user-name )
        p-changed                = no
        .

    RUN enable_UI.
    WAIT-FOR GO OF FRAME {&FRAME-NAME}.
END.
RUN disable_UI.

&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI Dialog-Frame  _DEFAULT-DISABLE
PROCEDURE disable_UI :
    HIDE FRAME Dialog-Frame.
END PROCEDURE.
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI Dialog-Frame  _DEFAULT-ENABLE
PROCEDURE enable_UI :
    ENABLE b-ok b-cancel b-help b-add-role b-del-role 
           browse-user-roles
        WITH FRAME Dialog-Frame.
    VIEW FRAME Dialog-Frame.
    {&OPEN-BROWSERS-IN-QUERY-Dialog-Frame}
END PROCEDURE.
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE refresh-browse-user-roles Dialog-Frame 
PROCEDURE refresh-browse-user-roles :
    DO
        ON ERROR UNDO, RETURN ERROR RETURN-VALUE
        :
        IF QUERY browse-user-roles:IS-OPEN THEN
            CLOSE QUERY browse-user-roles.
        OPEN QUERY browse-user-roles
            FOR EACH action-post-user-login NO-LOCK
                WHERE action-post-user-login.db-num           = p-db-num
                  AND action-post-user-login.action-head-code = p-action-head-code
                  AND action-post-user-login.user-id          = p-user-id,
                FIRST action-post NO-LOCK
                    WHERE action-post.db-num           = 0
                      AND action-post.action-head-code = action-post-user-login.action-head-code
                      AND action-post.action-post-code = action-post-user-login.action-post-code
            BY action-post.action-post-code
            INDEXED-REPOSITION .
    END.
END PROCEDURE.
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE add-role-to-user Dialog-Frame 
PROCEDURE add-role-to-user :
    define buffer buf_action-post            for action-post.
    define buffer buf_action-post-user-login for action-post-user-login.
    define buffer buf_sel                    for temp_onewin_itemsSelected.

    do
        for buf_action-post
          , buf_action-post-user-login
        on error undo, return error
        :
        run onewin_clear in this-procedure.

        for each buf_action-post no-lock
            where buf_action-post.db-num           = 0
              and buf_action-post.action-head-code = p-action-head-code
            by buf_action-post.action-post-code
            on error undo, return error
            :
            find first buf_action-post-user-login no-lock
                where buf_action-post-user-login.db-num           = p-db-num
                  and buf_action-post-user-login.action-head-code = p-action-head-code
                  and buf_action-post-user-login.action-post-code = buf_action-post.action-post-code
                  and buf_action-post-user-login.user-id          = p-user-id
                no-error.
            run onewin_add-item in this-procedure (
                input string(buf_action-post.action-post-code)
                , input buf_action-post.action-post-name
                , input ""
                , input available buf_action-post-user-login
                ).
        end.

        run gbl/onewin.w (
            input parparentproc
            , input 1
            , input "Выбор роли"
            , input "":U
            , input "":U
            , input table temp_onewin_items
            , output table temp_onewin_itemsSelected
            , output v-cur-ext-key
            , output v-accepted
            ).

        if v-accepted = yes then
        do transaction on error undo, return error:
            for each buf_action-post-user-login exclusive-lock
                where buf_action-post-user-login.db-num           = p-db-num
                  and buf_action-post-user-login.action-head-code = p-action-head-code
                  and buf_action-post-user-login.user-id          = p-user-id
                on error undo, return error
                :
                find first buf_sel no-lock
                    where buf_sel.itmExtKey = string(buf_action-post-user-login.action-post-code)
                    no-error.
                if not available buf_sel then
                do:
                    delete buf_action-post-user-login.
                    assign
                        p-changed = yes
                        .
                end.
            end.

            for each buf_sel no-lock:
                find first buf_action-post-user-login exclusive-lock
                    where buf_action-post-user-login.db-num           = p-db-num
                      and buf_action-post-user-login.action-head-code = p-action-head-code
                      and buf_action-post-user-login.action-post-code = integer(buf_sel.itmExtKey)
                      and buf_action-post-user-login.user-id          = p-user-id
                    no-error.
                if not available buf_action-post-user-login then
                do:
                    create buf_action-post-user-login.
                    assign
                        buf_action-post-user-login.db-num           = p-db-num
                        buf_action-post-user-login.action-head-code = p-action-head-code
                        buf_action-post-user-login.action-post-code = integer(buf_sel.itmExtKey)
                        buf_action-post-user-login.user-id          = p-user-id
                        .
                    assign
                        p-changed = yes
                        .
                end.
            end.
        end.
    end.
END PROCEDURE.
&ANALYZE-RESUME