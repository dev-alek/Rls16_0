&ANALYZE-SUSPEND _VERSION-NUMBER AB_v10r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Dialog-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Dialog-Frame 

/*
Права роли
*/

/* ***************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */

DEFINE INPUT PARAMETER parparentproc       AS WIDGET-HANDLE NO-UNDO.
define input parameter p-bttns             as character     no-undo .
DEFINE INPUT PARAMETER p-db-num            AS INTEGER       NO-UNDO.
DEFINE INPUT PARAMETER p-action-head-code  AS INTEGER       NO-UNDO.
DEFINE INPUT PARAMETER p-action-post-code  AS INTEGER       NO-UNDO.
DEFINE INPUT PARAMETER p-action-post-name  AS CHARACTER     NO-UNDO.

define variable vss-revision    as character no-undo init "$Revision: e0fc85c3ab59, 1564, rls $":U .
define variable vss-author      as character no-undo init "$Author: PGridchina $":U .
define variable vss-date        as character no-undo init "$Date: 2018/11/06 01:41:34 $":U .
define variable vss-workfile    as character no-undo init "$Workfile: arole-right.w $":U .
define variable vss-archive     as character no-undo init "$Archive: str/arole-right.w $":U .
define variable vss-description as character no-undo init "Редактирование привязки группы прав к роли".

{ cmp/vssrevis.i }
{ cmp/str-glbl.i }
{ cmp/library.i  }
{ gbl/getcntxt.i def }
{ cmp/showinf.i  }
{ gbl/color.i    }
{ gbl/onewin.i   }
{ gbl/twowin.i   }

define variable v-ok                 as logical no-undo.
define variable v-on-gbl             as logical no-undo.
define variable v-yes                as logical no-undo.
define variable v-accepted           as logical no-undo.
define variable v-cur-ext-key        as character no-undo.
define variable v-next-code          as integer   no-undo.
define variable v-current-post-code  as integer   no-undo.
define variable v-action-role-context as character no-undo.

define temp-table tt-rights-select no-undo
    field action-item-code as integer
    field action-item-id   as character
    field action-item-name as character
    field selected         as logical

    index pi is primary unique
        action-item-code
    .

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Dialog-Box
&Scoped-define DB-AWARE no
&Scoped-define FRAME-NAME Dialog-Frame
&Scoped-define BROWSE-NAME browse-rights

&Scoped-define INTERNAL-TABLES action-role-item action-item action-group

&Scoped-define FIELDS-IN-QUERY-browse-rights action-role.action-role-code action-role.action-role-name action-role.action-role-context
&Scoped-define ENABLED-FIELDS-IN-QUERY-browse-rights
&Scoped-define SELF-NAME browse-rights
&Scoped-define OPEN-QUERY-browse-rights RUN refresh-browse-rights IN THIS-PROCEDURE .
&Scoped-define TABLES-IN-QUERY-browse-rights action-post-role ~
action-role
&Scoped-define FIRST-TABLE-IN-QUERY-browse-rights action-post-role
&Scoped-define FIELDS-IN-QUERY-browse-menu action-group.action-group-name action-item.action-item-name action-item.action-item-id
&Scoped-define ENABLED-FIELDS-IN-QUERY-browse-menu
&Scoped-define SELF-NAME browse-menu
&Scoped-define OPEN-QUERY-browse-menu RUN refresh-browse-menu IN THIS-PROCEDURE .
&Scoped-define TABLES-IN-QUERY-browse-menu action-role-item ~
action-item ~
action-group
&Scoped-define FIRST-TABLE-IN-QUERY-browse-menu action-role-item

&Scoped-define OPEN-BROWSERS-IN-QUERY-Dialog-Frame ~
    ~{&OPEN-QUERY-browse-rights}~
    ~{&OPEN-QUERY-browse-menu}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS b-ok b-cancel b-help browse-rights ~
browse-menu rights-editor menu-editor b-add-rights b-del-rights 
&Scoped-Define DISPLAYED-OBJECTS rights-editor menu-editor

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME


/* ************************  Function Prototypes ********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION-FORWARD get-action-role-context Dialog-Frame 
FUNCTION get-action-role-context RETURNS CHARACTER
    ( BUFFER buf_action-role FOR action-role )  FORWARD.

/* _UIB-CODE-BLOCK-END */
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

DEFINE BUTTON b-add-rights 
    LABEL "&Добавить" 
    SIZE 10 BY 1 TOOLTIP "Добавить группу прав".

DEFINE BUTTON b-del-rights 
    LABEL "&Удалить" 
    SIZE 10 BY 1 TOOLTIP "Удалить группу прав".

DEFINE VARIABLE rights-editor AS CHARACTER 
    VIEW-AS EDITOR SCROLLBAR-VERTICAL
    SIZE 60 BY 1.58 TOOLTIP "Описание"
    FGCOLOR 4 NO-UNDO.

DEFINE VARIABLE menu-editor AS CHARACTER 
    VIEW-AS EDITOR SCROLLBAR-VERTICAL
    SIZE 60 BY 1.58 TOOLTIP "Описание"
    FGCOLOR 4 NO-UNDO.

&ANALYZE-SUSPEND
DEFINE QUERY browse-rights FOR
    action-post-role,
    action-role SCROLLING.

DEFINE QUERY browse-menu FOR
    action-role-item,
    action-item,
    action-group SCROLLING.
&ANALYZE-RESUME


DEFINE BROWSE browse-rights
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS browse-rights Dialog-Frame _FREEFORM
    QUERY browse-rights DISPLAY
    action-role.action-role-code          COLUMN-LABEL "Код"      format ">>9"
    action-role.action-role-name          COLUMN-LABEL "Группа прав" format "x(38)"
/*    action-role.action-role-context       COLUMN-LABEL "Привязка" format "x(15)"*/
    get-action-role-context(BUFFER action-role) @ v-action-role-context COLUMN-LABEL "Привязка" format "x(15)"
    &ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 60 BY 8 ROW-HEIGHT-CHARS .53.



DEFINE BROWSE browse-menu
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS browse-menu Dialog-Frame _FREEFORM
    QUERY browse-menu DISPLAY
    action-group.action-group-name format "X(14)" column-label "Тема"
    action-item.action-item-name format "X(58)"
    action-item.action-item-id column-label "Идентификатор"
    &ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 60 BY 8 ROW-HEIGHT-CHARS .53.

/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Dialog-Frame
    b-ok AT ROW 1 COL 1
    b-cancel AT ROW 1 COL 11
    b-help AT ROW 1 COL 89.5
    b-add-rights AT ROW 2 COL 1
    b-del-rights AT ROW 2 COL 11
    browse-rights AT ROW 3.25 COL 1
    rights-editor AT ROW 12.25 COL 1 NO-LABEL
    browse-menu AT ROW 3.25 COL 62
    menu-editor AT ROW 12.25 COL 62 NO-LABEL
    SPACE(0.00) SKIP(0.28)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
    SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
    TITLE "Права роли"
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
    rights-editor:READ-ONLY IN FRAME Dialog-Frame = TRUE.

ASSIGN 
    menu-editor:READ-ONLY IN FRAME Dialog-Frame = TRUE.
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE browse-rights
RUN refresh-browse-rights IN THIS-PROCEDURE .
&ANALYZE-RESUME

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE browse-menu
RUN refresh-browse-menu IN THIS-PROCEDURE .
&ANALYZE-RESUME

/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Dialog-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Dialog-Frame Dialog-Frame
ON WINDOW-CLOSE OF FRAME Dialog-Frame /* Права роли */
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

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL b-add-rights Dialog-Frame
ON CHOOSE OF b-add-rights IN FRAME Dialog-Frame /* Добавить */
DO:
        RUN add-role-to-post-role IN THIS-PROCEDURE NO-ERROR.
        IF ERROR-STATUS:ERROR THEN
        DO:
            MESSAGE
                ERROR-STATUS:GET-MESSAGE(1)
                VIEW-AS ALERT-BOX ERROR.
            RETURN NO-APPLY.
        END.
        RUN refresh-browse-rights IN THIS-PROCEDURE.
        RUN refresh-browse-menu IN THIS-PROCEDURE.
    END.
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL b-del-rights Dialog-Frame
ON CHOOSE OF b-del-rights IN FRAME Dialog-Frame /* Удалить */
DO:
        if available action-role then
        do:
            find first action-post-role exclusive-lock
                where action-post-role.db-num           = p-db-num
                  and action-post-role.action-head-code = p-action-head-code
                  and action-post-role.action-post-code = v-current-post-code
                  and action-post-role.action-role-code = action-role.action-role-code
                no-error.
            if available action-post-role then
                delete action-post-role.
        end.
        RUN refresh-browse-rights IN THIS-PROCEDURE.
        RUN refresh-browse-menu IN THIS-PROCEDURE.
    END.
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL browse-rights Dialog-Frame
ON VALUE-CHANGED OF browse-rights IN FRAME Dialog-Frame
    DO:
        if available action-role then 
        do:
            assign
                rights-editor = action-role.action-role-description
                .
        end.
        else 
        do:
            assign
                rights-editor = "":U
                .
        end.
        display
            rights-editor
            with frame {&frame-name}.
        RUN refresh-browse-menu IN THIS-PROCEDURE.
    END.
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL browse-menu Dialog-Frame
ON VALUE-CHANGED OF browse-menu IN FRAME Dialog-Frame
    DO:
        if available action-item then 
        do:
            assign
                menu-editor = action-item.action-item-description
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
        FRAME Dialog-Frame:TITLE = SUBSTITUTE( "Права роли &1", p-action-post-name )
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
    DISPLAY rights-editor menu-editor
        WITH FRAME Dialog-Frame.
    ENABLE b-ok b-cancel b-help b-add-rights b-del-rights 
           browse-rights browse-menu rights-editor menu-editor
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
        b-add-rights
        b-del-rights
        browse-rights
        browse-menu
        WITH FRAME Dialog-Frame.
    ENABLE
        b-ok
        WHEN  (lookup  ( "b-add" , p-bttns) > 0 )
        b-cancel
        b-add-rights
        WHEN  (lookup  ( "b-add" , p-bttns) > 0 )
        b-del-rights
        WHEN  (lookup  ( "b-add" , p-bttns) > 0 )
        browse-rights
        browse-menu
        WITH FRAME Dialog-Frame.
    VIEW FRAME Dialog-Frame.
    {&OPEN-BROWSERS-IN-QUERY-Dialog-Frame}
END PROCEDURE.
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE refresh-browse-rights Dialog-Frame 
PROCEDURE refresh-browse-rights :
DO
        ON ERROR UNDO, RETURN ERROR RETURN-VALUE
        :
        IF QUERY browse-rights:IS-OPEN THEN
            CLOSE QUERY browse-rights.
        OPEN QUERY browse-rights
            FOR EACH action-post-role NO-LOCK
                WHERE action-post-role.db-num           = p-db-num
                  AND action-post-role.action-head-code = p-action-head-code
                  AND action-post-role.action-post-code = v-current-post-code,
                FIRST action-role NO-LOCK
                    WHERE action-role.db-num           = action-post-role.db-num
                      AND action-role.action-head-code = action-post-role.action-head-code
                      AND action-role.action-role-code = action-post-role.action-role-code
            BY action-role.action-role-code
            INDEXED-REPOSITION .
    END.
END PROCEDURE.
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE refresh-browse-menu Dialog-Frame 
PROCEDURE refresh-browse-menu :
    DO
        ON ERROR UNDO, RETURN ERROR RETURN-VALUE
        :
        IF QUERY browse-menu:IS-OPEN THEN
            CLOSE QUERY browse-menu.
        IF NOT AVAILABLE action-role THEN RETURN.
        OPEN QUERY browse-menu
            FOR EACH action-role-item NO-LOCK
                WHERE action-role-item.db-num           = p-db-num
                  AND action-role-item.action-head-code = p-action-head-code
                  AND action-role-item.action-role-code = action-role.action-role-code,
                FIRST action-item NO-LOCK
                    WHERE action-item.action-head-code = action-role-item.action-head-code
                      AND action-item.action-item-code = action-role-item.action-item-code,
                FIRST action-group NO-LOCK
                    WHERE action-group.action-head-code = action-item.action-head-code
                      AND action-group.action-group-id = action-item.action-group-id
            BY action-group.action-group-id
            INDEXED-REPOSITION .
    END.
END PROCEDURE.
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE add-role-to-post-role Dialog-Frame 
PROCEDURE add-role-to-post-role :
    define buffer buf_action-role      for action-role.
    define buffer buf_action-post-role for action-post-role.
    define buffer buf_sel              for temp_onewin_itemsSelected.

    do
        for buf_action-role
          , buf_action-post-role
        on error undo, return error
        :

        run onewin_clear in this-procedure.

        for each buf_action-role no-lock
            where buf_action-role.db-num           = p-db-num
              and buf_action-role.action-head-code = p-action-head-code
            by buf_action-role.action-role-name
            on error undo, return error
            :
            find first buf_action-post-role no-lock
                where buf_action-post-role.db-num           = p-db-num
                  and buf_action-post-role.action-head-code = p-action-head-code
                  and buf_action-post-role.action-post-code = v-current-post-code
                  and buf_action-post-role.action-role-code = buf_action-role.action-role-code
                no-error.
            run onewin_add-item in this-procedure (
                input string(buf_action-role.action-role-code)
                , input buf_action-role.action-role-name
                , input buf_action-role.action-role-context
                , input available buf_action-post-role
                ).
        end.

        run gbl/onewin.w (
            input parparentproc
            , input 1
            , input "Выбор групп прав"
            , input "":U
            , input "":U
            , input table temp_onewin_items
            , output table temp_onewin_itemsSelected
            , output v-cur-ext-key
            , output v-accepted
            ).

        if v-accepted = yes then
        do transaction on error undo, return error:
            for each buf_action-post-role exclusive-lock
                where buf_action-post-role.db-num           = p-db-num
                  and buf_action-post-role.action-head-code = p-action-head-code
                  and buf_action-post-role.action-post-code = v-current-post-code
                on error undo, return error
                :
                find first buf_sel no-lock
                    where buf_sel.itmExtKey = string(buf_action-post-role.action-role-code)
                    no-error.
                if not available buf_sel then
                    delete buf_action-post-role.
            end.

            assign
                v-next-code = 0
                .
            for each buf_action-post-role no-lock
                where buf_action-post-role.db-num           = p-db-num
                  and buf_action-post-role.action-head-code = p-action-head-code
                :
                if buf_action-post-role.action-post-role-code > v-next-code then
                    assign
                        v-next-code = buf_action-post-role.action-post-role-code
                        .
            end.

            for each buf_sel no-lock:
                find first buf_action-post-role exclusive-lock
                    where buf_action-post-role.db-num           = p-db-num
                      and buf_action-post-role.action-head-code = p-action-head-code
                      and buf_action-post-role.action-post-code = v-current-post-code
                      and buf_action-post-role.action-role-code = integer(buf_sel.itmExtKey)
                    no-error.
                if not available buf_action-post-role then
                do:
                    assign
                        v-next-code = v-next-code + 1
                        .
                    create buf_action-post-role.
                    assign
                        buf_action-post-role.db-num                = p-db-num
                        buf_action-post-role.action-head-code      = p-action-head-code
                        buf_action-post-role.action-post-role-code = v-next-code
                        buf_action-post-role.action-post-code      = v-current-post-code
                        buf_action-post-role.action-role-code      = integer(buf_sel.itmExtKey)
                        buf_action-post-role.action-role-context   = "":U
                        .
                end.
            end.
        end.
    end.
END PROCEDURE.
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE procedure-get-action-role-context Dialog-Frame 
PROCEDURE procedure-get-action-role-context :
    /* -----------------------------------------------------------
      Purpose:
      Parameters:  <none>
      Notes:
    -------------------------------------------------------------*/
    define input  parameter p-action-context as character no-undo .
    define output parameter p-action-name    as character no-undo .

    do
        on error undo, return error return-value
        :
        case p-action-context
            :
            when {&cntxt-global}
            then 
                do:
                    assign
                        p-action-name = "Без привязки"
                        .
                end.
            when {&cntxt-firm}
            then 
                do:
                    assign
                        p-action-name = "фирма"
                        .
                end.
            when {&cntxt-object}
            then 
                do:
                    assign
                        p-action-name = "объект"
                        .
                end.
            otherwise 
            do:
                message
                    vss-workfile vss-revision vss-description skip
                    "Незвестное значение контекста" skip
                    "p-action-context" p-action-context skip
                    view-as alert-box error .
            end.

        end case .
    end.
END PROCEDURE.
&ANALYZE-RESUME


/* ************************  Function Implementations ***************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _FUNCTION get-action-role-context Dialog-Frame 
FUNCTION get-action-role-context RETURNS CHARACTER
    ( BUFFER buf_action-role FOR action-role ) :
    /*------------------------------------------------------------------------------
       Purpose:
        Notes:
    ------------------------------------------------------------------------------*/

    define variable v-return-value as character no-undo .

    run procedure-get-action-role-context in this-procedure
        (input  buf_action-role.action-role-context
        ,output v-return-value
        ) .

    return v-return-value .

END FUNCTION.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME