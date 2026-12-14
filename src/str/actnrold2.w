&ANALYZE-SUSPEND _VERSION-NUMBER AB_v10r12 GUI
&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Dialog-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Dialog-Frame

define variable vss-revision    as character no-undo init "$Revision: aea5316774be, 0, rls $":U .
define variable vss-author      as character no-undo init "$Author: expertek $":U .
define variable vss-date        as character no-undo init "$Date: Mon Jan 27 18:27:46 2014 +0400 $":U .
define variable vss-workfile    as character no-undo init "$Workfile: actnrold2.w $":U .
define variable vss-archive     as character no-undo init "$Archive: str/actnrold2.w $":U .
define variable vss-description as character no-undo init "Редактирование роли".
{ cmp/vssrevis.i }
{ cmp/str-glbl.i }
{ cmp/library.i  }

define input        parameter parparentproc as widget-handle no-undo .
DEFINE INPUT        PARAMETER p-edit-mode   AS LOGICAL       NO-UNDO.
DEFINE INPUT-OUTPUT PARAMETER p-recid       AS RECID         NO-UNDO.

/*DEFINE VARIABLE v-context           AS CHARACTER NO-UNDO .
DEFINE VARIABLE v-context-name      AS CHARACTER NO-UNDO .
DEFINE VARIABLE v-context-list      AS CHARACTER NO-UNDO .
DEFINE VARIABLE v-context-list-name AS CHARACTER NO-UNDO INITIAL "Без привязки,Фирма,Объект" . */
DEFINE VARIABLE v-db-num            AS INTEGER   NO-UNDO.

DEFINE BUFFER buf_sys-ctrl          FOR sys-ctrl.

&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK

&Scoped-define PROCEDURE-TYPE Dialog-Box
&Scoped-define DB-AWARE no

&Scoped-define FRAME-NAME Dialog-Frame

&Scoped-Define ENABLED-OBJECTS b-quit b-exit v-name /* v-description c-context */
&Scoped-Define DISPLAYED-OBJECTS v-name /* v-description c-context */

&ANALYZE-RESUME

DEFINE BUTTON b-exit AUTO-GO
     LABEL "&Ввод"
     SIZE 10 BY 1
     BGCOLOR 8 .

DEFINE BUTTON b-quit AUTO-END-KEY
     LABEL "&Отмена"
     SIZE 10 BY 1
     BGCOLOR 8 .

/* 
DEFINE VARIABLE c-context AS CHARACTER FORMAT "X(12)":U INITIAL "Без привязки"
     LABEL "Привязка"
     VIEW-AS COMBO-BOX INNER-LINES 5
     LIST-ITEMS "Без привязки","Фирма","Объект"
     DROP-DOWN-LIST
     SIZE 16 BY 1 NO-UNDO.
*/

DEFINE VARIABLE v-description AS INTEGER FORMAT ">>>>>>9"
     LABEL "Роль"
     VIEW-AS FILL-IN
     SIZE 20 BY 1 NO-UNDO.

DEFINE VARIABLE v-name AS INTEGER FORMAT ">>>>>>9"
     LABEL "Должность"
     VIEW-AS FILL-IN
     SIZE 20 BY 1 NO-UNDO.

DEFINE FRAME Dialog-Frame
     b-exit AT ROW 1 COL 1.1
     b-quit AT ROW 1 COL 11.3
     v-name AT ROW 4.19 COL 11 COLON-ALIGNED WIDGET-ID 4
     v-description AT ROW 2.88 COL 11 COLON-ALIGNED WIDGET-ID 2
     /* c-context AT ROW 5.54 COL 11 COLON-ALIGNED WIDGET-ID 8 */
     SPACE(1) SKIP(2.56)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE
         TITLE "Роли"
         DEFAULT-BUTTON b-exit CANCEL-BUTTON b-quit WIDGET-ID 100.

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
ASSIGN
       FRAME Dialog-Frame:SCROLLABLE       = FALSE
       FRAME Dialog-Frame:HIDDEN           = TRUE.

&ANALYZE-RESUME

&Scoped-define SELF-NAME Dialog-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Dialog-Frame Dialog-Frame
ON WINDOW-CLOSE OF FRAME Dialog-Frame
DO:
  APPLY "END-ERROR":U TO SELF.
END.

&ANALYZE-RESUME

&Scoped-define SELF-NAME b-exit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL b-exit Dialog-Frame
ON CHOOSE OF b-exit IN FRAME Dialog-Frame
DO:
   ASSIGN
      v-name
      v-description
      /* c-context */
   .
/*    
RUN name-to-cntxt IN THIS-PROCEDURE ( INPUT  c-context
                                      , OUTPUT v-context
                                      ) NO-ERROR.  
*/

   RUN check-role IN THIS-PROCEDURE ( v-name ) NO-ERROR.
   IF p-edit-mode THEN DO:
      RUN update-role IN THIS-PROCEDURE NO-ERROR.
   END.
   ELSE DO:
      RUN create-role IN THIS-PROCEDURE NO-ERROR.
   END.
   IF ERROR-STATUS:ERROR THEN DO:
      MESSAGE RETURN-VALUE SKIP
              ERROR-STATUS:GET-MESSAGE(1)
      VIEW-AS ALERT-BOX.
      UNDO, RETURN NO-APPLY.
   END.
END.

&ANALYZE-RESUME

/*
&Scoped-define SELF-NAME c-context
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL c-context Dialog-Frame
ON VALUE-CHANGED OF c-context IN FRAME Dialog-Frame
DO:
  RUN name-to-cntxt IN THIS-PROCEDURE ( INPUT  c-context
                                      , OUTPUT v-context
                                      ) NO-ERROR.
  IF ERROR-STATUS:ERROR THEN DO:
     MESSAGE RETURN-VALUE SKIP
             ERROR-STATUS:GET-MESSAGE(1)
     VIEW-AS ALERT-BOX.
     UNDO, RETURN NO-APPLY.
  END.
END.
&ANALYZE-RESUME
  */

&Scoped-define SELF-NAME v-name
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL v-name Dialog-Frame
ON LEAVE OF v-name IN FRAME Dialog-Frame
DO:
/*    apply "VALUE-CHANGED" TO c-context.
    IF ERROR-STATUS:ERROR THEN DO:
       MESSAGE RETURN-VALUE SKIP
               ERROR-STATUS:GET-MESSAGE(1)
       VIEW-AS ALERT-BOX.
       UNDO, RETURN NO-APPLY.
    END. */
END.

&ANALYZE-RESUME

&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Dialog-Frame

IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:

/*  { gbl/app_help.i }*/

/*   v-context-list = {&cntxt-global} + ',' + {&cntxt-firm} + ',' + {&cntxt-object}. */
  FIND FIRST buf_sys-ctrl NO-LOCK NO-ERROR.
  IF NOT AVAILABLE buf_sys-ctrl THEN DO:
     RETURN ERROR ERROR-STATUS:GET-MESSAGE(1).
  END.
  ASSIGN
    v-db-num = buf_sys-ctrl.db-num
  .
  RELEASE buf_sys-ctrl.

  IF p-edit-mode THEN DO:
     FIND FIRST action-post-role WHERE RECID(action-post-role) = p-recid
                                  NO-ERROR
                                  NO-WAIT.
     IF LOCKED action-post-role THEN DO:
        RETURN ERROR "Роль сейчас недоступна для правки, попробуйте позже".
     END.
     IF NOT AVAILABLE action-post-role THEN DO:
        RETURN ERROR SUBSTITUTE("Не найдена роль RECID: &1", p-recid ).
     END.
     ASSIGN
        v-name        = action-post-role.action-post-code
        v-description = action-post-role.action-role-code
/*        v-context     = action-post-role.action-role-context*/
     .

/*
     RUN cntxt-to-name ( INPUT  v-context
                       , OUTPUT v-context-name
                       ) .
*/
     ASSIGN
  /*      c-context = v-context-name */
        FRAME Dialog-Frame:TITLE = "Редактирование роли"
     .

  END.
  ELSE DO:
     ASSIGN
        FRAME Dialog-Frame:TITLE = "Создание роли"
     .
  END.

  RUN enable_UI.
  IF p-edit-mode THEN DO:
      RUN post_enable_UI.
  END.
  APPLY "ENTRY" TO v-name.

  WAIT-FOR GO OF FRAME {&FRAME-NAME}.
END.
RUN disable_UI.

&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE check-role Dialog-Frame
PROCEDURE check-role :
DEFINE INPUT PARAMETER p-name AS INTEGER NO-UNDO.

DEFINE BUFFER buf_action-post-role FOR action-post-role.

IF p-name = 0 THEN DO:
   RETURN ERROR "Заполните должность" .
END.
IF NOT p-edit-mode THEN DO:
   IF CAN-FIND( FIRST buf_action-post-role WHERE buf_action-post-role.db-num              = v-db-num
                                          AND buf_action-post-role.action-head-code    = {&action-head-code-main}
                                          AND buf_action-post-role.action-post-code    = p-name
                                          AND buf_action-post-role.action-role-code    = v-description
                                        /*  AND buf_action-post-role.action-role-context = v-context */
                                       NO-LOCK
         ) THEN DO:
   RETURN ERROR "Связь уже существует".
   END.
END.
else do:
   IF CAN-FIND( FIRST buf_action-post-role WHERE buf_action-post-role.db-num              = v-db-num
                                          AND buf_action-post-role.action-head-code    = {&action-head-code-main}
                                          AND buf_action-post-role.action-post-code    = p-name
                                          AND buf_action-post-role.action-role-code    = v-description
/*                                          AND buf_action-post-role.action-role-context = v-context */
                                          AND RECID(buf_action-post-role) <> RECID(action-post-role)
                                       NO-LOCK
         ) THEN DO:
   RETURN ERROR "Связь уже существует".
   END.

end.
END PROCEDURE.

&ANALYZE-RESUME

/*
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE cntxt-to-name Dialog-Frame
PROCEDURE cntxt-to-name :
DEFINE INPUT  PARAMETER p-context AS CHARACTER NO-UNDO.
DEFINE OUTPUT PARAMETER p-name    AS CHARACTER NO-UNDO.

DEFINE VARIABLE         v-i       AS INTEGER   NO-UNDO.

    DO
    ON ERROR UNDO, RETURN ERROR return-value
    :
       v-i = lookup( p-context, v-context-list, ",":U ) .
       IF v-i <= 0
       OR v-i > NUM-ENTRIES( v-context-list-name )
       THEN DO:
           RETURN ERROR "Неизвестный контекст" .
       END.
       p-name = ENTRY( v-i, v-context-list-name ) .

    END.
END PROCEDURE.
  */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE create-role Dialog-Frame
PROCEDURE create-role :
    DEFINE VARIABLE v-action-post-role-code AS INTEGER NO-UNDO.
    DO TRANSACTION
    ON ERROR UNDO, RETURN ERROR RETURN-VALUE
    :
        RUN check-role IN THIS-PROCEDURE ( INPUT v-name ).
/*        RUN name-to-cntxt IN THIS-PROCEDURE ( INPUT  c-context
                                            , OUTPUT v-context
                                            ).*/

        ASSIGN
           v-action-post-role-code = NEXT-VALUE(s-action-post-role)
        .

        CREATE action-post-role.
        ASSIGN
           action-post-role.db-num                   = v-db-num
           action-post-role.action-head-code         = {&action-head-code-main}
           action-post-role.action-post-role-code    = v-action-post-role-code
/*           action-post-role.action-role-context      = v-context*/
           action-post-role.action-post-code         = v-name
           action-post-role.action-role-code         = v-description
           action-post-role.host-code                = 0
           action-post-role.obj-type                 = "":U
           action-post-role.obj-code                 = 0
           action-post-role.gds-grp-code             = 0
           action-post-role.gds-code                 = 0
           action-post-role.cli-grp-code             = 0
           action-post-role.whole-send-news          = 0
        NO-ERROR.
        IF ERROR-STATUS:ERROR THEN DO:
           UNDO, RETURN ERROR SUBSTITUTE("&1, &2", ERROR-STATUS:GET-MESSAGE(1), RETURN-VALUE).
        END.
        p-recid = RECID(action-post-role).
    END.
END PROCEDURE.

&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE disable_UI Dialog-Frame  _DEFAULT-DISABLE
PROCEDURE disable_UI :
  HIDE FRAME Dialog-Frame.
END PROCEDURE.

&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE enable_UI Dialog-Frame  _DEFAULT-ENABLE
PROCEDURE enable_UI :
  DISPLAY v-name v-description /* c-context */
      WITH FRAME Dialog-Frame.
  ENABLE b-quit b-exit v-name v-description /* c-context */
      WITH FRAME Dialog-Frame.
  VIEW FRAME Dialog-Frame.
  {&OPEN-BROWSERS-IN-QUERY-Dialog-Frame}
END PROCEDURE.

&ANALYZE-RESUME
/*
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE name-to-cntxt Dialog-Frame
PROCEDURE name-to-cntxt :
DEFINE INPUT  PARAMETER p-name    AS CHARACTER NO-UNDO.
DEFINE OUTPUT PARAMETER p-context AS CHARACTER NO-UNDO.

DEFINE VARIABLE         v-i       AS INTEGER   NO-UNDO.

    DO
    ON ERROR UNDO, RETURN ERROR RETURN-VALUE
    :
       v-i = lookup( p-name, v-context-list-name, ",":U ) .
       IF v-i <= 0
       OR v-i > NUM-ENTRIES( v-context-list )
       THEN DO:
           RETURN ERROR "Неизвестный контекст" .
       END.
       p-context = ENTRY( v-i, v-context-list ) .
    END.
END PROCEDURE.
*/

&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE post_enable_UI Dialog-Frame
PROCEDURE post_enable_UI :
/*  DISABLE c-context
      WITH FRAME Dialog-Frame.
  VIEW FRAME Dialog-Frame. */

END PROCEDURE.

&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE update-role Dialog-Frame
PROCEDURE update-role :
    DEFINE VARIABLE v-action-post-role-code AS INTEGER NO-UNDO.
    DO TRANSACTION
    ON ERROR UNDO, RETURN ERROR RETURN-VALUE
    :
        RUN check-role IN THIS-PROCEDURE ( INPUT v-name ).
        FIND CURRENT action-post-role EXCLUSIVE-LOCK .
        ASSIGN
           action-post-role.action-post-code    = v-name
           action-post-role.action-role-code    = v-description
        NO-ERROR.
        IF ERROR-STATUS:ERROR THEN DO:
           UNDO, RETURN ERROR SUBSTITUTE("&1, &2", ERROR-STATUS:GET-MESSAGE(1), RETURN-VALUE).
        END.
    END.

END PROCEDURE.

&ANALYZE-RESUME