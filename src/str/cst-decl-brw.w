&ANALYZE-SUSPEND _VERSION-NUMBER AB_v10r12 GUI
&ANALYZE-RESUME
/* Connected Databases 
*/
&Scoped-define WINDOW-NAME CURRENT-WINDOW
&Scoped-define FRAME-NAME Dialog-Frame
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _DEFINITIONS Dialog-Frame 
/*------------------------------------------------------------------------
/*

$Revision$
$Author$
$Date$
$Workfile$
$Archive$

Таможенные декларации

Автор: Белова Марина Михайловна
Дата создания: 17/07/2026
Author: Belova Marina
Creation date: 17/07/2026

*/
------------------------------------------------------------------------*/
/*          This .W file was created with the Progress AppBuilder.       */
/*----------------------------------------------------------------------*/

/* ***************************  Definitions  ************************** */

/* Parameters Definitions ---                                           */
DEFINE INPUT PARAMETER parparentproc AS WIDGET-HANDLE NO-UNDO.
define input parameter p-utd as logical no-undo.
define input parameter p-title as character no-undo.
define input parameter p-mode as character no-undo. /*может быть {&add-def} {&update} {&lookup}*/
define input-output parameter p-cst-code as character no-undo .
define input-output parameter p-country-code as character   no-undo .
define output parameter p-save as logical  no-undo .

define temp-table tt-cst-decl  
  field cst-code as character
  field alpha1  as character  
  field alpha2 as character
  field short-name as character
  index cst-code cst-code   
  .
  
/* Local Variable Definitions ---                                       */

define variable vss-revision    as character no-undo init "$Revision$":U .
define variable vss-author      as character no-undo init "$Author$":U .
define variable vss-date        as character no-undo init "$Date$":U .
define variable vss-workfile    as character no-undo init "$Workfile$":U .
define variable vss-archive     as character no-undo init "$Archive$":U .
define variable vss-description as character no-undo init "Таможенные декларации".
/* { cmp/vssrevis.i "substitute('&1',bttns)" } */
{ cmp/trg-def.i  }
{ cmp/showinf.i  }
{ gbl/getcntxt.i def }
define variable lns-cnt as integer no-undo .
define variable line-rec as recid no-undo .
{ ref/cntrlist.i cntrlist def "new shared "}
{ cmp/mrk-strf.i }
define variable v-country-recid as recid  no-undo .
define variable v-rec           as recid no-undo .
define variable v-rid-list      as character no-undo .
define variable v-cst-code      as character no-undo.
define variable v-country-code  as character no-undo.
define variable vchgf           as logical   no-undo.

define buffer buf_country for country.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&ANALYZE-SUSPEND _UIB-PREPROCESSOR-BLOCK 

/* ********************  Preprocessor Definitions  ******************** */

&Scoped-define PROCEDURE-TYPE Dialog-Box
&Scoped-define DB-AWARE no

/* Name of designated FRAME-NAME and/or first browse and/or first query */
&Scoped-define FRAME-NAME Dialog-Frame
&Scoped-define BROWSE-NAME br-cst-decl

/* Internal Tables (found by Frame, Query & Browse Queries)             */
&Scoped-define INTERNAL-TABLES tt-cst-decl

/* Definitions for BROWSE br-cst-decl                                   */
&Scoped-define FIELDS-IN-QUERY-br-cst-decl mark-string(recid(tt-cst-decl), v-rid-list) tt-cst-decl.cst-code tt-cst-decl.alpha1 tt-cst-decl.short-name   
&Scoped-define ENABLED-FIELDS-IN-QUERY-br-cst-decl   
&Scoped-define SELF-NAME br-cst-decl
&Scoped-define QUERY-STRING-br-cst-decl FOR EACH tt-cst-decl
&Scoped-define OPEN-QUERY-br-cst-decl OPEN QUERY {&SELF-NAME} FOR EACH tt-cst-decl.
&Scoped-define TABLES-IN-QUERY-br-cst-decl tt-cst-decl
&Scoped-define FIRST-TABLE-IN-QUERY-br-cst-decl tt-cst-decl


/* Definitions for DIALOG-BOX Dialog-Frame                              */
&Scoped-define OPEN-BROWSERS-IN-QUERY-Dialog-Frame ~
    ~{&OPEN-QUERY-br-cst-decl}

/* Standard List Definitions                                            */
&Scoped-Define ENABLED-OBJECTS B-exit b-quit B-help B-hist b-add b-cng b-del ~
br-cst-decl 

/* Custom List Definitions                                              */
/* List-1,List-2,List-3,List-4,List-5,List-6                            */

/* _UIB-PREPROCESSOR-BLOCK-END */
&ANALYZE-RESUME



/* ***********************  Control Definitions  ********************** */

/* Define a dialog box                                                  */

/* Definitions of the field level widgets                               */
DEFINE BUTTON b-add 
     LABEL "&Добавить" 
     SIZE 10 BY 1.

DEFINE BUTTON b-cng 
     LABEL "&Изменить" 
     SIZE 10 BY 1.

DEFINE BUTTON b-del 
     LABEL "&Удалить" 
     SIZE 10 BY 1.

DEFINE BUTTON B-exit AUTO-GO 
     LABEL "&Выход " 
     SIZE 10 BY 1
     BGCOLOR 8 .
     
DEFINE BUTTON B-help
     LABEL "Помо&щь"
     SIZE 3 BY 1
     BGCOLOR 8 .
     
DEFINE BUTTON B-hist 
     LABEL "Ис&тория" 
     SIZE 3 BY 1.

DEFINE BUTTON b-quit AUTO-END-KEY 
     LABEL "&Отмена" 
     SIZE 10 BY 1
     BGCOLOR 8 .

/* Query definitions                                                    */
&ANALYZE-SUSPEND
DEFINE QUERY br-cst-decl FOR 
      tt-cst-decl SCROLLING.
&ANALYZE-RESUME

/* Browse definitions                                                   */
DEFINE BROWSE br-cst-decl
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _DISPLAY-FIELDS br-cst-decl Dialog-Frame _FREEFORM
  QUERY br-cst-decl DISPLAY
  tt-cst-decl.cst-code COLUMN-LABEL "Номер таможенной декларации" FORMAT "X(39)":U
  tt-cst-decl.alpha1 COLUMN-LABEL "Код страны" FORMAT "X(2)":U
  tt-cst-decl.short-name COLUMN-LABEL "Краткое название страны" FORMAT "X(25)":U
/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
    WITH NO-ROW-MARKERS SEPARATORS SIZE 95.5 BY 19.5 FIT-LAST-COLUMN.


/* ************************  Frame Definitions  *********************** */

DEFINE FRAME Dialog-Frame
     B-exit AT ROW 1 COL 1 WIDGET-ID 28
     b-quit AT ROW 1 COL 11 WIDGET-ID 36
     B-help AT ROW 1 COL 90.5 WIDGET-ID 24
     B-hist AT ROW 1 COL 93.5 WIDGET-ID 24
     b-add AT ROW 2.75 COL 1 WIDGET-ID 14
     b-cng AT ROW 2.75 COL 11 WIDGET-ID 4
     b-del AT ROW 2.75 COL 21 WIDGET-ID 22
     br-cst-decl AT ROW 3.75 COL 1 WIDGET-ID 200
     SPACE(0.37) SKIP(0.16)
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
   FRAME-NAME                                                           */
/* BROWSE-TAB br-cst-decl b-del Dialog-Frame */
ASSIGN 
       FRAME Dialog-Frame:SCROLLABLE       = FALSE
       FRAME Dialog-Frame:HIDDEN           = TRUE.

/* _RUN-TIME-ATTRIBUTES-END */
&ANALYZE-RESUME


/* Setting information for Queries and Browse Widgets fields            */

&ANALYZE-SUSPEND _QUERY-BLOCK BROWSE br-cst-decl
/* Query rebuild information for BROWSE br-cst-decl
     _START_FREEFORM
OPEN QUERY {&SELF-NAME} FOR EACH tt-cst-decl.
     _END_FREEFORM
     _Query            is OPENED
*/  /* BROWSE br-cst-decl */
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


&Scoped-define SELF-NAME b-add
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL b-add Dialog-Frame
ON CHOOSE OF b-add IN FRAME Dialog-Frame /* Добавить */
DO:
  /*v-action-mode = {&add-def} .*/
  define variable v-cst-code as character no-undo.
  define variable v-alpha1 as character no-undo.
  define variable v-save as log no-undo.
  define variable v-rid as rowid no-undo.
  
  { gbl/chk-actg.i
        v-cntxt-db-num
        v-cntxt-userid
        {&action-head-code-main}
        'actn_income_chgfact':U
        {&cntxt-object}
        v-cntxt-host-code-obj
        v-cntxt-obj-type
        v-cntxt-obj-code        
        0
        0
        0
        true
        vchgf
      }
  if not vchgf then return no-apply.    
  RUN str\cst-decl-frm.w (parparentproc, 
                          {&update}, 
                          input-output v-cst-code, 
                          input-output v-alpha1,
                          output v-save) no-error.    
  IF ERROR-STATUS:ERROR THEN RETURN NO-APPLY.
  if v-save then do:
     create tt-cst-decl. 
     assign
       tt-cst-decl.cst-code = v-cst-code
       tt-cst-decl.alpha1 = v-alpha1
     .
     find first buf_country no-lock where
                buf_country.alpha1 = tt-cst-decl.alpha1 no-error.
     if available buf_country then  
       assign
           tt-cst-decl.alpha2 = buf_country.alpha2
           tt-cst-decl.short-name = buf_country.short-name
           v-rid = rowid(tt-cst-decl)
           .
      
      {&OPEN-QUERY-{&BROWSE-NAME}}  
      reposition {&BROWSE-NAME} to rowid v-rid no-error .
      DISPLAY
          tt-cst-decl.cst-code 
          tt-cst-decl.alpha1 
          tt-cst-decl.short-name  
          WITH BROWSE {&BROWSE-NAME}.
      APPLY "value-changed" TO BROWSE {&BROWSE-NAME}.         
  end.  
  
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME b-cng
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL b-cng Dialog-Frame
ON CHOOSE OF b-cng IN FRAME Dialog-Frame /* Изменить */
DO:
  define variable v-cst-code as character no-undo.
  define variable v-alpha1 as character no-undo.
  define variable v-save as log no-undo.
  define variable v-rid as rowid no-undo.
  
  IF NOT AVAILABLE tt-cst-decl  THEN RETURN NO-APPLY.
  
  { gbl/chk-actg.i
        v-cntxt-db-num
        v-cntxt-userid
        {&action-head-code-main}
        'actn_income_chgfact':U
        {&cntxt-object}
        v-cntxt-host-code-obj
        v-cntxt-obj-type
        v-cntxt-obj-code        
        0
        0
        0
        true
        vchgf
      }
  if not vchgf then return no-apply.  
  
  assign
     v-cst-code = tt-cst-decl.cst-code
     v-alpha1 = tt-cst-decl.alpha1
     v-rid = rowid(tt-cst-decl)
     .
  RUN str\cst-decl-frm.w (parparentproc, 
                          {&update}, 
                          input-output v-cst-code, 
                          input-output v-alpha1,
                          output v-save) no-error.
  IF ERROR-STATUS:ERROR THEN RETURN NO-APPLY.
  if v-save and 
     (tt-cst-decl.cst-code <> v-cst-code or
      tt-cst-decl.alpha1 <> v-alpha1)
  then do:
     assign
       tt-cst-decl.cst-code = v-cst-code
       tt-cst-decl.alpha1 = v-alpha1
     .
     find first buf_country no-lock where
                buf_country.alpha1 = tt-cst-decl.alpha1 no-error.
     if available buf_country then  
       assign
           tt-cst-decl.alpha2 = buf_country.alpha2
           tt-cst-decl.short-name = buf_country.short-name
           . 
  end. 
  DISPLAY
      tt-cst-decl.cst-code 
      tt-cst-decl.alpha1 
      tt-cst-decl.short-name  
      WITH BROWSE {&BROWSE-NAME}.
  {&OPEN-QUERY-{&BROWSE-NAME}}
  reposition {&BROWSE-NAME} to rowid v-rid no-error .
  APPLY "value-changed" TO BROWSE  {&BROWSE-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME b-del
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL b-del Dialog-Frame
ON CHOOSE OF b-del IN FRAME Dialog-Frame /* Удалить */
DO:
  IF NOT AVAILABLE tt-cst-decl  THEN RETURN NO-APPLY.
  { gbl/chk-actg.i
        v-cntxt-db-num
        v-cntxt-userid
        {&action-head-code-main}
        'actn_income_chgfact':U
        {&cntxt-object}
        v-cntxt-host-code-obj
        v-cntxt-obj-type
        v-cntxt-obj-code        
        0
        0
        0
        true
        vchgf
      }
  if not vchgf then return no-apply.  
  RUN proc-b-del IN THIS-PROCEDURE NO-ERROR.
  IF ERROR-STATUS:ERROR THEN RETURN NO-APPLY.
  {&OPEN-BROWSERS-IN-QUERY-Dialog-Frame}  
  APPLY "value-changed" TO BROWSE {&BROWSE-NAME}.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B-hist
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B-hist Dialog-Frame
ON CHOOSE OF B-hist IN FRAME Dialog-Frame /* История */
DO:
  DEFINE VARIABLE v-rid-list AS CHARACTER NO-UNDO.
  IF AVAILABLE tt-cst-decl THEN DO:
/*
  run ref/cst-decl-izm.w (
                    INPUT parParentProc
                   ,input '':U /*bttns*/
                   ,input 'one':U /*p-mode*/
                   ,input /* X_wth-place.obj-type */ ''
                   ,input /* X_wth-place.obj-code */ 0
                   ,INPUT sr-izmerenia.node-code
                   ,INPUT-OUTPUT v-rid-list) NO-ERROR.
*/
  END.
END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define SELF-NAME B-exit
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CONTROL B-exit Dialog-Frame
ON CHOOSE OF B-exit IN FRAME Dialog-Frame /* Ввод */
DO:
    define variable v-cst-code as character no-undo.
    define variable v-country-code as character no-undo.
    
    assign
       v-cst-code = ""
       v-country-code = ""
       .
  for each tt-cst-decl:    
      assign
         v-cst-code = if v-cst-code = "" then tt-cst-decl.cst-code
                        else substitute("&2&1&3",{&delim-par},v-cst-code,tt-cst-decl.cst-code)
         v-country-code = if v-country-code = "" then tt-cst-decl.alpha2
                        else substitute("&2&1&3",{&delim-par},v-country-code,tt-cst-decl.alpha2)
         .
  end.   
  if p-cst-code <> v-cst-code or 
     p-country-code <> v-country-code
  then assign 
          p-cst-code = v-cst-code 
          p-country-code = v-country-code
          p-save = yes
          .  

END.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME


&Scoped-define BROWSE-NAME br-cst-decl
&UNDEFINE SELF-NAME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _CUSTOM _MAIN-BLOCK Dialog-Frame 


/* ***************************  Main Block  *************************** */

/* Parent the dialog-box to the ACTIVE-WINDOW, if there is no parent.   */
IF VALID-HANDLE(ACTIVE-WINDOW) AND FRAME {&FRAME-NAME}:PARENT eq ?
THEN FRAME {&FRAME-NAME}:PARENT = ACTIVE-WINDOW.

{ gbl/app_help.i }
{ gbl/brwrepos.i &line-num=10 }

/* Now enable the interface and wait for the exit condition.            */
/* (NOTE: handle ERROR and END-KEY so cleanup code will always fire.    */
MAIN-BLOCK:
DO ON ERROR   UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK
   ON END-KEY UNDO MAIN-BLOCK, LEAVE MAIN-BLOCK:
  RUN MyEnable .     
  /*RUN enable_UI.*/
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
  ENABLE B-exit b-quit B-help B-hist b-add b-cng b-del br-cst-decl 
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
    define variable vI as int no-undo.
    
    { gbl/getcntxt.i get }
    
    for each tt-cst-decl:
        delete tt-cst-decl.
    end.    
    
    FRAME {&frame-name}:TITLE = substitute("Данные таможенной декларации по: &1 &2", 
                                           p-title, 
                                           if p-mode = {&lookup} then "ПРОСМОТР"
                                                                 else ""
                                           ).
    if p-utd then
    do:                                          
       hide b-add b-cng b-del b-quit in frame {&frame-name}.                                         
    end.  
    if p-mode = {&lookup} then do:
       disable b-add b-cng b-del b-quit with frame {&frame-name}.
       hide b-quit in frame {&frame-name}.
       ENABLE B-exit B-help B-hist br-cst-decl 
       WITH FRAME {&FRAME-NAME}.
    end.    
    else do:
        b-exit:LABEL = "&Ввод".
        ENABLE B-exit B-help B-hist b-add b-cng b-del br-cst-decl b-quit
        WITH FRAME {&FRAME-NAME}.
    end.    
    if p-cst-code > "" and num-entries(p-cst-code,{&delim-par}) = num-entries(p-country-code,{&delim-par})  
    then 
    do vI = 1 to num-entries(p-cst-code,{&delim-par}):
        create tt-cst-decl.
        assign
           tt-cst-decl.cst-code = entry(vI,p-cst-code,{&delim-par})
           tt-cst-decl.alpha2 = entry(vI,p-country-code,{&delim-par})           
           .
        find first buf_country no-lock where
                   buf_country.alpha2 = tt-cst-decl.alpha2 no-error.
        if available buf_country then do: 
           assign
               tt-cst-decl.alpha1 = buf_country.alpha1
               tt-cst-decl.short-name = buf_country.short-name
               .  
        end.  
    end.     
    
  VIEW FRAME Dialog-Frame.
  {&OPEN-BROWSERS-IN-QUERY-Dialog-Frame}  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE proc-b-del Dialog-Frame 
PROCEDURE proc-b-del :
/*------------------------------------------------------------------------------
  Purpose:     
  Parameters:  <none>
  Notes:       
------------------------------------------------------------------------------*/
    if available tt-cst-decl then delete tt-cst-decl.
  
END PROCEDURE.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME

