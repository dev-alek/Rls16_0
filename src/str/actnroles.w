&ANALYZE-SUSPEND _VERSION-NUMBER AB_v10r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ub               PROGRESS
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Dialog-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Dialog-Frame 
/*
Справочник ролей
*/

/* ***************************  Definitions  ************************** */

define input  parameter       parparentproc      as widget-handle no-undo .
define input  parameter       p-bttns            as character     no-undo .
define input-output parameter p-context          AS character     no-undo .
define OUTPUT parameter       p-action-role-code as integer       no-undo .
define INPUT-OUTPUT parameter p-rid-list         as character     no-undo .
define INPUT  parameter       p-db-num           as integer       no-undo .

define variable vss-revision    as character no-undo init "$Revision: 4886e87b5a2b, 3169, rls $":U .
define variable vss-author      as character no-undo init "$Author: DRuban $":U .
define variable vss-date        as character no-undo init "$Date: 2022/12/27 12:54:23 $":U .
define variable vss-workfile    as character no-undo init "$Workfile: actnroles.w $":U .
define variable vss-archive     as character no-undo init "$Archive: str/actnroles.w $":U .
define variable vss-description as character no-undo init "Справочник ролей".
{ cmp/vssrevis.i }
{ cmp/str-glbl.i }
{ cmp/library.i  }
{ cmp/showinf.i  }
{ cmp/mrk-strf.i }
{ gbl/getcntxt.i def }
{ str/actntw.i   }
{ gbl/onewin.i   }
{ gbl/color.i    }
{gbl/waitfram.i}
{ gbl/prn-lib.i "new shared" }

define variable v-current-db-num              as integer   no-undo .
define variable v-can-edit-action-role        as logical   no-undo .
define variable v-on-gbl                      as logical   no-undo.

define variable v-ok                          as logical   no-undo .

define temp-table temp_filter-fields no-undo
    field action-post-code as integer
    field record-on        as logical

    index pi is primary unique
    action-post-code
    .


/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Dialog-Box
&Scoped-define DB-AWARE no
&Scoped-define FRAME-NAME Dialog-Frame
&Scoped-define BROWSE-NAME browse-action-role
&Scoped-define INTERNAL-TABLES action-post temp_filter-fields
&Scoped-define FIELDS-IN-QUERY-browse-action-role action-post.action-post-code action-post.action-post-name
&Scoped-define ENABLED-FIELDS-IN-QUERY-browse-action-role   
&Scoped-define SELF-NAME browse-action-role
&Scoped-define OPEN-QUERY-browse-action-role RUN refresh-query-action-role IN THIS-PROCEDURE .
&Scoped-define TABLES-IN-QUERY-browse-action-role action-post ~
temp_filter-fields
&Scoped-define FIRST-TABLE-IN-QUERY-browse-action-role action-post
&Scoped-define SECOND-TABLE-IN-QUERY-browse-action-role temp_filter-fields
&Scoped-define OPEN-BROWSERS-IN-QUERY-Dialog-Frame {&OPEN-QUERY-browse-action-role}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS b-quit b-rights b-menu b-user  browse-action-role
&Scoped-Define DISPLAYED-OBJECTS

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME/* ***********************  Control Definitions  ********************** */

DEFINE BUTTON b-rights 
    LABEL "&Права" 
    SIZE 9 BY 1 TOOLTIP "Права".


DEFINE BUTTON b-menu 
    LABEL "&Меню" 
    SIZE 9 BY 1 TOOLTIP "Меню".

DEFINE BUTTON b-user 
    LABEL "&Пользователи" 
    SIZE 14 BY 1 TOOLTIP "Пользователи".


DEFINE BUTTON b-quit AUTO-END-KEY 
    LABEL "&Выход" 
    SIZE 10 BY 1.

&ANALYZE-SUSPEND
DEFINE QUERY browse-action-role FOR 
    action-post, 
    temp_filter-fields SCROLLING.
&ANALYZE-RESUME

DEFINE BROWSE browse-action-role
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS browse-action-role Dialog-Frame _FREEFORM
    QUERY browse-action-role DISPLAY
    action-post.action-post-code COLUMN-LABEL "Код"       format ">>9"
    action-post.action-post-name COLUMN-LABEL "Роль" format "x(43)"
    &ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 50 BY 10.75 ROW-HEIGHT-CHARS .62.

/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Dialog-Frame
    b-quit AT ROW 1.1 COL 1
    b-rights AT ROW 1.1 COL 11.1
    b-menu AT ROW 1.1 COL 20.3
    b-user AT ROW 1.1 COL 29.5
    browse-action-role AT ROW 2.1 COL 1
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
    SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
    TITLE "Роли"
    SIZE 53 BY 14
    CANCEL-BUTTON b-quit. 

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


&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE browse-action-role
RUN refresh-query-action-role IN THIS-PROCEDURE .
&ANALYZE-RESUME

/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Dialog-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Dialog-Frame Dialog-Frame
ON WINDOW-CLOSE OF FRAME Dialog-Frame /* Роли */
    DO:
        APPLY "END-ERROR":U TO SELF.
    END.
&ANALYZE-RESUME


/* b-rights — права                                                      */
&Scoped-define SELF-NAME b-rights
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL b-rights Dialog-Frame
ON CHOOSE OF b-rights IN FRAME Dialog-Frame /* Права */
   DO:
        if available action-post then
            run str/arole-right.w ( input parparentproc
                                  , input if  v-cntxt-db-num eq 0 then p-bttns else ""
                                  , input action-post.db-num
                                  , input action-post.action-head-code
                                  , input action-post.action-post-code
                                  , input action-post.action-post-name
                                  ) no-error.

   END.

&ANALYZE-RESUME


/* b-menu — меню                                                         */
&Scoped-define SELF-NAME b-menu
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL b-menu Dialog-Frame
ON CHOOSE OF b-menu IN FRAME Dialog-Frame /* Меню */
 DO:
        if available action-post then
            run str/arole-menu.w ( input parparentproc
                                 , input if  v-cntxt-db-num eq 0 then p-bttns else ""
                                 , input action-post.db-num
                                 , input action-post.action-head-code
                                 , input action-post.action-post-code
                                 , input action-post.action-post-name
                                 ) no-error.
    END.
&ANALYZE-RESUME

/* b-user — меню                                                         */
&Scoped-define SELF-NAME b-user
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL b-user Dialog-Frame
ON CHOOSE OF b-user IN FRAME Dialog-Frame /* Меню */
DO:
   define variable vUser as class ibs.th.ref.roleuser no-undo.
   if available action-post 
   then do:
      vUser = new ibs.th.ref.roleuser(action-post.action-post-code).
      wait-for  System.Windows.Forms.Application:Run (vUser) .
      
   end.
   finally:
      delete object vUser no-error.
   end finally.
END.
&ANALYZE-RESUME


&Scoped-define SELF-NAME b-quit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL b-quit Dialog-Frame
ON CHOOSE OF b-quit IN FRAME Dialog-Frame /* Выход */
    DO:
        assign
            p-rid-list         = ""
            p-action-role-code = ?
            .
    END.
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL browse-action-role Dialog-Frame
ON VALUE-CHANGED OF browse-action-role IN FRAME Dialog-Frame
    DO:
    END.
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Dialog-Frame 

/* ***************************  Main Block  *************************** */

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */


IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
    THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.
{ gbl/getcntxt.i get }

{ gbl/chk-actg.i
      v-cntxt-db-num
      v-cntxt-userid
      {&action-head-code-main}
      "'actn_actn-lookup':U"
      {&cntxt-global}
      0
      '':U
      0
      0
      0
      0
      false
      v-ok
    }
IF NOT v-ok then 
do:
    message
        "У вас нет прав для просмотра справочника прав"
        view-as alert-box information.
    return.
end.

&scop b-quit ~{&b-exit~}
{ gbl/hot-key.i b-quit }
{ gbl/brwrefre.i
  "run refresh-query-action-role in this-procedure ."
   }
{ adm/actn-gbl.i
  v-on-gbl
  no-error
}

MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
    ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:

if p-db-num = 0 then do:
    assign
        v-current-db-num = v-cntxt-db-num
        .
  end.
  else v-current-db-num = p-db-num .
  if v-on-gbl then v-current-db-num = 0.
  
    run can-edit-action-role
        (input  v-current-db-num
        ,output v-can-edit-action-role
        ) .


    run init-action-post-role IN THIS-PROCEDURE .
    run assign-filter-mark-role IN THIS-PROCEDURE ( input "":U ) .
    RUN enable_UI.
    RUN post_enable_UI.
    WAIT-FOR GO OF FRAME {&FRAME-NAME}.
END.
RUN disable_UI.

&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE assign-filter-mark-role Dialog-Frame 
PROCEDURE assign-filter-mark-role :
    define input parameter p-name-filter         as character        no-undo.
    define buffer buf_action-post                for action-post .
    define buffer buf_temp_filter-fields         for temp_filter-fields .

    do
        on error undo, return error
        :
        for each buf_action-post no-lock
            where buf_action-post.db-num           = v-current-db-num
            and   buf_action-post.action-head-code = {&action-head-code-main}
            :
            find first buf_temp_filter-fields
                where buf_temp_filter-fields.action-post-code = buf_action-post.action-post-code
                no-error.
            if not available buf_temp_filter-fields
                then 
            do:
                create buf_temp_filter-fields.
                assign
                    buf_temp_filter-fields.action-post-code = buf_action-post.action-post-code
                    buf_temp_filter-fields.record-on        = no
                    .
            end.

            if ( p-name-filter = "":U )
                OR index( string(buf_action-post.action-post-code), p-name-filter ) <> 0
                or index( buf_action-post.action-post-name, p-name-filter ) <> 0
                then 
            do:
                assign
                    buf_temp_filter-fields.record-on = yes
                    .
            end.
            else 
            do:
                assign
                    buf_temp_filter-fields.record-on = no
                    .
            end.
        end.
    end.
END PROCEDURE. /* assign-filter-mark-role */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE init-action-post-role Dialog-Frame 
PROCEDURE init-action-post-role :
    define variable v-role-code as integer   no-undo.
    define variable v-role-name as character no-undo.

    define buffer buf_action-post for action-post.

    do on error undo, return error return-value:
        do v-role-code = 1 to 9:
            case v-role-code:
                when 1 then v-role-name = "Технический администратор":U.
                when 2 then v-role-name = "Администратор ИБ":U.
                when 3 then v-role-name = "Технический аудитор":U.
                when 4 then v-role-name = "Территориальный менеджер":U.
                when 5 then v-role-name = "Управляющий АЗК":U.
                when 6 then v-role-name = "Старший смены":U.
                when 7 then v-role-name = "Кассир":U.
                when 8 then v-role-name = "Ассистент по приходованию товаров":U.
                when 9 then v-role-name = "Инвентаризационная комиссия":U.
            end case.

            find first buf_action-post exclusive-lock
                where buf_action-post.db-num           = v-current-db-num
                and   buf_action-post.action-head-code = {&action-head-code-main}
                and   buf_action-post.action-post-code = v-role-code
                no-error.
            if not available buf_action-post then
            do:
                create buf_action-post.
                assign
                    buf_action-post.db-num           = v-current-db-num
                    buf_action-post.action-head-code = {&action-head-code-main}
                    buf_action-post.action-post-code = v-role-code
                    buf_action-post.action-post-name = v-role-name
                    .
            end.
        end.
    end.
END PROCEDURE.
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE can-edit-action-role Dialog-Frame 
PROCEDURE can-edit-action-role :
    /* -----------------------------------------------------------
      Purpose:
      Parameters:  p-db-num, p-can-edit
      Notes:
    -------------------------------------------------------------*/
    define input  parameter p-db-num   as integer   no-undo .
    define output parameter p-can-edit as logical   no-undo .

    define buffer buf_db for ub.db .

    do
        on error undo, return error return-value
        :
        find first buf_db no-lock
            where buf_db.db-num = p-db-num
            no-error .
        if not available buf_db
            then 
        do:
            message
                vss-workfile vss-revision vss-description skip
                "Внутренняя ошибка" skip
                "Неизвестный номер БД" p-db-num skip
                view-as alert-box error .
            undo, return error return-value .
        end.

        assign
            p-can-edit = (p-db-num = v-cntxt-db-num
                    or
                    buf_db.db-key = '':U
                   )
            .
    end.
END PROCEDURE.

&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI Dialog-Frame  _DEFAULT-DISABLE
PROCEDURE disable_UI :
    /*------------------------------------------------------------------------------
      Purpose:     DISABLE the User Interface
      Parameters:  <none>
      Notes:
    ------------------------------------------------------------------------------*/
    HIDE FRAME Dialog-Frame.
END PROCEDURE.
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI Dialog-Frame  _DEFAULT-ENABLE
PROCEDURE enable_UI :
    /*------------------------------------------------------------------------------
      Purpose:     ENABLE the User Interface
      Parameters:  <none>
      Notes:
    ------------------------------------------------------------------------------*/
    ENABLE b-quit 
        b-rights b-menu b-user
        browse-action-role 
        WITH FRAME Dialog-Frame.
    VIEW FRAME Dialog-Frame.
    {&OPEN-BROWSERS-IN-QUERY-Dialog-Frame}
END PROCEDURE.
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE local-open-query-action-role Dialog-Frame 
PROCEDURE local-open-query-action-role :
    define variable v-num-db    as integer      no-undo.

    do
        with frame {&frame-name}
        on error undo, return error return-value
        :

        v-num-db = if v-on-gbl then 0
                   else v-current-db-num
        .
        if query browse-action-role:is-open then close query browse-action-role.
        open query browse-action-role
        for each action-post no-lock
                where action-post.db-num           = v-num-db
                and   action-post.action-head-code = {&action-head-code-main},
            first temp_filter-fields
                where temp_filter-fields.action-post-code = action-post.action-post-code
                and   temp_filter-fields.record-on        = yes
            by action-post.action-post-code
            indexed-reposition .
         end.
END PROCEDURE.
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE post_enable_UI Dialog-Frame 
PROCEDURE post_enable_UI :
    /*------------------------------------------------------------------------------
      Purpose:     ENABLE the User Interface
      Parameters:  <none>
      Notes:
    ------------------------------------------------------------------------------*/

    /*DISABLE
        b-quit
        b-rights
        b-menu
        
        browse-action-role
        WITH FRAME Dialog-Frame. */
    ENABLE
        b-quit
        b-rights   
       /* WHEN  (lookup  ( "b-add" , p-bttns) > 0 ) */
        b-menu
        b-user   
      /*  WHEN  (lookup  ( "b-add" , p-bttns) > 0 ) */
        browse-action-role
        WITH FRAME Dialog-Frame.
    { gbl/chk-actg.i
      v-cntxt-db-num
      v-cntxt-userid
      {&action-head-code-main}
      "'actn_actn-update':U"
      {&cntxt-global}
      0
      '':U
      0
      0
      0
      0
      FALSE
      v-ok
    }
    /* if v-ok = FALSE or 
      (v-on-gbl and v-cntxt-db-num <> 0)
        then 
    do:
        disable
            b-rights
            b-menu
            
            WITH FRAME Dialog-Frame.
    end. */

    VIEW FRAME Dialog-Frame.
    {&OPEN-BROWSERS-IN-QUERY-Dialog-Frame}
END PROCEDURE.
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE refresh-query-action-role Dialog-Frame 
PROCEDURE refresh-query-action-role :
    do
        on error undo, return error return-value
        :
        run local-open-query-action-role in this-procedure .
    end.
END PROCEDURE.
&ANALYZE-RESUME

/* кнопки для onewin.w */
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE onewin_get-bttns Dialog-Frame 
PROCEDURE onewin_get-bttns :
    define output parameter p-bttns as character no-undo.
    assign
        p-bttns = "b-exit,b-close,bt-not-sel-sel,bt-not-sel-all,bt-not-sel-desel-all,bt-not-sel-reverse" .
END PROCEDURE.
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE onewin_custom-add-item Dialog-Frame 
PROCEDURE onewin_custom-add-item :
    define input parameter p-onewin-handle as handle no-undo.
END PROCEDURE.
&ANALYZE-RESUME