&ANALYZE-SUSPEND _VERSION-NUMBER AB_v10r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Dialog-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Dialog-Frame 

/*
Меню роли
*/

/* ***************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */

DEFINE INPUT PARAMETER parparentproc       AS WIDGET-HANDLE NO-UNDO.
define input parameter p-bttns             as character     no-undo .
DEFINE INPUT PARAMETER p-db-num            AS INTEGER       NO-UNDO.
DEFINE INPUT PARAMETER p-action-head-code  AS INTEGER       NO-UNDO.
DEFINE INPUT PARAMETER p-action-post-code  AS INTEGER       NO-UNDO.
DEFINE INPUT PARAMETER p-action-post-name  AS CHARACTER     NO-UNDO.

define variable vss-revision    as character no-undo init "":U .
define variable vss-author      as character no-undo init "":U .
define variable vss-date        as character no-undo init "":U .
define variable vss-workfile    as character no-undo init "$Workfile: arole-menu.w $":U .
define variable vss-archive     as character no-undo init "$Archive: str/arole-menu.w $":U .
define variable vss-description as character no-undo init "Меню роли".

{ cmp/vssrevis.i }
{ cmp/str-glbl.i }
{ cmp/library.i  }
{ gbl/getcntxt.i def }
{ cmp/showinf.i  }
{ gbl/color.i    }
{ gbl/onewin.i   }
{ gbl/twowin.i   }

define variable v-ok                 as logical   no-undo.
define variable v-on-gbl             as logical   no-undo.
define variable v-yes                as logical   no-undo.
define variable v-accepted           as logical   no-undo.
define variable v-cur-ext-key        as character no-undo.
define variable v-next-code          as integer   no-undo.
define variable v-current-post-code  as integer   no-undo.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Dialog-Box
&Scoped-define DB-AWARE no
&Scoped-define FRAME-NAME Dialog-Frame
&Scoped-define BROWSE-NAME browse-menu

&Scoped-define INTERNAL-TABLES action-post-menu-group menu-group

&Scoped-define FIELDS-IN-QUERY-browse-menu menu-group.menu-group-code menu-group.menu-group-id menu-group.menu-group-name
&Scoped-define ENABLED-FIELDS-IN-QUERY-browse-menu
&Scoped-define SELF-NAME browse-menu
&Scoped-define OPEN-QUERY-browse-menu RUN refresh-browse-menu IN THIS-PROCEDURE .
&Scoped-define TABLES-IN-QUERY-browse-menu action-post-menu-group ~
menu-group
&Scoped-define FIRST-TABLE-IN-QUERY-browse-menu action-post-menu-group
&Scoped-define OPEN-BROWSERS-IN-QUERY-Dialog-Frame {&OPEN-QUERY-browse-menu}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS b-ok b-cancel b-help browse-menu ~
menu-editor b-add-menu b-del-menu
&Scoped-Define DISPLAYED-OBJECTS menu-editor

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

DEFINE BUTTON b-add-menu 
    LABEL "&Добавить" 
    SIZE 10 BY 1 TOOLTIP "Добавить группу меню".

DEFINE BUTTON b-del-menu 
    LABEL "&Удалить" 
    SIZE 10 BY 1 TOOLTIP "Удалить группу меню".

DEFINE VARIABLE menu-editor AS CHARACTER 
    VIEW-AS EDITOR SCROLLBAR-VERTICAL
    SIZE 60 BY 1.58 TOOLTIP "Описание"
    FGCOLOR 4 NO-UNDO.

&ANALYZE-SUSPEND
DEFINE QUERY browse-menu FOR
    action-post-menu-group,
    menu-group SCROLLING.
&ANALYZE-RESUME


DEFINE BROWSE browse-menu
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS browse-menu Dialog-Frame _FREEFORM
    QUERY browse-menu DISPLAY
    menu-group.menu-group-code            COLUMN-LABEL "Код"   format ">9"
    menu-group.menu-group-id              COLUMN-LABEL "ID"    format "x(4)"
    menu-group.menu-group-name            COLUMN-LABEL "Меню"  format "x(50)"
    &ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 60 BY 8 ROW-HEIGHT-CHARS .53.

/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Dialog-Frame
    b-ok AT ROW 1 COL 1
    b-cancel AT ROW 1 COL 11
    b-help AT ROW 1 COL 62
    b-add-menu AT ROW 2 COL 1
    b-del-menu AT ROW 2 COL 11
    browse-menu AT ROW 3.25 COL 1
    menu-editor AT ROW 12.25 COL 1 NO-LABEL
    SPACE(0.00) SKIP(0.28)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
    SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
    TITLE "Меню роли"
    DEFAULT-BUTTON b-ok CANCEL-BUTTON b-cancel.

/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
ASSIGN 
    FRAME Dialog-Frame:SCROLLABLE = FALSE
    FRAME Dialog-Frame:HIDDEN     = TRUE.

ASSIGN 
    menu-editor:READ-ONLY IN FRAME Dialog-Frame = TRUE.
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE browse-menu
RUN refresh-browse-menu IN THIS-PROCEDURE .
&ANALYZE-RESUME

/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Dialog-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Dialog-Frame Dialog-Frame
ON WINDOW-CLOSE OF FRAME Dialog-Frame /* Меню роли */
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL b-add-menu Dialog-Frame
ON CHOOSE OF b-add-menu IN FRAME Dialog-Frame /* Добавить */
DO:
        RUN add-menu-to-post IN THIS-PROCEDURE NO-ERROR.
        IF ERROR-STATUS:ERROR THEN
        DO:
            MESSAGE
                ERROR-STATUS:GET-MESSAGE(1)
                VIEW-AS ALERT-BOX ERROR.
            RETURN NO-APPLY.
        END.
        RUN refresh-browse-menu IN THIS-PROCEDURE.
    END.
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL b-del-menu Dialog-Frame
ON CHOOSE OF b-del-menu IN FRAME Dialog-Frame /* Удалить */
DO:
        if available menu-group then
        do:
            find first action-post-menu-group exclusive-lock
                where action-post-menu-group.db-num           = p-db-num
                  and action-post-menu-group.action-head-code = p-action-head-code
                  and action-post-menu-group.action-post-code = v-current-post-code
                  and action-post-menu-group.menu-code        = {&menu-code-main}
                  and action-post-menu-group.menu-group-code  = menu-group.menu-group-code
                no-error.
            if available action-post-menu-group then
                delete action-post-menu-group.
        end.
        RUN refresh-browse-menu IN THIS-PROCEDURE.
    END.
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL browse-menu Dialog-Frame
ON VALUE-CHANGED OF browse-menu IN FRAME Dialog-Frame
    DO:
        if available menu-group then 
        do:
            assign
                menu-editor = menu-group.menu-group-description
                .
        end.
        else 
        do:
            assign
                menu-editor = "":U
                .
        end.
        display
            menu-editor
            with frame {&frame-name}.
    END.
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Dialog-Frame 

/* ***************************  Main Block  *************************** */

IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
    THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

{ gbl/getcntxt.i get }
{ gbl/app_help.i }

{ adm/actn-gbl.i
  v-on-gbl
  no-error
}

MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
    ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:

    ASSIGN
        FRAME Dialog-Frame:TITLE = SUBSTITUTE( "Меню роли &1", p-action-post-name )
        v-current-post-code      = p-action-post-code
        .

    RUN enable_UI.
    RUN post_enable_UI.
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
    DISPLAY menu-editor
        WITH FRAME Dialog-Frame.
    ENABLE b-ok b-cancel b-help b-add-menu b-del-menu 
           browse-menu menu-editor
        WITH FRAME Dialog-Frame.
    VIEW FRAME Dialog-Frame.
    {&OPEN-BROWSERS-IN-QUERY-Dialog-Frame}
END PROCEDURE.
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE post_enable_UI Dialog-Frame 
PROCEDURE post_enable_UI :
    DISABLE
        b-ok
        b-cancel
        b-add-menu
        b-del-menu
        browse-menu
        WITH FRAME Dialog-Frame.
    ENABLE
        b-ok
        WHEN  (lookup  ( "b-add" , p-bttns) > 0 )
        b-cancel
        b-add-menu
        WHEN  (lookup  ( "b-add" , p-bttns) > 0 )
        b-del-menu
        WHEN  (lookup  ( "b-add" , p-bttns) > 0 )
        browse-menu
        WITH FRAME Dialog-Frame.
    VIEW FRAME Dialog-Frame.
    {&OPEN-BROWSERS-IN-QUERY-Dialog-Frame}
END PROCEDURE.
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE refresh-browse-menu Dialog-Frame 
PROCEDURE refresh-browse-menu :
DO
        ON ERROR UNDO, RETURN ERROR RETURN-VALUE
        :
        IF QUERY browse-menu:IS-OPEN THEN
            CLOSE QUERY browse-menu.
        OPEN QUERY browse-menu
            FOR EACH action-post-menu-group NO-LOCK
                WHERE action-post-menu-group.db-num           = p-db-num
                  AND action-post-menu-group.action-head-code = p-action-head-code
                  AND action-post-menu-group.action-post-code = v-current-post-code,
                FIRST menu-group NO-LOCK
                    WHERE menu-group.menu-code       = action-post-menu-group.menu-code
                      AND menu-group.menu-group-code = action-post-menu-group.menu-group-code
            BY menu-group.menu-group-code
            INDEXED-REPOSITION .
    END.
END PROCEDURE.
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE add-menu-to-post Dialog-Frame 
PROCEDURE add-menu-to-post :
    define buffer buf_menu-group            for menu-group.
    define buffer buf_action-post-menu-group for action-post-menu-group.
    define buffer buf_sel                   for temp_onewin_itemsSelected.

    do
        for buf_menu-group
          , buf_action-post-menu-group
        on error undo, return error
        :

        run onewin_clear in this-procedure.

        for each buf_menu-group no-lock
            where buf_menu-group.menu-code      = {&menu-code-main}
              and buf_menu-group.menu-group-id <> "all"
            by buf_menu-group.menu-group-name
            on error undo, return error
            :
            find first buf_action-post-menu-group no-lock
                where buf_action-post-menu-group.db-num           = p-db-num
                  and buf_action-post-menu-group.action-head-code = p-action-head-code
                  and buf_action-post-menu-group.action-post-code = v-current-post-code
                  and buf_action-post-menu-group.menu-code        = {&menu-code-main}
                  and buf_action-post-menu-group.menu-group-code  = buf_menu-group.menu-group-code
                no-error.
            run onewin_add-item in this-procedure (
                input string(buf_menu-group.menu-group-code)
                , input buf_menu-group.menu-group-name
                , input buf_menu-group.menu-group-description
                , input available buf_action-post-menu-group
                ).
        end.

        run gbl/onewin.w (
            input parparentproc
            , input 1
            , input "Выбор групп меню"
            , input "":U
            , input "":U
            , input table temp_onewin_items
            , output table temp_onewin_itemsSelected
            , output v-cur-ext-key
            , output v-accepted
            ).

        if v-accepted = yes then
        do transaction on error undo, return error:
            for each buf_action-post-menu-group exclusive-lock
                where buf_action-post-menu-group.db-num           = p-db-num
                  and buf_action-post-menu-group.action-head-code = p-action-head-code
                  and buf_action-post-menu-group.action-post-code = v-current-post-code
                on error undo, return error
                :
                find first buf_sel no-lock
                    where buf_sel.itmExtKey = string(buf_action-post-menu-group.menu-group-code)
                    no-error.
                if not available buf_sel then
                    delete buf_action-post-menu-group.
            end.

            assign
                v-next-code = 0
                .
            for each buf_action-post-menu-group no-lock
                where buf_action-post-menu-group.db-num           = p-db-num
                  and buf_action-post-menu-group.action-head-code = p-action-head-code
                :
                if buf_action-post-menu-group.action-post-menu-group-code > v-next-code then
                    assign
                        v-next-code = buf_action-post-menu-group.action-post-menu-group-code
                        .
            end.

            for each buf_sel no-lock:
                find first buf_action-post-menu-group exclusive-lock
                    where buf_action-post-menu-group.db-num           = p-db-num
                      and buf_action-post-menu-group.action-head-code = p-action-head-code
                      and buf_action-post-menu-group.action-post-code = v-current-post-code
                      and buf_action-post-menu-group.menu-code        = {&menu-code-main}
                      and buf_action-post-menu-group.menu-group-code  = integer(buf_sel.itmExtKey)
                    no-error.
                if not available buf_action-post-menu-group then
                do:
                    assign
                        v-next-code = v-next-code + 1
                        .
                    create buf_action-post-menu-group.
                    assign
                        buf_action-post-menu-group.db-num                      = p-db-num
                        buf_action-post-menu-group.action-head-code            = p-action-head-code
                        buf_action-post-menu-group.action-post-menu-group-code = v-next-code
                        buf_action-post-menu-group.action-post-code            = v-current-post-code
                        buf_action-post-menu-group.menu-code                   = {&menu-code-main}
                        buf_action-post-menu-group.menu-group-code             = integer(buf_sel.itmExtKey)
                        .
                    find first buf_menu-group no-lock
                        where buf_menu-group.menu-code       = {&menu-code-main}
                          and buf_menu-group.menu-group-code = integer(buf_sel.itmExtKey)
                        no-error.
                    if available buf_menu-group then
                        assign
                            buf_action-post-menu-group.menu-group-id = buf_menu-group.menu-group-id
                            .
                end.
            end.
        end.
    end.
END PROCEDURE.
&ANALYZE-RESUME