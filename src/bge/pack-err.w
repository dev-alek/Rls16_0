&ANALYZE-SUSPEND _VERSION-NUMBER AB_v10r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
          ub               PROGRESS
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

Просмотр ошибок по пакету

Автор: Белова Марина
Дата создания: 16/11/2026
Author: Marina Belova
Creation date: 16/11/2026

*/
/*          This .W file was created with the Progress UIB.             */
/*----------------------------------------------------------------------*/
/* ***************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */
/*define input  parameter parparentproc as widget-handle  no-undo.      */
/*define input  parameter p-log-handle as handle  no-undo.              */
define input parameter iEsysId   like ub.esys-pck-rcvd-err.esys-id no-undo.
define input parameter iDbNum    like ub.esys-pck-rcvd-err.db-num no-undo.
define input parameter iTargetDb like ub.esys-pck-rcvd-err.espr-cr-db-num no-undo.
define input parameter iPackNum  like ub.esys-pck-rcvd-err.espr-pack-num no-undo.

/* Local Variable Definitions ---                                       */


define variable vss-revision    as character no-undo init "$Revision$":U .
define variable vss-author      as character no-undo init "$Author$":U .
define variable vss-date        as character no-undo init "$Date$":U .
define variable vss-workfile    as character no-undo init "$Workfile$":U .
define variable vss-archive     as character no-undo init "$Archive$":U .
define variable vss-description as character no-undo init "Просмотр ошибок по пакету".
{ cmp/vssrevis.i }
{ cmp/trg-def.i }
{ cmp/showinf.i  }
{ bge/oxml-def.i }
{ gbl/prn-lib.i }

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Dialog-Box
&Scoped-define DB-AWARE no

/* Name of designated FRAME-NAME and/or first browse and/or first query */
&Scoped-define FRAME-NAME Dialog-Frame
&Scoped-define BROWSE-NAME BROWSE-esys-pck-rcvd-err

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES esys-pck-rcvd-err

/* Definitions for BROWSE BROWSE-esys-pck-rcvd-err                      */
&Scoped-define FIELDS-IN-QUERY-BROWSE-esys-pck-rcvd-err ~
esys-pck-rcvd-err.section esys-pck-rcvd-err.error 
&Scoped-define ENABLED-FIELDS-IN-QUERY-BROWSE-esys-pck-rcvd-err 
&Scoped-define QUERY-STRING-BROWSE-esys-pck-rcvd-err FOR EACH esys-pck-rcvd-err ~
      WHERE esys-pck-rcvd-err.esys-id = iEsysId and  ~
esys-pck-rcvd-err.db-num  = iDbNum and  ~
esys-pck-rcvd-err.espr-cr-db-num = iTargetDb and ~
esys-pck-rcvd-err.espr-pack-num = iPackNum NO-LOCK INDEXED-REPOSITION
&Scoped-define OPEN-QUERY-BROWSE-esys-pck-rcvd-err OPEN QUERY BROWSE-esys-pck-rcvd-err FOR EACH esys-pck-rcvd-err ~
      WHERE esys-pck-rcvd-err.esys-id = iEsysId and  ~
esys-pck-rcvd-err.db-num  = iDbNum and  ~
esys-pck-rcvd-err.espr-cr-db-num = iTargetDb and ~
esys-pck-rcvd-err.espr-pack-num = iPackNum NO-LOCK INDEXED-REPOSITION.
&Scoped-define TABLES-IN-QUERY-BROWSE-esys-pck-rcvd-err esys-pck-rcvd-err
&Scoped-define FIRST-TABLE-IN-QUERY-BROWSE-esys-pck-rcvd-err esys-pck-rcvd-err


/* Definitions for DIALOG-BOX Dialog-Frame                              */
&Scoped-define OPEN-BROWSERS-IN-QUERY-Dialog-Frame ~
    ~{&OPEN-QUERY-BROWSE-esys-pck-rcvd-err}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS b-exit BROWSE-esys-pck-rcvd-err 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON b-exit AUTO-END-KEY DEFAULT 
     LABEL "&Выход" 
     SIZE 10 BY 1
     BGCOLOR 8 .

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY BROWSE-esys-pck-rcvd-err FOR 
      esys-pck-rcvd-err SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE BROWSE-esys-pck-rcvd-err
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS BROWSE-esys-pck-rcvd-err Dialog-Frame _STRUCTURED
  QUERY BROWSE-esys-pck-rcvd-err NO-LOCK DISPLAY
      esys-pck-rcvd-err.section FORMAT "x(255)":U WIDTH 30
      esys-pck-rcvd-err.error FORMAT "x(255)":U WIDTH 81.6
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 117 BY 16.43 FIT-LAST-COLUMN.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Dialog-Frame
     b-exit AT ROW 1 COL 1 WIDGET-ID 2
     BROWSE-esys-pck-rcvd-err AT ROW 2.19 COL 1 WIDGET-ID 200
     SPACE(0.39) SKIP(0.08)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Список ошибок" WIDGET-ID 100.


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
/* BROWSE-TAB BROWSE-esys-pck-rcvd-err b-exit Dialog-Frame */
ASSIGN 
       FRAME Dialog-Frame:SCROLLABLE       = FALSE
       FRAME Dialog-Frame:HIDDEN           = TRUE.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE BROWSE-esys-pck-rcvd-err
/* Query rebuild information for BROWSE BROWSE-esys-pck-rcvd-err
     _TblList          = "ub.esys-pck-rcvd-err"
     _Options          = "NO-LOCK INDEXED-REPOSITION"
     _Where[1]         = "esys-pck-rcvd-err.esys-id = iEsysId and 
esys-pck-rcvd-err.db-num  = iDbNum and 
esys-pck-rcvd-err.espr-cr-db-num = iTargetDb and
esys-pck-rcvd-err.espr-pack-num = iPackNum"
     _FldNameList[1]   > ub.esys-pck-rcvd-err.section
"section" ? ? "character" ? ? ? ? ? ? no ? no no "30" yes no no "U" "" "" "" "" "" "" 0 no 0 no no
     _FldNameList[2]   > ub.esys-pck-rcvd-err.error
"error" ? ? "character" ? ? ? ? ? ? no ? no no "81.6" yes no no "U" "" "" "" "" "" "" 0 no 0 no no
     _Query            is OPENED
*/  /* BROWSE BROWSE-esys-pck-rcvd-err */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Dialog-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Dialog-Frame Dialog-Frame
ON WINDOW-CLOSE OF FRAME Dialog-Frame /* Список ошибок */
DO:
  APPLY "END-ERROR":U TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME BROWSE-esys-pck-rcvd-err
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
  RUN enable_UI.
  WAIT-FOR GO OF FRAME {&FRAME-NAME}.
END.
RUN disable_UI.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


/* **********************  Internal Procedures  *********************** */

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE deleteFiles Dialog-Frame 
PROCEDURE deleteFiles :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/


END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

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
  ENABLE b-exit BROWSE-esys-pck-rcvd-err 
      WITH FRAME Dialog-Frame.
  VIEW FRAME Dialog-Frame.
  {&OPEN-BROWSERS-IN-QUERY-Dialog-Frame}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

