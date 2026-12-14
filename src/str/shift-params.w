&ANALYZE-RESUME
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Dialog-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Dialog-Frame 
/*------------------------------------------------------------------------

  File: 

  Description: 

  Input Parameters:
      <none>

  Output Parameters:
      <none>

  Author: 

  Created: 
------------------------------------------------------------------------*/
/*          This .W file was created with the Progress AppBuilder.       */
/*----------------------------------------------------------------------*/

/* ***************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */
define input parameter p-obj-type as character no-undo .
define input parameter p-obj-code as integer no-undo .
define input parameter p-shift-date like ub.shift-obj.shift-date no-undo .
define input parameter p-shift-num like ub.shift-obj.shift-num no-undo .
define input parameter p-shift-name like ub.shift-obj.shift-name no-undo .

/* Local Variable Definitions ---                                       */
define buffer buf_reportShift for ub.reportShift .
define buffer buf_report      for ub.reportShift .
{ cmp/str-glbl.i }
{ cmp/showinf.i }
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Dialog-Box
&Scoped-define DB-AWARE no

/* Name of designated FRAME-NAME and/or first browse and/or first query */
&Scoped-define FRAME-NAME Dialog-Frame

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS b-quit RECT-1 
&Scoped-Define DISPLAYED-OBJECTS f-shift Prc-dev-mass Dev-paid-trans ~
id-check id-shift mLitr mPerc

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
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


/* ************************  Frame Definitions  *********************** */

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


/* *********************** Procedure Settings ************************ */

&ANALYZE-SUSPEND _PROCEDURE-SETTINGS
/* Settings for THIS-PROCEDURE
   Type: Dialog-Box
   Allow: Basic,Browse,DB-Fields,Query
   Other Settings: COMPILE
 */
&ANALYZE-RESUME _END-PROCEDURE-SETTINGS



/* ***********  Runtime Attributes and AppBuilder Settings  *********** */

&ANALYZE-SUSPEND _RUN-TIME-ATTRIBUTES
/* SETTINGS FOR DIALOG-BOX Dialog-Frame
   FRAME-NAME                                                           */
ASSIGN 
    FRAME Dialog-Frame:SCROLLABLE = FALSE
    FRAME Dialog-Frame:HIDDEN     = TRUE.

/* SETTINGS FOR FILL-IN Dev-paid-trans IN FRAME Dialog-Frame
   NO-ENABLE ALIGN-R                                                    */
/* SETTINGS FOR FILL-IN f-shift IN FRAME Dialog-Frame
   NO-ENABLE                                                            */
/* SETTINGS FOR FILL-IN id-check IN FRAME Dialog-Frame
   NO-ENABLE ALIGN-R                                                    */
/* SETTINGS FOR FILL-IN id-shift IN FRAME Dialog-Frame
   NO-ENABLE ALIGN-R                                                    */
/* SETTINGS FOR FILL-IN Prc-dev-mass IN FRAME Dialog-Frame
   NO-ENABLE ALIGN-R                                                    */
/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Dialog-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Dialog-Frame Dialog-Frame
ON WINDOW-CLOSE OF FRAME Dialog-Frame /* Параметры по смене */
    DO:
        APPLY "END-ERROR":U TO SELF.
    END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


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
    if ub.shift-obj.status_ <> {&sht-closed} then do:
        hide id-check id-shift in frame {&frame-name} .
    end.
    if Prc-dev-mass = "" then do:
        hide mLitr mPerc in frame {&frame-name} .
    end.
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
    DISPLAY f-shift Prc-dev-mass Dev-paid-trans id-check id-shift mLitr mPerc
        WITH FRAME Dialog-Frame.
    ENABLE b-quit RECT-1 
        WITH FRAME Dialog-Frame.
    VIEW FRAME Dialog-Frame.
    {&OPEN-BROWSERS-IN-QUERY-Dialog-Frame}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

