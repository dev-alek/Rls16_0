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

/* Local Variable Definitions ---                                       */

DEFINE INPUT PARAMETER parparentproc AS WIDGET-HANDLE NO-UNDO.
/* Parameters Definitions ---                                           */
define input parameter p-mode as character no-undo. /*может быть {&add-def} {&update} {&lookup}*/
define input-output parameter p-cst-code as character no-undo .
define input-output parameter p-alpha1 as character   no-undo .
define output param p-save as logical no-undo.

/* Local Variable Definitions ---                                       */
define variable vss-revision    as character no-undo init "$Revision$":U .
define variable vss-author      as character no-undo init "$Author$":U .
define variable vss-date        as character no-undo init "$Date$":U .
define variable vss-workfile    as character no-undo init "$Workfile$":U .
define variable vss-archive     as character no-undo init "$Archive$":U .
define variable vss-description as character no-undo init "Карточка редактирования страны".
{ cmp/vssrevis.i }
{ gbl/waitfram.i }
{ cmp/str-glbl.i }
{ cmp/library.i }
{ cmp/showinf.i }

define buffer buf_country for ub.country.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Dialog-Box
&Scoped-define DB-AWARE no

/* Name of first Frame and/or Browse and/or first Query                 */
&Scoped-define FRAME-NAME Dialog-Frame

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B-exit b-quit f-cst-code f-alpha1 b-country 
&Scoped-Define DISPLAYED-OBJECTS f-cst-code f-alpha1 country_name 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON b-country 
     IMAGE-UP FILE "btn-down-arrow":U
     IMAGE-DOWN FILE "btn-down-arrow":U
     IMAGE-INSENSITIVE FILE "btn-down-arrow":U
     LABEL "":L 
     SIZE 3 BY .92.

DEFINE BUTTON B-exit AUTO-GO 
     LABEL "&Ввод" 
     SIZE 10 BY 1
     BGCOLOR 8 .

DEFINE BUTTON b-quit AUTO-END-KEY 
     LABEL "&Отмена" 
     SIZE 10 BY 1
     BGCOLOR 8 .

DEFINE VARIABLE country_name AS CHARACTER FORMAT "X(256)":U 
      VIEW-AS TEXT 
     SIZE 40 BY 1 NO-UNDO.

DEFINE VARIABLE f-alpha1 AS CHARACTER FORMAT "X(2)":U 
     LABEL "Страна" 
     VIEW-AS FILL-IN 
     SIZE 7.5 BY 1 NO-UNDO.

DEFINE VARIABLE f-cst-code AS CHARACTER FORMAT "X(29)":U 
     LABEL "Номер ГТД" 
     VIEW-AS FILL-IN 
     SIZE 30 BY 1 NO-UNDO.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Dialog-Frame
     B-exit AT ROW 1 COL 1 WIDGET-ID 2
     b-quit AT ROW 1 COL 11 WIDGET-ID 8
     f-cst-code AT ROW 3 COL 11.5 COLON-ALIGNED WIDGET-ID 10
     f-alpha1 AT ROW 4.25 COL 11.5 COLON-ALIGNED WIDGET-ID 12
     b-country AT ROW 4.25 COL 21 WIDGET-ID 68
     country_name AT ROW 4.25 COL 24.5 NO-LABEL WIDGET-ID 72
     SPACE(0.62) SKIP(0.82)
    WITH VIEW-AS DIALOG-BOX KEEP-TAB-ORDER 
         SIDE-LABELS NO-UNDERLINE THREE-D  SCROLLABLE 
         TITLE "Таможенная декларация" WIDGET-ID 100.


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
                                                                        */
ASSIGN 
       FRAME Dialog-Frame:SCROLLABLE       = FALSE
       FRAME Dialog-Frame:HIDDEN           = TRUE.

/* SETTINGS FOR FILL-IN country_name IN FRAME Dialog-Frame
   NO-ENABLE ALIGN-L                                                    */
ASSIGN 
       country_name:READ-ONLY IN FRAME Dialog-Frame        = TRUE.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME

 



/* ************************  Control Triggers  ************************ */

&Scoped-define SELF-NAME Dialog-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL Dialog-Frame Dialog-Frame
ON WINDOW-CLOSE OF FRAME Dialog-Frame /* Таможенная декларация */
DO:
  APPLY "END-ERROR":U TO SELF.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME b-country
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL b-country Dialog-Frame
ON CHOOSE OF b-country IN FRAME Dialog-Frame
DO:
    define variable v-rid-list as character no-undo .
    define buffer buf_country for ub.country.
    
    ASSIGN FRAME {&FRAME-NAME}       
       f-alpha1
       .
    find first buf_country no-lock where
             buf_country.alpha1 = f-alpha1 no-error.
    if available buf_country then do:
      v-rid-list = string(recid(buf_country)).
    end.

    run ref/countris.w (  input parparentproc
                      ,input "b-sel":U
                      ,input-output v-rid-list ).
    if v-rid-list = '' then  do:
            apply "entry" to f-alpha1 in frame {&frame-name}.
            return no-apply.
    end.
    FIND buf_country NO-LOCK WHERE recid (buf_country) = integer(v-rid-list) NO-ERROR.
    if available buf_country then 
       assign 
          f-alpha1 = buf_country.alpha1
          country_name = buf_country.short-name
          .
          
    DISPLAY f-alpha1 country_name with frame {&frame-name}.     

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME b-country
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL f-alpha1 Dialog-Frame
ON LEAVE OF f-alpha1 IN FRAME Dialog-Frame
DO:
    define variable v-rid-list as character no-undo .
    define buffer buf_country for ub.country.
    
    ASSIGN FRAME {&FRAME-NAME}       
       f-alpha1
       .
    if f-alpha1 <> "" then do:   
        find first buf_country no-lock where
                   buf_country.alpha1 = f-alpha1 
        no-error.        
        if available buf_country 
        then country_name = buf_country.short-name.
        else do:
            MESSAGE "Страна с таким кодом отсутствуется в справочнике стран. Укажите другой код."
            VIEW-AS ALERT-BOX.
            apply "entry" to f-alpha1 in frame {&frame-name}.
            return no-apply.
        end.                                
    end.
    else country_name = "" . 
    DISPLAY country_name with frame {&frame-name}.  
END.
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME b-country
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL f-cst-code Dialog-Frame
ON LEAVE OF f-cst-code IN FRAME Dialog-Frame
DO:
    define variable v-rid-list as character no-undo .
    define buffer buf_country for ub.country.
    def var ii as int no-undo.
    def var v_list as char no-undo.
    
    v_list = "0,1,2,3,4,5,6,7,8,9,/,-".
    
    ASSIGN FRAME {&FRAME-NAME}       
       f-cst-code
       .
    if f-cst-code <> "" then do:   
        if length (f-cst-code) < 11 or length (f-cst-code) > 29 then do:
            message "Номер ГТД некорректной длины." view-as alert-box.
            apply "entry" to f-cst-code in frame {&frame-name}.
            return no-apply.
        end.     
        do ii = 1 to length (f-cst-code):
          if lookup(substring(f-cst-code, ii, 1), v_list) = 0
          then do:
            message "Номер ГТД содержит некорректные символы." view-as alert-box.
            apply "entry" to f-cst-code in frame {&frame-name}.
            return no-apply. 
          end.
        end.
    end.       
END.
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL f-cst-code Dialog-Frame
ON ANY-KEY OF f-cst-code IN FRAME Dialog-Frame 
DO:
    IF LASTKEY = KEY-CODE("CTRL-V") THEN DO:
      /*  ASSIGN 
           f-cst-code:SCREEN-VALUE = System.Windows.Forms.Clipboard:GetText() .*/
       APPLY LASTKEY.     
       System.Windows.Forms.Clipboard:Clear().   
       RETURN NO-APPLY.
    END.    
    ELSE DO:
        APPLY LASTKEY.     
        RETURN NO-APPLY.
    END.  
END.
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&Scoped-define SELF-NAME B-exit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B-exit Dialog-Frame
ON CHOOSE OF B-exit IN FRAME Dialog-Frame /* Ввод */
DO:  
    ASSIGN FRAME {&FRAME-NAME}
       f-cst-code
       f-alpha1
       .
    if f-cst-code = "" then do:
       MESSAGE "Введите номер ГТД"
       VIEW-AS ALERT-BOX. 
       apply "entry" to f-cst-code in frame {&frame-name}.
       return no-apply.
    end.      
    if f-alpha1 = "" then do:
       MESSAGE "Выберите страну"
       VIEW-AS ALERT-BOX. 
       apply "entry" to f-alpha1 in frame {&frame-name}.
       return no-apply.
    end.    
    assign
       p-cst-code = f-cst-code
       p-alpha1 = f-alpha1
       p-save = yes
      .
    if error-status:error then return no-apply.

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
   if p-mode  <> {&add-def}
 and p-mode <> {&update}
 and p-mode <> {&lookup}
 then do:
    message
    vss-workfile vss-revision vss-description skip
    "Неверное значение параметров вызова p-mode"  p-mode
    view-as alert-box ERROR.
    undo, return error.
 end.

  if p-mode = {&update}
  or p-mode = {&lookup} then do:
    assign
     f-cst-code = p-cst-code  
     f-alpha1 = p-alpha1
     .
     find first buf_country no-lock where
                buf_country.alpha1 = p-alpha1 
        no-error.
     if available buf_country then 
        country_name = buf_country.short-name.         
  end.
  RUN MyEnable.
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
  DISPLAY f-cst-code f-alpha1 country_name 
      WITH FRAME Dialog-Frame.
  ENABLE B-exit b-quit f-cst-code f-alpha1 b-country 
      WITH FRAME Dialog-Frame.
  VIEW FRAME Dialog-Frame.
  {&OPEN-BROWSERS-IN-QUERY-Dialog-Frame}
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE MyEnable Dialog-Frame 
PROCEDURE MyEnable :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/

DISPLAY
    f-cst-code
    f-alpha1
    country_name
WITH FRAME {&frame-name}.

ENABLE
    B-exit WHEN p-mode <> {&lookup}
    b-quit
    f-alpha1    WHEN p-mode <> {&lookup}
    f-cst-code  WHEN p-mode <> {&lookup}
WITH FRAME {&frame-name}.

VIEW FRAME {&frame-name}.

CASE p-mode:
  WHEN {&LOOKUP} THEN DO:
    HIDE b-exit IN FRAME {&frame-name}.
    ASSIGN
    b-quit:LABEL = "&Выход".

  END.
END CASE.

END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

