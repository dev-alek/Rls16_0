&ANALYZE-SUSPEND _VERSION-NUMBER AB_v10r12 GUI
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

define input  parameter parparentproc as handle    no-undo .

define variable vss-revision    as character no-undo init "$Revision$":U .
define variable vss-author      as character no-undo init "$Author$":U .
define variable vss-date        as character no-undo init "$Date$":U .
define variable vss-workfile    as character no-undo init "$Workfile$":U .
define variable vss-archive     as character no-undo init "$Archive$":U .
define variable vss-description as character no-undo init "Синхронизация счетчиков документов".
{ cmp/vssrevis.i }
{ cmp/str-glbl.i  }
{ gbl/getcntxt.i def }
{ gbl/getcntxt.i get }

/* Local Variable Definitions ---                                       */

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Dialog-Box
&Scoped-define DB-AWARE no

/* Name of designated FRAME-NAME and/or first browse and/or first query */
&Scoped-define FRAME-NAME Dialog-Frame

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS b-ok b-cancel f-trn-doc f-trn-doc-cur ~
f-chk-doc f-chk-doc-cur f-fin-doc f-fin-doc-cur f-order-code ~
f-order-code-cur 
&Scoped-Define DISPLAYED-OBJECTS f-trn-doc f-trn-doc-cur f-chk-doc ~
f-chk-doc-cur f-fin-doc f-fin-doc-cur f-order-code f-order-code-cur 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON b-cancel AUTO-END-KEY 
     LABEL "Отмена" 
     SIZE 15 BY 1.14
     BGCOLOR 8 .

DEFINE BUTTON b-ok AUTO-GO 
     LABEL "Ввод" 
     SIZE 15 BY 1.14
     BGCOLOR 8 .

DEFINE VARIABLE f-chk-doc AS INTEGER FORMAT ">>>>>>>>>9":U INITIAL 0 
     LABEL "Чеки" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1 NO-UNDO.

DEFINE VARIABLE f-chk-doc-cur AS INTEGER FORMAT ">>>>>>>>>9":U INITIAL 0 
     LABEL "(Текущее значение" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1 NO-UNDO.

DEFINE VARIABLE f-fin-doc AS INTEGER FORMAT ">>>>>>>>>9":U INITIAL 0 
     LABEL "Кассовые ордера" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1 NO-UNDO.

DEFINE VARIABLE f-fin-doc-cur AS INTEGER FORMAT ">>>>>>>>>9":U INITIAL 0 
     LABEL "(Текущее значение" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1 NO-UNDO.

DEFINE VARIABLE f-order-code AS INTEGER FORMAT ">>>>>>>>>9":U INITIAL 0 
     LABEL "Заказы" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1 NO-UNDO.

DEFINE VARIABLE f-order-code-cur AS INTEGER FORMAT ">>>>>>>>>9":U INITIAL 0 
     LABEL "(Текущее значение" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1 NO-UNDO.

DEFINE VARIABLE f-trn-doc AS INTEGER FORMAT ">>>>>>>>>9":U INITIAL 0 
     LABEL "Складские док-ты/Сверки" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1 NO-UNDO.

DEFINE VARIABLE f-trn-doc-cur AS INTEGER FORMAT ">>>>>>>>>9":U INITIAL 0 
     LABEL "(Текущее значение" 
     VIEW-AS FILL-IN 
     SIZE 14 BY 1 NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Dialog-Frame
     b-ok AT ROW 1.24 COL 2
     b-cancel AT ROW 1.24 COL 17
     f-trn-doc AT ROW 3 COL 27 COLON-ALIGNED WIDGET-ID 2
     f-trn-doc-cur AT ROW 3 COL 64 COLON-ALIGNED WIDGET-ID 12
     f-chk-doc AT ROW 4.52 COL 27 COLON-ALIGNED WIDGET-ID 6
     f-chk-doc-cur AT ROW 4.52 COL 64 COLON-ALIGNED WIDGET-ID 16
     f-fin-doc AT ROW 6 COL 27 COLON-ALIGNED WIDGET-ID 8
     f-fin-doc-cur AT ROW 6 COL 64 COLON-ALIGNED WIDGET-ID 18
     f-order-code AT ROW 7.43 COL 27 COLON-ALIGNED WIDGET-ID 32
     f-order-code-cur AT ROW 7.43 COL 64 COLON-ALIGNED WIDGET-ID 34
     ")" VIEW-AS TEXT
          SIZE 2.6 BY .62 AT ROW 6 COL 80 WIDGET-ID 30
     ")" VIEW-AS TEXT
          SIZE 2.6 BY .62 AT ROW 4.52 COL 80 WIDGET-ID 28
     ")" VIEW-AS TEXT
          SIZE 2.6 BY .62 AT ROW 3 COL 80 WIDGET-ID 26
     ")" VIEW-AS TEXT
          SIZE 2.6 BY .62 AT ROW 7.43 COL 80 WIDGET-ID 36
     SPACE(0.99) SKIP(1.04)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Синхронизация счетчиков документов"
         DEFAULT-BUTTON b-ok CANCEL-BUTTON b-cancel WIDGET-ID 100.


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
       FRAME Dialog-Frame:SCROLLABLE       = FALSE
       FRAME Dialog-Frame:HIDDEN           = TRUE.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Dialog-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Dialog-Frame Dialog-Frame
ON WINDOW-CLOSE OF FRAME Dialog-Frame /* Синхронизация счетчиков документов */
DO:
  APPLY "END-ERROR":U TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME b-ok
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL b-ok Dialog-Frame
ON CHOOSE OF b-ok IN FRAME Dialog-Frame /* Ввод */
DO:
  define buffer bf_order for ub.order-doc.
  assign
    f-trn-doc
    f-chk-doc
    f-fin-doc
    f-order-code
  .
  
  if f-trn-doc > 0 then current-value(s-trn-doc)  = f-trn-doc .
  if f-chk-doc > 0 then current-value(s-chk)      = f-chk-doc .
  if f-fin-doc > 0 then current-value(s-fin-doc)  = f-fin-doc .
  if f-order-code > 0 then do:
     find first bf_order where
                bf_order.doc-code >= f-order-code
            and bf_order.db-num  = v-cntxt-db-num
        no-lock no-error.
     if not available bf_order 
     then
        current-value(s-order-code, {&db-name_schema})  = f-order-code .
     else do:
        MESSAGE "Введено некорректное значение"
          VIEW-AS ALERT-BOX.
        return no-apply.
     end.           
  end.     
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
  
  assign
    f-trn-doc-cur = current-value(s-trn-doc)
    f-chk-doc-cur = current-value(s-chk)
    f-fin-doc-cur = current-value(s-fin-doc)
    f-order-code-cur = current-value(s-order-code, {&db-name_schema})
  .
  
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
  DISPLAY f-trn-doc f-trn-doc-cur f-chk-doc f-chk-doc-cur f-fin-doc 
          f-fin-doc-cur f-order-code f-order-code-cur 
      WITH FRAME Dialog-Frame.
  ENABLE b-ok b-cancel f-trn-doc f-trn-doc-cur f-chk-doc f-chk-doc-cur 
         f-fin-doc f-fin-doc-cur f-order-code f-order-code-cur 
      WITH FRAME Dialog-Frame.
  VIEW FRAME Dialog-Frame.
  {&OPEN-BROWSERS-IN-QUERY-Dialog-Frame}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

