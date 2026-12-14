define variable vss-revision    as character no-undo init "$Revision: aea5316774be, 0, rls $":U .
define variable vss-author      as character no-undo init "$Author: expertek $":U .
define variable vss-date        as character no-undo init "$Date: Mon Jan 27 18:27:46 2014 +0400 $":U .
define variable vss-workfile    as character no-undo init "$Workfile: actnrold2.w $":U .
define variable vss-archive     as character no-undo init "$Archive: str/actnrold2.w $":U .
define variable vss-description as character no-undo init "Редактирование роли".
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
define input        parameter parparentproc as widget-handle no-undo .
DEFINE INPUT        PARAMETER p-edit-mode   AS LOGICAL       NO-UNDO.
DEFINE INPUT-OUTPUT PARAMETER p-recid       AS RECID         NO-UNDO.
DEFINE VARIABLE v-db-num            AS INTEGER   NO-UNDO.
DEFINE BUFFER buf_sys-ctrl          FOR sys-ctrl.
DEFINE BUTTON b-exit AUTO-GO
     LABEL "&Ввод"
     SIZE 10 BY 1
     BGCOLOR 8 .
DEFINE BUTTON b-quit AUTO-END-KEY
     LABEL "&Отмена"
     SIZE 10 BY 1
     BGCOLOR 8 .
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
     SPACE(1) SKIP(2.56)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE
         TITLE "Роли"
         DEFAULT-BUTTON b-exit CANCEL-BUTTON b-quit WIDGET-ID 100.
ASSIGN
       FRAME Dialog-Frame:SCROLLABLE       = FALSE
       FRAME Dialog-Frame:HIDDEN           = TRUE.
ON WINDOW-CLOSE OF FRAME Dialog-Frame
DO:
  APPLY "END-ERROR":U TO SELF.
END.
ON CHOOSE OF b-exit IN FRAME Dialog-Frame
DO:
   ASSIGN
      v-name
      v-description
   .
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
ON LEAVE OF v-name IN FRAME Dialog-Frame
DO:
END.
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME Dialog-Frame:PARENT eq ?
THEN FRAME Dialog-Frame:PARENT = ACTIVE-WINDOW.
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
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
     .
     ASSIGN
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
  WAIT-FOR GO OF FRAME Dialog-Frame.
END.
RUN disable_UI.
PROCEDURE check-role :
DEFINE INPUT PARAMETER p-name AS INTEGER NO-UNDO.
DEFINE BUFFER buf_action-post-role FOR action-post-role.
IF p-name = 0 THEN DO:
   RETURN ERROR "Заполните должность" .
END.
IF NOT p-edit-mode THEN DO:
   IF CAN-FIND( FIRST buf_action-post-role WHERE buf_action-post-role.db-num              = v-db-num
                                          AND buf_action-post-role.action-head-code    = 0
                                          AND buf_action-post-role.action-post-code    = p-name
                                          AND buf_action-post-role.action-role-code    = v-description
                                       NO-LOCK
         ) THEN DO:
   RETURN ERROR "Связь уже существует".
   END.
END.
else do:
   IF CAN-FIND( FIRST buf_action-post-role WHERE buf_action-post-role.db-num              = v-db-num
                                          AND buf_action-post-role.action-head-code    = 0
                                          AND buf_action-post-role.action-post-code    = p-name
                                          AND buf_action-post-role.action-role-code    = v-description
                                          AND RECID(buf_action-post-role) <> RECID(action-post-role)
                                       NO-LOCK
         ) THEN DO:
   RETURN ERROR "Связь уже существует".
   END.
end.
END PROCEDURE.
PROCEDURE create-role :
    DEFINE VARIABLE v-action-post-role-code AS INTEGER NO-UNDO.
    DO TRANSACTION
    ON ERROR UNDO, RETURN ERROR RETURN-VALUE
    :
        RUN check-role IN THIS-PROCEDURE ( INPUT v-name ).
        ASSIGN
           v-action-post-role-code = NEXT-VALUE(s-action-post-role)
        .
        CREATE action-post-role.
        ASSIGN
           action-post-role.db-num                   = v-db-num
           action-post-role.action-head-code         = 0
           action-post-role.action-post-role-code    = v-action-post-role-code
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
PROCEDURE disable_UI :
  HIDE FRAME Dialog-Frame.
END PROCEDURE.
PROCEDURE enable_UI :
  DISPLAY v-name v-description
      WITH FRAME Dialog-Frame.
  ENABLE b-quit b-exit v-name v-description
      WITH FRAME Dialog-Frame.
  VIEW FRAME Dialog-Frame.
END PROCEDURE.
PROCEDURE post_enable_UI :
END PROCEDURE.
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
