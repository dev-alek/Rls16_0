block-level on error undo, throw.
define input parameter parparentproc as widget-handle no-undo .
define input parameter p-parent-handle  as widget-handle no-undo .
define input parameter p-log-handle  as handle no-undo .
define input parameter p-parameter   as character no-undo .
define variable vss-revision    as character no-undo init "$Revision$":u .
define variable vss-author      as character no-undo init "$Author$":u .
define variable vss-date        as character no-undo init "$Date$":u .
define variable vss-workfile    as character no-undo init "$Workfile$":u .
define variable vss-archive     as character no-undo init "$Archive$":u .
define variable vss-description as character no-undo init "Программа приема чеков с касс" .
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
define variable vss-include-info0 as character format "x(65)" no-undo initial "@(#)$Workfile$ $Revision$".
define new global shared variable g#language as character no-undo .
if g#language <> '' and g#language <> 'rus':U then do:
  undo, return error substitute( '&1. incorrect language&2str-glbl: rus&2db: &3':U, this-procedure :file-name, chr(10), g#language  ).
end.
define new global shared variable g#library  as handle no-undo .
define new global shared variable g#library2 as handle no-undo .
define   shared variable g#auto as logical no-undo.
define   shared variable g#news as logical no-undo.
define   shared variable g#oxml as logical no-undo.
define   shared variable g#esys as logical no-undo.
define   shared variable g#news-source-db as integer no-undo.
define   shared variable g#esys-source-esys as integer no-undo.
define   shared variable g#db-num as integer   no-undo .
define   shared variable g#userid as character no-undo .
define   shared variable g#passwd as character no-undo .
define variable vss-include-info1 as character format "x(65)" no-undo initial "@(#)$Workfile$ $Revision$".
define new global shared variable g#attr-lib  as handle no-undo .
define variable v-attr-lib-variable as handle no-undo .
procedure cd-attr-code :
  define input  parameter p-ucode          as character no-undo .
  define input  parameter p-code           as character no-undo .
  define output parameter p-type           as character no-undo .
  define output parameter p-format         as character no-undo .
  define output parameter p-label          as character no-undo .
  define output parameter p-user-can-edit  as logical   no-undo .
  define output parameter p-output-display as logical   no-undo .
  define output parameter p-other          as character no-undo .
  define output parameter p-prop-list      as character no-undo .
  do
  on error undo, return error return-value
  :
        if (valid-handle(g#attr-lib) <> true) then do:   run gbl/attr-lib.p persistent no-error .   if error-status :error or (valid-handle(g#attr-lib) <> true) then do:     message       "Error starting attr-lib.p" skip       g#attr-lib skip       g#attr-lib :type skip       g#attr-lib :file-name skip       error-status :get-message(1) skip       return-value skip       view-as alert-box error .     stop .   end. end. run cd-attr-code in g#attr-lib
      (input  p-ucode
      ,input  p-code
      ,output p-type
      ,output p-format
      ,output p-label
      ,output p-user-can-edit
      ,output p-output-display
      ,output p-other
      ,output p-prop-list
      ) no-error .
    if error-status :error
    then do:
      undo, return error return-value .
    end.
  end.
end procedure.
procedure cd-attr-tooltip :
  define input  parameter p-ucode   as character no-undo .
  define input  parameter p-code    as character no-undo .
  define output parameter p-tooltip as character no-undo .
  define output parameter p-label   as character no-undo .
  do
  on error undo, return error return-value
  :
        if (valid-handle(g#attr-lib) <> true) then do:   run gbl/attr-lib.p persistent no-error .   if error-status :error or (valid-handle(g#attr-lib) <> true) then do:     message       "Error starting attr-lib.p" skip       g#attr-lib skip       g#attr-lib :type skip       g#attr-lib :file-name skip       error-status :get-message(1) skip       return-value skip       view-as alert-box error .     stop .   end. end. run cd-attr-tooltip in g#attr-lib
      (input  p-ucode
      ,input  p-code
      ,output p-tooltip
      ,output p-label
      ) no-error .
    if error-status :error
    then do:
      undo, return error return-value .
    end.
  end.
end procedure.
procedure cd-attr-value :
  define input  parameter p-db-num    like ub.cash-desk-attr.db-num        no-undo .
  define input  parameter p-obj-code  like ub.cash-desk-attr.obj-code      no-undo .
  define input  parameter p-pos-type  like ub.cash-desk-attr.pos-type      no-undo .
  define input  parameter p-cash-num  like ub.cash-desk-attr.cash-num      no-undo .
  define input  parameter p-ucode     like ub.cash-desk-attr.upper-attr-code      no-undo .
  define input  parameter p-code      like ub.cash-desk-attr.attr-code      no-undo .
  define output parameter p-character like ub.cash-desk-attr.attr-value-character    no-undo .
  define output parameter p-date      like ub.cash-desk-attr.attr-value-date         no-undo .
  define output parameter p-decimal   like ub.cash-desk-attr.attr-value-decimal      no-undo .
  define output parameter p-integer   like ub.cash-desk-attr.attr-value-integer      no-undo .
  define output parameter p-logical   like ub.cash-desk-attr.attr-value-logical      no-undo .
  define output parameter p-type      as character no-undo .
  do
  on error undo, return error return-value
  :
        if (valid-handle(g#attr-lib) <> true) then do:   run gbl/attr-lib.p persistent no-error .   if error-status :error or (valid-handle(g#attr-lib) <> true) then do:     message       "Error starting attr-lib.p" skip       g#attr-lib skip       g#attr-lib :type skip       g#attr-lib :file-name skip       error-status :get-message(1) skip       return-value skip       view-as alert-box error .     stop .   end. end. run cd-attr-value in g#attr-lib
      (input  p-db-num
      ,input  p-obj-code
      ,input  p-pos-type
      ,input  p-cash-num
      ,input  p-ucode
      ,input  p-code
      ,output p-character
      ,output p-date
      ,output p-decimal
      ,output p-integer
      ,output p-logical
      ,output p-type
      ) no-error .
    if error-status :error
    then do:
      undo, return error return-value .
    end.
  end.
end procedure.
procedure cd-attr-write :
  define input parameter p-db-num    like ub.cash-desk-attr.db-num     no-undo .
  define input parameter p-obj-code  like ub.cash-desk-attr.obj-code   no-undo .
  define input parameter p-pos-type  like ub.cash-desk-attr.pos-type   no-undo .
  define input parameter p-cash-num  like ub.cash-desk-attr.cash-num   no-undo .
  define input parameter p-ucode     like ub.cash-desk-attr.upper-attr-code  no-undo .
  define input parameter p-code      like ub.cash-desk-attr.attr-code  no-undo .
  define input parameter p-character like ub.cash-desk-attr.attr-value-character no-undo .
  define input parameter p-date      like ub.cash-desk-attr.attr-value-date      no-undo .
  define input parameter p-decimal   like ub.cash-desk-attr.attr-value-decimal   no-undo .
  define input parameter p-integer   like ub.cash-desk-attr.attr-value-integer   no-undo .
  define input parameter p-logical   like ub.cash-desk-attr.attr-value-logical   no-undo .
  do
  on error undo, return error return-value
  :
        if (valid-handle(g#attr-lib) <> true) then do:   run gbl/attr-lib.p persistent no-error .   if error-status :error or (valid-handle(g#attr-lib) <> true) then do:     message       "Error starting attr-lib.p" skip       g#attr-lib skip       g#attr-lib :type skip       g#attr-lib :file-name skip       error-status :get-message(1) skip       return-value skip       view-as alert-box error .     stop .   end. end. run cd-attr-write in g#attr-lib
      (input p-db-num
      ,input p-obj-code
      ,input p-pos-type
      ,input p-cash-num
      ,input p-ucode
      ,input p-code
      ,input p-character
      ,input p-date
      ,input p-decimal
      ,input p-integer
      ,input p-logical
      ) no-error .
    if error-status :error
    then do:
      undo, return error return-value .
    end.
  end.
end procedure.
procedure cd-attr-exist :
  define input  parameter p-db-num   like ub.cash-desk-attr.db-num     no-undo .
  define input  parameter p-obj-code like ub.cash-desk-attr.obj-code   no-undo .
  define input  parameter p-pos-type like ub.cash-desk-attr.pos-type   no-undo .
  define input  parameter p-cash-num like ub.cash-desk-attr.cash-num   no-undo .
  define input  parameter p-ucode    like ub.cash-desk-attr.upper-attr-code  no-undo .
  define input  parameter p-code     like ub.cash-desk-attr.attr-code  no-undo .
  define output parameter p-exist    as logical  no-undo .
  do
  on error undo, return error return-value
  :
        if (valid-handle(g#attr-lib) <> true) then do:   run gbl/attr-lib.p persistent no-error .   if error-status :error or (valid-handle(g#attr-lib) <> true) then do:     message       "Error starting attr-lib.p" skip       g#attr-lib skip       g#attr-lib :type skip       g#attr-lib :file-name skip       error-status :get-message(1) skip       return-value skip       view-as alert-box error .     stop .   end. end. run cd-attr-exist in g#attr-lib
      (input  p-db-num
      ,input  p-obj-code
      ,input  p-pos-type
      ,input  p-cash-num
      ,input  p-ucode
      ,input  p-code
      ,output p-exist
      ) no-error .
    if error-status :error
    then do:
      undo, return error return-value .
    end.
  end.
end procedure.
procedure cd-attr-delete :
  define input parameter  p-db-num   like ub.cash-desk-attr.db-num     no-undo .
  define input parameter  p-obj-code like ub.cash-desk-attr.obj-code   no-undo .
  define input parameter  p-pos-type like ub.cash-desk-attr.pos-type   no-undo .
  define input parameter  p-cash-num like ub.cash-desk-attr.cash-num   no-undo .
  define input parameter  p-ucode     like ub.cash-desk-attr.upper-attr-code  no-undo .
  define input parameter  p-code     like ub.cash-desk-attr.attr-code  no-undo .
  define output parameter p-deleted  as logical no-undo.
  do
  on error undo, return error return-value
  :
        if (valid-handle(g#attr-lib) <> true) then do:   run gbl/attr-lib.p persistent no-error .   if error-status :error or (valid-handle(g#attr-lib) <> true) then do:     message       "Error starting attr-lib.p" skip       g#attr-lib skip       g#attr-lib :type skip       g#attr-lib :file-name skip       error-status :get-message(1) skip       return-value skip       view-as alert-box error .     stop .   end. end. run cd-attr-delete in g#attr-lib
      (input  p-db-num
      ,input  p-obj-code
      ,input  p-pos-type
      ,input  p-cash-num
      ,input  p-ucode
      ,input  p-code
      ,output p-deleted
      ) no-error .
    if error-status :error
    then do:
      undo, return error return-value .
    end.
  end.
end procedure.
procedure cd-attr-news :
  define input  parameter p-ucode          as character no-undo .
  define input  parameter p-code           as character no-undo .
  define output parameter p-news           as logical   no-undo .
  define output parameter p-from-gbd       as logical   no-undo .
  define output parameter p-from-ubd       as logical   no-undo .
  do
  on error undo, return error return-value
  :
        if (valid-handle(g#attr-lib) <> true) then do:   run gbl/attr-lib.p persistent no-error .   if error-status :error or (valid-handle(g#attr-lib) <> true) then do:     message       "Error starting attr-lib.p" skip       g#attr-lib skip       g#attr-lib :type skip       g#attr-lib :file-name skip       error-status :get-message(1) skip       return-value skip       view-as alert-box error .     stop .   end. end. run cd-attr-news in g#attr-lib
      (
       input  p-ucode
      ,input  p-code
      ,output p-news
      ,output p-from-gbd
      ,output p-from-ubd
      ) no-error .
    if error-status :error
    then do:
      undo, return error return-value .
    end.
  end.
end procedure.
procedure cd-attr-hist :
  define input  parameter p-ucode          as character no-undo .
  define input  parameter p-code           as character no-undo .
  define output parameter p-hist           as logical   no-undo .
  do
  on error undo, return error return-value
  :
        if (valid-handle(g#attr-lib) <> true) then do:   run gbl/attr-lib.p persistent no-error .   if error-status :error or (valid-handle(g#attr-lib) <> true) then do:     message       "Error starting attr-lib.p" skip       g#attr-lib skip       g#attr-lib :type skip       g#attr-lib :file-name skip       error-status :get-message(1) skip       return-value skip       view-as alert-box error .     stop .   end. end. run cd-attr-hist in g#attr-lib
      (input  p-ucode
      ,input  p-code
      ,output p-hist
      ) no-error .
    if error-status :error
    then do:
      undo, return error return-value .
    end.
  end.
end procedure.
function cd-attr-parse-date-time returns date
(input  p-string as character
,output p-time   as integer
):
  define variable v-return-value as date      no-undo .
    if (valid-handle(g#attr-lib) <> true) then do:   run gbl/attr-lib.p persistent no-error .   if error-status :error or (valid-handle(g#attr-lib) <> true) then do:     message       "Error starting attr-lib.p" skip       g#attr-lib skip       g#attr-lib :type skip       g#attr-lib :file-name skip       error-status :get-message(1) skip       return-value skip       view-as alert-box error .     stop .   end. end. run cd-attr-parse-date-time-proc in g#attr-lib
    (input  p-string
    ,output p-time
    ,output v-return-value
    ) no-error .
  if error-status :error
  then do:
    return ? .
  end.
  return v-return-value .
end function.
procedure last-check-date-time :
  define input parameter parparentproc as widget-handle no-undo .
  define input parameter p-db-num like ub.cash-desk-attr.db-num no-undo .
  define input parameter p-obj-code like ub.cash-desk-attr.obj-code no-undo .
  define input parameter p-pos-type like ub.cash-desk-attr.pos-type no-undo .
  define input parameter p-cash-num like ub.cash-desk-attr.cash-num no-undo .
  define input-output parameter p-character as character no-undo .
  define input-output parameter p-date      as date      no-undo .
  define input-output parameter p-decimal   as decimal   no-undo .
  define input-output parameter p-integer   as integer   no-undo .
  define input-output parameter p-logical   as logical   no-undo .
  define output parameter p-setted as logical no-undo .
  do
  on error undo, return error return-value
  :
        if (valid-handle(g#attr-lib) <> true) then do:   run gbl/attr-lib.p persistent no-error .   if error-status :error or (valid-handle(g#attr-lib) <> true) then do:     message       "Error starting attr-lib.p" skip       g#attr-lib skip       g#attr-lib :type skip       g#attr-lib :file-name skip       error-status :get-message(1) skip       return-value skip       view-as alert-box error .     stop .   end. end. run last-check-date-time in g#attr-lib
      (input  p-db-num
      ,input  p-obj-code
      ,input  p-pos-type
      ,input  p-cash-num
      ,input-output p-character
      ,input-output p-date
      ,input-output p-decimal
      ,input-output p-integer
      ,input-output p-logical
      ,output p-setted
      ) no-error .
    if error-status :error
    then do:
      undo, return error return-value .
    end.
  end.
end procedure.
function cd-attr-cd-datetostring returns character
(input  p-date as date
):
  define variable v-return-value as character no-undo .
    if (valid-handle(g#attr-lib) <> true) then do:   run gbl/attr-lib.p persistent no-error .   if error-status :error or (valid-handle(g#attr-lib) <> true) then do:     message       "Error starting attr-lib.p" skip       g#attr-lib skip       g#attr-lib :type skip       g#attr-lib :file-name skip       error-status :get-message(1) skip       return-value skip       view-as alert-box error .     stop .   end. end. run cd-attr-cd-datetostring-proc in g#attr-lib
    (input  p-date
    ,output v-return-value
    ) no-error .
  if error-status :error
  then do:
    return ? .
  end.
  return v-return-value .
end function.
procedure cd-attr-last-report-params :
  define input parameter parparentproc as widget-handle no-undo .
  define input parameter p-db-num like ub.cash-desk-attr.db-num no-undo .
  define input parameter p-obj-code like ub.cash-desk-attr.obj-code no-undo .
  define input parameter p-pos-type like ub.cash-desk-attr.pos-type no-undo .
  define input parameter p-cash-num like ub.cash-desk-attr.cash-num no-undo .
  define input-output parameter p-character as character no-undo .
  define input-output parameter p-date      as date      no-undo .
  define input-output parameter p-decimal   as decimal   no-undo .
  define input-output parameter p-integer   as integer   no-undo .
  define input-output parameter p-logical   as logical   no-undo .
  define output parameter p-setted as logical no-undo .
  do
  on error undo, return error return-value
  :
        if (valid-handle(g#attr-lib) <> true) then do:   run gbl/attr-lib.p persistent no-error .   if error-status :error or (valid-handle(g#attr-lib) <> true) then do:     message       "Error starting attr-lib.p" skip       g#attr-lib skip       g#attr-lib :type skip       g#attr-lib :file-name skip       error-status :get-message(1) skip       return-value skip       view-as alert-box error .     stop .   end. end. run cd-attr-last-report-params in g#attr-lib
      (input  p-db-num
      ,input  p-obj-code
      ,input  p-pos-type
      ,input  p-cash-num
      ,input-output p-character
      ,input-output p-date
      ,input-output p-decimal
      ,input-output p-integer
      ,input-output p-logical
      ,output p-setted
      ) no-error .
    if error-status :error
    then do:
      undo, return error return-value .
    end.
  end.
end procedure.
procedure cd-attr-last-check-params :
  define input parameter parparentproc as widget-handle no-undo .
  define input parameter p-db-num like ub.cash-desk-attr.db-num no-undo .
  define input parameter p-obj-code like ub.cash-desk-attr.obj-code no-undo .
  define input parameter p-pos-type like ub.cash-desk-attr.pos-type no-undo .
  define input parameter p-cash-num like ub.cash-desk-attr.cash-num no-undo .
  define input-output parameter p-character as character no-undo .
  define input-output parameter p-date      as date      no-undo .
  define input-output parameter p-decimal   as decimal   no-undo .
  define input-output parameter p-integer   as integer   no-undo .
  define input-output parameter p-logical   as logical   no-undo .
  define output parameter p-setted as logical no-undo .
  do
  on error undo, return error return-value
  :
        if (valid-handle(g#attr-lib) <> true) then do:   run gbl/attr-lib.p persistent no-error .   if error-status :error or (valid-handle(g#attr-lib) <> true) then do:     message       "Error starting attr-lib.p" skip       g#attr-lib skip       g#attr-lib :type skip       g#attr-lib :file-name skip       error-status :get-message(1) skip       return-value skip       view-as alert-box error .     stop .   end. end. run cd-attr-last-check-params in g#attr-lib
      (input  p-db-num
      ,input  p-obj-code
      ,input  p-pos-type
      ,input  p-cash-num
      ,input-output p-character
      ,input-output p-date
      ,input-output p-decimal
      ,input-output p-integer
      ,input-output p-logical
      ,output p-setted
      ) no-error .
    if error-status :error
    then do:
      undo, return error return-value .
    end.
  end.
end procedure.
procedure cd-attr-last-check-date-time :
  define input parameter parparentproc as widget-handle no-undo .
  define input  parameter p-db-num like ub.cash-desk-attr.db-num no-undo .
  define input  parameter p-obj-code like ub.cash-desk-attr.obj-code no-undo .
  define input  parameter p-pos-type like ub.cash-desk-attr.pos-type no-undo .
  define input  parameter p-cash-num like ub.cash-desk-attr.cash-num no-undo .
  define input-output parameter p-character as character no-undo .
  define input-output parameter p-date      as date      no-undo .
  define input-output parameter p-decimal   as decimal   no-undo .
  define input-output parameter p-integer   as integer   no-undo .
  define input-output parameter p-logical   as logical   no-undo .
  define output parameter p-setted as logical no-undo .
  do
  on error undo, return error return-value
  :
        if (valid-handle(g#attr-lib) <> true) then do:   run gbl/attr-lib.p persistent no-error .   if error-status :error or (valid-handle(g#attr-lib) <> true) then do:     message       "Error starting attr-lib.p" skip       g#attr-lib skip       g#attr-lib :type skip       g#attr-lib :file-name skip       error-status :get-message(1) skip       return-value skip       view-as alert-box error .     stop .   end. end. run cd-attr-last-check-maria in g#attr-lib
      (input  p-db-num
      ,input  p-obj-code
      ,input  p-pos-type
      ,input  p-cash-num
      ,input-output p-character
      ,input-output p-date
      ,input-output p-decimal
      ,input-output p-integer
      ,input-output p-logical
      ,output p-setted
      ) no-error .
    if error-status :error
    then do:
      undo, return error return-value .
    end.
  end.
end procedure.
procedure cd-attr-periodic-tasks :
define input  parameter p-db-num like ub.cash-desk-attr.db-num no-undo .
define input  parameter p-obj-code like ub.cash-desk-attr.obj-code no-undo .
define input  parameter p-pos-type like ub.cash-desk-attr.pos-type no-undo .
define input  parameter p-cash-num like ub.cash-desk-attr.cash-num no-undo .
define input-output parameter p-value as character no-undo .
define output parameter p-setted as logical no-undo .
  do
  on error undo, return error return-value
  :
        if (valid-handle(g#attr-lib) <> true) then do:   run gbl/attr-lib.p persistent no-error .   if error-status :error or (valid-handle(g#attr-lib) <> true) then do:     message       "Error starting attr-lib.p" skip       g#attr-lib skip       g#attr-lib :type skip       g#attr-lib :file-name skip       error-status :get-message(1) skip       return-value skip       view-as alert-box error .     stop .   end. end. run cd-attr-periodic-tasks in g#attr-lib
      (input  p-db-num
      ,input  p-obj-code
      ,input  p-pos-type
      ,input  p-cash-num
      ,input-output p-value
      ,output p-setted
      ) no-error .
    if error-status :error
    then do:
      undo, return error return-value .
    end.
  end.
end procedure.
function cd-attr_get-attr-int returns integer
(buffer buf_cash-desk for ub.cash-desk
,input p-upper-attr-code as character
,input p-attr-code as character
,output p-mes as character
):
  define variable v-return-value as integer   no-undo .
    if (valid-handle(g#attr-lib) <> true) then do:   run gbl/attr-lib.p persistent no-error .   if error-status :error or (valid-handle(g#attr-lib) <> true) then do:     message       "Error starting attr-lib.p" skip       g#attr-lib skip       g#attr-lib :type skip       g#attr-lib :file-name skip       error-status :get-message(1) skip       return-value skip       view-as alert-box error .     stop .   end. end. run cd-attr_get-attr-int-proc in g#attr-lib
    (buffer buf_cash-desk
    ,input  p-upper-attr-code
    ,input  p-attr-code
    ,output p-mes
    ,output v-return-value
    ) no-error .
  if error-status :error
  then do:
    assign
      p-mes = substitute("Неизвестная ошибка при вызове процедуры cd-attr_get-attr-int-proc &1 &2"
                        ,error-status :get-message(1)
                        ,return-value
                        )
    .
    return ? .
  end.
  return v-return-value .
end function.
function cd-attr_get-attr-log returns logical
(buffer buf_cash-desk for ub.cash-desk
,input p-upper-attr-code as character
,input p-attr-code as character
,output p-mes as character
):
  define variable v-return-value as logical   no-undo .
    if (valid-handle(g#attr-lib) <> true) then do:   run gbl/attr-lib.p persistent no-error .   if error-status :error or (valid-handle(g#attr-lib) <> true) then do:     message       "Error starting attr-lib.p" skip       g#attr-lib skip       g#attr-lib :type skip       g#attr-lib :file-name skip       error-status :get-message(1) skip       return-value skip       view-as alert-box error .     stop .   end. end. run cd-attr_get-attr-log-proc in g#attr-lib
    (buffer buf_cash-desk
    ,input  p-upper-attr-code
    ,input  p-attr-code
    ,output p-mes
    ,output v-return-value
    ) no-error .
  if error-status :error
  then do:
    assign
      p-mes = substitute("Неизвестная ошибка при вызове процедуры cd-attr_get-attr-log-proc &1 &2"
                        ,error-status :get-message(1)
                        ,return-value
                        )
    .
    return ? .
  end.
  return v-return-value .
end function.
procedure cd-attr_check-marketer :
  define input parameter p-db-num   like ub.cash-desk-attr.db-num     no-undo .
  define input parameter p-obj-code like ub.cash-desk-attr.obj-code   no-undo .
  define input parameter p-pos-type like ub.cash-desk-attr.pos-type   no-undo .
  define input parameter p-cash-num like ub.cash-desk-attr.cash-num   no-undo .
  define input parameter p-ucode     like ub.cash-desk-attr.upper-attr-code  no-undo .
  define input parameter p-code     like ub.cash-desk-attr.attr-code  no-undo .
  define input parameter p-value as character no-undo .
  define input parameter p-mode  as character no-undo .
  define output parameter p-correct     as logical no-undo .
  define output parameter p-error-code  as character no-undo .
  do
  on error undo, return error return-value
  :
        if (valid-handle(g#attr-lib) <> true) then do:   run gbl/attr-lib.p persistent no-error .   if error-status :error or (valid-handle(g#attr-lib) <> true) then do:     message       "Error starting attr-lib.p" skip       g#attr-lib skip       g#attr-lib :type skip       g#attr-lib :file-name skip       error-status :get-message(1) skip       return-value skip       view-as alert-box error .     stop .   end. end. run cd-attr_check-marketer in g#attr-lib
      (input  p-db-num
      ,input  p-obj-code
      ,input  p-pos-type
      ,input  p-cash-num
      ,input  p-ucode
      ,input  p-code
      ,input  p-value
      ,input  p-mode
      ,output p-correct
      ,output p-error-code
      ) no-error .
    if error-status :error
    then do:
      undo, return error return-value .
    end.
  end.
end procedure.
procedure cd-attr-manual-edit :
  define input  parameter p-ucode          as character no-undo .
  define input  parameter p-code           as character no-undo .
  define output parameter p-section-num    as integer no-undo .
  do
  on error undo, return error return-value
  :
        if (valid-handle(g#attr-lib) <> true) then do:   run gbl/attr-lib.p persistent no-error .   if error-status :error or (valid-handle(g#attr-lib) <> true) then do:     message       "Error starting attr-lib.p" skip       g#attr-lib skip       g#attr-lib :type skip       g#attr-lib :file-name skip       error-status :get-message(1) skip       return-value skip       view-as alert-box error .     stop .   end. end. run cd-attr-manual-edit in g#attr-lib
      (input  p-ucode
      ,input  p-code
      ,output p-section-num
      ) no-error .
    if error-status :error
    then do:
      undo, return error return-value .
    end.
  end.
end procedure.
procedure cd-attr-batch-edit :
  define input  parameter p-ucode          as character no-undo .
  define input  parameter p-code           as character no-undo .
  define output parameter p-section-num    as integer no-undo .
  do
  on error undo, return error return-value
  :
        if (valid-handle(g#attr-lib) <> true) then do:   run gbl/attr-lib.p persistent no-error .   if error-status :error or (valid-handle(g#attr-lib) <> true) then do:     message       "Error starting attr-lib.p" skip       g#attr-lib skip       g#attr-lib :type skip       g#attr-lib :file-name skip       error-status :get-message(1) skip       return-value skip       view-as alert-box error .     stop .   end. end. run cd-attr-batch-edit in g#attr-lib
      (input  p-ucode
      ,input  p-code
      ,output p-section-num
      ) no-error .
    if error-status :error
    then do:
      undo, return error return-value .
    end.
  end.
end procedure.
procedure cd-attr-send-param :
  define input  parameter p-ucode          as character no-undo .
  define input  parameter p-code           as character no-undo .
  define output parameter p-send-param     as logical no-undo .
  do
  on error undo, return error return-value
  :
        if (valid-handle(g#attr-lib) <> true) then do:   run gbl/attr-lib.p persistent no-error .   if error-status :error or (valid-handle(g#attr-lib) <> true) then do:     message       "Error starting attr-lib.p" skip       g#attr-lib skip       g#attr-lib :type skip       g#attr-lib :file-name skip       error-status :get-message(1) skip       return-value skip       view-as alert-box error .     stop .   end. end. run cd-attr-send-param in g#attr-lib
      (input  p-ucode
      ,input  p-code
      ,output p-send-param
      ) no-error .
    if error-status :error
    then do:
      undo, return error return-value .
    end.
  end.
end procedure.
define NEW shared variable base-cass as int no-undo.
define NEW shared variable right-curs as log no-undo.
define NEW shared variable curr-list as char no-undo.
define NEW shared variable pay-list as character no-undo.
define NEW shared variable nal as integer no-undo.
define NEW shared variable kassa-rub-code      as  integer  no-undo .
define NEW shared variable unq-artc as logical no-undo init no.
define NEW shared variable val-abbr as character no-undo.
define NEW shared variable val-cass as character no-undo.
define NEW shared variable val-shop as character no-undo.
define NEW shared variable pay-val as character no-undo.
define NEW shared variable pay-cass as character no-undo.
define NEW shared variable pay-shop as character no-undo.
define NEW shared variable nal-rub as integer no-undo.
define NEW shared variable abbr as character no-undo.
define NEW shared variable pay-nal as integer no-undo.
define NEW shared variable cass-card as character no-undo.
define NEW shared variable trade-card as character no-undo.
define NEW shared variable curr-card as character no-undo.
define NEW shared variable not-nal as integer no-undo.
define NEW shared variable lll as int no-undo initial 0.
define NEW shared variable ibmspool as character no-undo .
define NEW shared variable ibmgroup as logical no-undo init yes.
define NEW SHARED variable specgrp as character no-undo init '':U.
define NEW shared variable varscales-pref as character no-undo .
define NEW shared variable varpgscales-pref as character no-undo .
define variable vss-include-info2 as character format "x(65)" no-undo initial "@(#)$Workfile$ $Revision$".
define variable varscales-pref-type2 as character no-undo.
varscales-pref  = ?.
if (valid-handle(g#library) <> true) then do:   run gbl/library.p persistent no-error .   if error-status :error or (valid-handle(g#library) <> true) then do:     message       "Error starting library.p" skip       g#library skip       g#library :type skip       g#library :file-name skip       error-status :get-message(1) skip       return-value skip       view-as alert-box error .     stop .   end. end. run conf-rd in g#library
  (input  'sclspref':u
  ,input  '':u
  ,input  '':u
  ,input  0
  ,input  '':u
  ,input  '':u
  ,input  '':u
  ,input  no
  ,output varscales-pref
  ,output varscales-pref-type2
  ) no-error .
if varscales-pref = ? then do:
  assign
  varscales-pref = '21,23,25':U.
end.
define variable varpgscales-pref-type2 as character no-undo.
varpgscales-pref  = ?.
if (valid-handle(g#library) <> true) then do:   run gbl/library.p persistent no-error .   if error-status :error or (valid-handle(g#library) <> true) then do:     message       "Error starting library.p" skip       g#library skip       g#library :type skip       g#library :file-name skip       error-status :get-message(1) skip       return-value skip       view-as alert-box error .     stop .   end. end. run conf-rd in g#library
  (input  'scpgpref':u
  ,input  '':u
  ,input  '':u
  ,input  0
  ,input  '':u
  ,input  '':u
  ,input  '':u
  ,input  no
  ,output varpgscales-pref
  ,output varpgscales-pref-type2
  ) no-error .
if varpgscales-pref = ? then do:
  assign
  varpgscales-pref = '24IIIIIQQ000C,28IIIIIQQQ00C':U.
end.
define NEW SHARED temp-table chk_doc no-undo
field doc-code as char
field chk-date as date
field chk-time as int
field chk-num as int
field g-lines as int
field p-lines as int
.
define variable os-er     as integer.
define variable v-index   as integer   no-undo .
define variable conf-attr as character no-undo.
define variable conf-par  as character no-undo.
define variable par-type  as character no-undo.
define temp-table tt-sum-grp no-undo
    like  ub.sum-grp
    field code-2 as integer
    field gtype  as integer
    .
procedure get-last-check-date-time :
    define input parameter p-db-num like ub.cash-desk.db-num no-undo .
    define input parameter p-obj-code like ub.cash-desk.obj-code no-undo .
    define input parameter p-pos-type like ub.cash-desk.pos-type no-undo .
    define input parameter p-cash-num like ub.cash-desk.cash-num no-undo .
    define output parameter p-date like ub.chk-doc.chk-date no-undo .
    define output parameter p-time like ub.chk-doc.chk-time no-undo .
    define variable v-last-date like ub.chk-doc.chk-date no-undo .
    define variable v-last-time like ub.chk-doc.chk-date no-undo .
    define variable v-character as character no-undo .
    define variable v-date      as date      no-undo .
    define variable v-decimal   as decimal   no-undo .
    define variable v-integer   as integer   no-undo .
    define variable v-logical   as logical   no-undo .
    define variable v-attr-type as character no-undo .
    define buffer buf_chk-doc     for ub.chk-doc.
    define buffer buf_c-cash-desk for ub.c-cash-desk.
    do
        on error undo, return error
        :
        run cd-attr-value in this-procedure (
            input g#db-num
            ,input p-obj-code
            ,input p-pos-type
            ,input p-cash-num
            ,input 'MAGIA-XML_operative':U
            ,input 'last-check-date-time':U
            ,output v-character
            ,output v-date
            ,output v-decimal
            ,output v-integer
            ,output v-logical
            ,output v-attr-type     ) no-error.
        if v-character = "":U
            or v-character = ?
            then
        do:
            FIND FIRST BUF_c-CASh-DESK NO-LOCK where
                buf_c-cash-desk.db-num = g#db-num
                AND buf_c-cash-desk.pos-type = p-pos-type
                AND buf_c-cash-desk.cash-num = p-cash-num
                AND buf_c-cash-desk.subject  = 'cash-desk':U
                and buf_c-cash-desk.action = integer('1':U) use-index pi no-error .
            if available buf_c-cash-desk then
            do:
                assign
                    p-date = buf_c-cash-desk.corr-date
                    p-time = buf_c-cash-desk.corr-time
                    .
            end.
            else
            do:
                find first buf_chk-doc no-lock where
                    buf_chk-doc.obj-type = 'маг':U
                    AND buf_chk-doc.obj-code = p-obj-code no-error.
                if not available buf_chk-doc then
                do:
                    return error.
                end.
                assign
                    p-date = buf_chk-doc.chk-date - 1
                    p-time = buf_chk-doc.chk-time
                    .
            end.
        end.
        else
        do:
            assign
                p-date = cd-attr-parse-date-time( v-character, output p-time )
        no-error .
            if error-status:error then return error .
        end.
    end.
end procedure.
procedure get-last-check-params :
    define input parameter p-db-num like ub.cash-desk.db-num no-undo .
    define input parameter p-obj-code like ub.cash-desk.obj-code no-undo .
    define input parameter p-pos-type like ub.cash-desk.pos-type no-undo .
    define input parameter p-cash-num like ub.cash-desk.cash-num no-undo .
    define output parameter p-date like ub.chk-doc.chk-date no-undo .
    define output parameter p-time like ub.chk-doc.chk-time no-undo .
    define output parameter p-shift-num like ub.chk-doc.shift-num no-undo init 0.
    define output parameter p-z-count like ub.chk-doc.z-number no-undo init 0.
    define output parameter p-chk-num like ub.chk-doc.chk-num no-undo init 0.
    define variable v-last-date like ub.chk-doc.chk-date no-undo .
    define variable v-last-time like ub.chk-doc.chk-date no-undo .
    define variable v-character as character no-undo .
    define variable v-date      as date      no-undo .
    define variable v-decimal   as decimal   no-undo .
    define variable v-integer   as integer   no-undo .
    define variable v-logical   as logical   no-undo .
    define variable v-attr-type as character no-undo .
    define buffer buf_chk-doc     for ub.chk-doc.
    define buffer buf_c-cash-desk for ub.c-cash-desk.
    do
        on error undo, return error
        :
        run cd-attr-value in this-procedure (
            input g#db-num
            ,input p-obj-code
            ,input p-pos-type
            ,input p-cash-num
            ,input if p-pos-type eq 'IBM-XML':U
            then 'IBM-XML_operative':U
            else 'AUTOTANK_operative':U
            ,input if p-pos-type = 'IBM-XML':U
            then 'last-check-params':U
            else 'last-check-params':U
            ,output v-character
            ,output v-date
            ,output v-decimal
            ,output v-integer
            ,output v-logical
            ,output v-attr-type     ) no-error.
        if v-character = "":U
            or v-character = ?
            then
        do:
            FIND FIRST BUF_c-CASh-DESK NO-LOCK where
                buf_c-cash-desk.db-num = g#db-num
                AND buf_c-cash-desk.pos-type = p-pos-type
                AND buf_c-cash-desk.cash-num = p-cash-num
                AND buf_c-cash-desk.subject  = 'cash-desk':U
                and buf_c-cash-desk.action = integer('1':U) use-index pi no-error .
            if available buf_c-cash-desk then
            do:
                assign
                    p-date = buf_c-cash-desk.corr-date
                    p-time = buf_c-cash-desk.corr-time
                    .
            end.
            else
            do:
                find first buf_chk-doc no-lock where
                    buf_chk-doc.obj-type = 'маг':U
                    AND buf_chk-doc.obj-code = p-obj-code no-error.
                if not available buf_chk-doc then
                do:
                    return error.
                end.
                assign
                    p-date      = buf_chk-doc.chk-date - 1
                    p-time      = buf_chk-doc.chk-time
                    p-shift-num = buf_chk-doc.shift-num
                    p-z-count   = buf_chk-doc.z-number
                    p-chk-num   = buf_chk-doc.chk-num
                    .
            end.
        end.
        else
        do:
            assign
                p-date      = cd-attr-parse-date-time( substring(v-character, 1, 19), output p-time )
                p-shift-num = integer(entry(3, v-character, chr(32) ))
                p-shift-num = (if p-shift-num = ? then 0 else p-shift-num)
                p-z-count   = integer(entry(4, v-character, chr(32) ))
                p-z-count   = (if p-z-count = ? then 0 else p-z-count)
                p-chk-num   = integer(entry(5, v-character, chr(32) ))
        no-error .
            if error-status:error then return error .
        end.
    end.
end procedure.
procedure get-last-report-params :
    define input parameter p-db-num like ub.cash-desk.db-num no-undo .
    define input parameter p-obj-code like ub.cash-desk.obj-code no-undo .
    define input parameter p-pos-type like ub.cash-desk.pos-type no-undo .
    define input parameter p-cash-num like ub.cash-desk.cash-num no-undo .
    define output parameter p-date like ub.chk-slip-head.slip-dt no-undo .
    define output parameter p-time like ub.chk-doc.chk-time no-undo .
    define output parameter p-shift-num like ub.chk-slip-head.CashShiftNum no-undo init 0.
    define variable v-last-date like ub.chk-doc.chk-date no-undo .
    define variable v-last-time like ub.chk-doc.chk-date no-undo .
    define variable v-character as character no-undo .
    define variable v-date      as date      no-undo .
    define variable v-decimal   as decimal   no-undo .
    define variable v-integer   as integer   no-undo .
    define variable v-logical   as logical   no-undo .
    define variable v-date1     as character no-undo .
    define variable v-date2     as character no-undo .
    define variable v-attr-type as character no-undo .
    define variable v-open-date as character no-undo .
    define variable v-open-time as character no-undo .
    define buffer buf_shift-obj for ub.shift-obj .
    define buffer buf_c-cash-desk   for ub.c-cash-desk.
    do
        on error undo, return error
        :
        run cd-attr-value in this-procedure (
            input g#db-num
            ,input p-obj-code
            ,input p-pos-type
            ,input p-cash-num
            ,input if p-pos-type eq 'IBM-XML':U
            then 'IBM-XML_operative':U
            else 'AUTOTANK_operative':U
            ,input if p-pos-type = 'IBM-XML':U
            then 'last-report-params':U
            else 'last-report-params':U
            ,output v-character
            ,output v-date
            ,output v-decimal
            ,output v-integer
            ,output v-logical
            ,output v-attr-type     ) no-error.
        if v-character = "":U
            or v-character = ?
            then
        do:
            find last buf_shift-obj exclusive-lock
                where buf_shift-obj.obj-type  = 'маг':U
                and buf_shift-obj.obj-code    = p-obj-code
                and buf_shift-obj.status_     = 'зкр':U
                use-index stts
                no-error.
            if available buf_shift-obj then
            do:
            v-open-date = string(YEAR(date(buf_shift-obj.open-date)), "9999":U) + "-":U +
                string(Month(date(buf_shift-obj.open-date)), "99":U) + "-":U +
                string(DAY(date(buf_shift-obj.open-date)), "99":U) .
            v-open-time = string(buf_shift-obj.open-time,"HH:MM:SS") .
            assign
                p-date      = cd-attr-parse-date-time( string(v-open-date + " " + v-open-time), output p-time )
                p-shift-num = buf_shift-obj.shift-num
                .
             end.
        end.
        else
        do:
            assign
                p-date      = cd-attr-parse-date-time( substring(v-character, 1, 19), output p-time )
                p-shift-num = integer(entry(3, v-character, chr(32) ))
                p-shift-num = (if p-shift-num = ? then 0 else p-shift-num)
        no-error .
            if error-status:error then return error .
        end.
    end.
end procedure.
procedure get-last-check-maria :
    define input parameter p-db-num like ub.cash-desk.db-num no-undo .
    define input parameter p-obj-code like ub.cash-desk.obj-code no-undo .
    define input parameter p-cash-num like ub.cash-desk.cash-num no-undo .
    define output parameter p-date like ub.chk-doc.chk-date no-undo .
    define output parameter p-z-count like ub.chk-doc.z-number no-undo init 0.
    define output parameter p-num-recs as integer no-undo .
    define output parameter p-p-date like ub.chk-doc.chk-date no-undo .
    define output parameter p-p-z-count like ub.chk-doc.z-number no-undo init 0.
    define output parameter p-p-num-recs as integer no-undo .
    define variable v-last-date like ub.chk-doc.chk-date no-undo .
    define variable v-last-time like ub.chk-doc.chk-date no-undo .
    define variable v-character as character no-undo .
    define variable v-date      as date      no-undo .
    define variable v-decimal   as decimal   no-undo .
    define variable v-integer   as integer   no-undo .
    define variable v-logical   as logical   no-undo .
    define variable v-attr-type as character no-undo .
    define buffer buf_chk-doc     for ub.chk-doc.
    define buffer buf_c-cash-desk for ub.c-cash-desk.
    do
        on error undo, return error
        :
        run cd-attr-value in this-procedure (
            input p-db-num
            ,input p-obj-code
            ,input 'MARIA':U
            ,input p-cash-num
            ,input 'MARIA_operative':U
            ,input 'last-check-maria':U
            ,output v-character
            ,output v-date
            ,output v-decimal
            ,output v-integer
            ,output v-logical
            ,output v-attr-type     ) no-error.
        if v-character = "":U
            or v-character = ?
            then
        do:
            FIND FIRST BUF_c-CASh-DESK NO-LOCK where
                buf_c-cash-desk.db-num = p-db-num
                AND buf_c-cash-desk.pos-type = 'MARIA':U
                AND buf_c-cash-desk.cash-num = p-cash-num
                AND buf_c-cash-desk.subject  = 'cash-desk':U
                and buf_c-cash-desk.action = integer('1':U) use-index pi no-error .
            if available buf_c-cash-desk then
            do:
                assign
                    p-date   = buf_c-cash-desk.corr-date
                    p-p-date = buf_c-cash-desk.corr-date
                    .
            end.
            else
            do:
                find first buf_chk-doc no-lock where
                    buf_chk-doc.obj-type = 'маг':U
                    AND buf_chk-doc.obj-code = p-obj-code no-error.
                if not available buf_chk-doc then
                do:
                    assign
                        p-date       = 01/01/1990
                        p-z-count    = 1
                        p-num-recs   = 0
                        p-p-date     = 01/01/1990
                        p-p-z-count  = 1
                        p-p-num-recs = 0
                        .
                end.
                assign
                    p-date       = buf_chk-doc.chk-date - 1
                    p-z-count    = (if buf_chk-doc.z-number = ? then 1 else  buf_chk-doc.z-number)
                    p-num-recs   = 0
                    p-p-date     = buf_chk-doc.chk-date - 1
                    p-p-z-count  = (if buf_chk-doc.z-number = ? then 1 else  buf_chk-doc.z-number)
                    p-p-num-recs = 0
                    .
            end.
        end.
        else
        do:
            assign
                p-date       = date( integer(entry(2, entry(1, v-character, chr(32)), '-':U))
                      ,integer(entry(3, entry(1, v-character, chr(32)), '-':U))
                      ,integer(entry(1, entry(1, v-character, chr(32)), '-':U))
                      )
                p-z-count    = integer(entry(2, v-character, chr(32) ))
                p-z-count    = (if p-z-count = ? then 0 else p-z-count)
                p-num-recs   = integer(entry(3, v-character, chr(32) ))
                p-num-recs   = (if p-num-recs = ? then 0 else p-num-recs)
                p-p-date     = date( integer(entry(2, entry(4, v-character, chr(32)), '-':U))
                      ,integer(entry(3, entry(4, v-character, chr(32)), '-':U))
                      ,integer(entry(1, entry(4, v-character, chr(32)), '-':U))
                      )
                p-p-z-count  = integer(entry(5, v-character, chr(32) ))
                p-p-z-count  = (if p-z-count = ? then 0 else p-z-count)
                p-p-num-recs = integer(entry(6, v-character, chr(32) ))
                p-p-num-recs = (if p-p-num-recs = ? then 0 else p-p-num-recs)
        no-error .
            if error-status:error then return error .
        end.
    end.
end procedure.
define variable vss-include-info3 as character format "x(65)" no-undo initial "@(#)$Workfile$ $Revision$".
define variable path as char no-undo.
define variable atr as char no-undo.
define variable file as char no-undo.
define variable adr as char no-undo.
def stream DirStream .
define variable in_ as char no-undo.
define variable spl as char no-undo.
define variable sav as char no-undo.
define variable out as char no-undo.
define variable out2 as character no-undo .
define variable v-remote as char no-undo.
define variable v-dir-remote as character no-undo .
define variable v-dir-remote-tmp as character no-undo .
define variable yestr as character no-undo .
define variable kass-list as char no-undo.
define variable cycle as logical no-undo.
def buffer for-cash-desk for ub.cash-desk.
define variable jj as int no-undo.
define variable v-lock-global as logical no-undo.
def frame a
path format "x(30)"
with view-as dialog-box side-labels
size 50 by 4.17 three-d title "Обработка файла ...".
define variable vss-include-info4 as character format "X(65)" no-undo
initial "@(#)$Workfile$ $Revision$".
define variable v-bgelib-bgefmt        as character         no-undo.
define variable v-bgelib-bgeflold      as character         no-undo.
define stream stmXMLOut.
define stream stmXMLLog.
define variable vss-include-info5 as character format "x(65)" no-undo initial "@(#)$Workfile$ $Revision$".
procedure cur-time :
   define output parameter p-today as date      no-undo .
   define output parameter p-time  as integer   no-undo .
  do
  on error undo, return error
  :
    define variable v-date1 as date      no-undo .
    define variable v-date2 as date      no-undo .
    define variable v-time  as integer   no-undo .
    assign
      v-date1 = today
      v-time  = time
      v-date2 = today
    .
    if v-date1 <> v-date2
    then do:
      assign
        v-date1 = today
        v-time  = v-time
      .
    end.
    assign
      p-today = v-date1
      p-time  = v-time
    .
  end.
end.
function cur-time-date returns character
:
  return string(today, '99/99/9999':U) .
end.
function cur-time-mjd returns decimal
:
  define variable v-date as date      no-undo .
  define variable v-time as integer   no-undo .
  run cur-time in this-procedure
    (output v-date
    ,output v-time
    ) .
  return integer(v-date) - 2400002 + (v-time / 86400) .
end.
function cur-time-get-ending-index returns integer
(input p-number as integer
)
:
  if p-number < 0
  or p-number = ?
  then do:
    return 1 .
  end.
  define variable v-rest as integer   no-undo .
  assign
    p-number = p-number modulo 100
  .
  if p-number < 20
  then do:
    assign
      v-rest = p-number
    .
  end.
  else do:
    assign
      v-rest = p-number modulo 10
    .
  end.
  case v-rest :
    when 1
    then do:
      return 2 .
    end.
    when 2 or
    when 3 or
    when 4
    then do:
      return 3 .
    end.
    otherwise do:
      return 1 .
    end.
  end case .
end.
procedure cur-time-mjd-to-date :
   define input  parameter i-mjd-diff as decimal no-undo.
   define output parameter o-Date     as date    no-undo.
   define output parameter o-Time     as integer no-undo.
   define variable v-day-number as integer   no-undo .
   if    i-mjd-diff < 0
      or i-mjd-diff = ?
   then do:
      return "?" .
   end.
   assign
      v-day-number = truncate(i-mjd-diff,0).
      o-Date = date(v-day-number + 2400002).
      o-Time = truncate((i-mjd-diff - v-day-number) * 86400, 0)
  .
end.
function cur-time-mjd-to-string returns character
(input p-mjd-diff as decimal
)
:
  define variable v-day-number as integer   no-undo .
  define variable v-seconds    as integer   no-undo .
  define variable v-hour       as integer   no-undo .
  define variable v-min        as integer   no-undo .
  define variable v-day-name    as character no-undo extent 3 initial [   "дней",    "день",     "дня" ] .
  define variable v-hour-name   as character no-undo extent 3 initial [  "часов",     "час",    "часа" ] .
  define variable v-min-name    as character no-undo extent 3 initial [  "минут",  "минута",  "минуты" ] .
  define variable v-second-name as character no-undo extent 3 initial [ "секунд", "секунда", "секунды" ] .
  if p-mjd-diff < 0
  or p-mjd-diff = ?
  then do:
    return "?" .
  end.
  assign
    v-day-number = integer(truncate(p-mjd-diff,0))
    v-seconds    = truncate((p-mjd-diff - v-day-number) * 86400, 0)
  .
  if v-seconds > 86400
  then do:
    assign
      v-seconds = 86400 - 1
    .
  end.
  if v-seconds < 0
  then do:
    assign
      v-seconds = 0
    .
  end.
  assign
    v-hour = truncate(v-seconds / 3600, 0)
  .
  assign
    v-seconds = v-seconds modulo 3600
  .
  assign
    v-min = truncate(v-seconds / 60, 0)
  .
  assign
    v-seconds = v-seconds modulo 60
  .
  return
      (if v-day-number <> 0
        then string(v-day-number) + " " + v-day-name[cur-time-get-ending-index(v-day-number)] + " "
        else ""
      )
    + (if v-day-number <> 0 or v-hour <> 0
        then string(v-hour) + " " + v-hour-name[cur-time-get-ending-index(v-hour)] + " "
        else ""
      )
    + (if v-day-number <> 0 or v-hour <> 0 or v-min <> 0
        then string(v-min) + " " + v-min-name[cur-time-get-ending-index(v-min)] + " "
        else ""
      )
    + string(v-seconds) + " " + v-second-name[cur-time-get-ending-index(v-seconds)]
    .
end.
function cur-time-string returns character
:
  define variable v-date as date      no-undo .
  define variable v-time as integer   no-undo .
  run cur-time in this-procedure
    (output v-date
    ,output v-time
    ) .
  return string(v-date, '99/99/9999':U) + ' ':u + string(v-time, 'HH:MM':U) .
end.
function cur-time-string-sec returns character
:
  define variable v-date as date      no-undo .
  define variable v-time as integer   no-undo .
  run cur-time in this-procedure
    (output v-date
    ,output v-time
    ) .
  return string(v-date, '99/99/9999':U) + ' ':u + string(v-time, 'HH:MM:SS':U) .
end.
function cur-time-custom  returns character
(input p-prefix as character
,input p-date-format as character
,input p-delimiter as character
,input p-time-format as character
,input p-suffix as character
)
:
  define variable v-date as date      no-undo .
  define variable v-time as integer   no-undo .
  run cur-time in this-procedure
    (output v-date
    ,output v-time
    ) .
  return
    p-prefix
    + string(v-date, p-date-format)
    + p-delimiter
    + string(v-time, p-time-format)
    + p-suffix
    .
end.
function cur-time-print  returns character
:
  define variable v-date as date      no-undo .
  define variable v-time as integer   no-undo .
  run cur-time in this-procedure
    (output v-date
    ,output v-time
    ) .
  return "Дата печати : " + string(v-date, '99.99.9999':U) + ' , ':U + string(v-time, 'HH:MM':U) .
end.
function cur-time-datetime returns datetime
:
  define variable v-char as character no-undo .
  define variable v-datetime as datetime no-undo .
  v-char = cur-time-string().
  v-datetime = datetime(v-char).
  return  v-datetime.
end.
function cur-time-string-msec returns character
:
  define variable v-date as datetime  no-undo .
  v-date = now.
  return string(v-date) .
end.
define variable vss-include-info6 as character format "X(65)" no-undo
initial "@(#)$Workfile$ $Revision$".
procedure xmlchar-test :
define input parameter p-in-string          as character        no-undo.
define output parameter p-out-string-enc    as character        no-undo.
define output parameter p-out-string-dec    as character        no-undo.
do
on error undo, return error
:
       run xmlchar-encode in this-procedure
    (
          input p-in-string
        , output p-out-string-enc
    ).
       run xmlchar-decode in this-procedure
    (
          input p-out-string-enc
        , output p-out-string-dec
    ).
end.
end .
procedure xmlchar-encode :
define input parameter p-in-string      as character        no-undo.
define output parameter p-out-string    as character        no-undo.
    define variable v-position      as integer      no-undo.
    define variable v-current-char  as character    no-undo.
do
on error undo, return error
:
    assign
        p-out-string = "":U
    .
    case p-in-string
    :
        when ?
        then do:
            assign
                p-out-string = "?":U
            .
        end.
        when "?":U
        then do:
            assign
                p-out-string = "&#63;":U
            .
        end.
        otherwise do:
            do v-position = 1 to length( p-in-string )
            :
                assign
                    v-current-char = substring( p-in-string, v-position, 1 )
                .
                case v-current-char
                :
                    when "&":U
                    then do:
                        assign
                            p-out-string = p-out-string + "&amp;":U
                        .
                    end.
                    when ">":U
                    then do:
                        assign
                            p-out-string = p-out-string + "&gt;":U
                        .
                    end.
                    when "<":U
                    then do:
                        assign
                            p-out-string = p-out-string + "&lt;":U
                        .
                    end.
                    when "'":U
                    then do:
                        assign
                            p-out-string = p-out-string + "&apos;":U
                        .
                    end.
                    when '"':U
                    then do:
                        assign
                            p-out-string = p-out-string + "&quot;":U
                        .
                    end.
                    when chr(1)
                    then do:
                        assign
                            p-out-string = p-out-string + "":U
                        .
                    end.
                    when chr(2)
                    then do:
                        assign
                            p-out-string = p-out-string + "":U
                        .
                    end.
                    when chr(3)
                    then do:
                        assign
                            p-out-string = p-out-string + "":U
                        .
                    end.
                    when chr(4)
                    then do:
                        assign
                            p-out-string = p-out-string + "":U
                        .
                    end.
                    when chr(5)
                    then do:
                        assign
                            p-out-string = p-out-string + "":U
                        .
                    end.
                    when chr(6)
                    then do:
                        assign
                            p-out-string = p-out-string + "":U
                        .
                    end.
                    when chr(7)
                    then do:
                        assign
                            p-out-string = p-out-string + "":U
                        .
                    end.
                    when chr(8)
                    then do:
                        assign
                            p-out-string = p-out-string + "":U
                        .
                    end.
                    when chr(9)
                    then do:
                        assign
                            p-out-string = p-out-string + "":U
                        .
                    end.
                    when chr(29)
                    then do:
                        assign
                            p-out-string = p-out-string + "":U
                        .
                    end.
                    when chr(10)
                    then do:
                        assign
                            p-out-string = p-out-string + "&#10;":U
                        .
                    end.
                    when chr(13)
                    then do:
                        assign
                            p-out-string = p-out-string + "&#13;":U
                        .
                    end.
                    otherwise do:
                        assign
                            p-out-string = p-out-string + v-current-char
                        .
                    end.
                end case.
            end.
        end.
    end case.
end.
end .
procedure xmlchar-encode-1c :
define input parameter p-in-string      as character        no-undo.
define output parameter p-out-string    as character        no-undo.
    define variable v-position      as integer      no-undo.
    define variable v-current-char  as character    no-undo.
do
on error undo, return error
:
    assign
        p-out-string = "":U
    .
    case p-in-string
    :
        when ?
        then do:
            assign
                p-out-string = "?":U
            .
        end.
        otherwise do:
            do v-position = 1 to length( p-in-string )
            :
                assign
                    v-current-char = substring( p-in-string, v-position, 1 )
                .
                case v-current-char
                :
                    when chr(1)
                    then do:
                        assign
                            p-out-string = p-out-string + " ":U
                        .
                    end.
                    when chr(2)
                    then do:
                        assign
                            p-out-string = p-out-string + " ":U
                        .
                    end.
                    when chr(3)
                    then do:
                        assign
                            p-out-string = p-out-string + " ":U
                        .
                    end.
                    when chr(4)
                    then do:
                        assign
                            p-out-string = p-out-string + " ":U
                        .
                    end.
                    when chr(5)
                    then do:
                        assign
                            p-out-string = p-out-string + " ":U
                        .
                    end.
                    when chr(6)
                    then do:
                        assign
                            p-out-string = p-out-string + " ":U
                        .
                    end.
                    when chr(7)
                    then do:
                        assign
                            p-out-string = p-out-string + " ":U
                        .
                    end.
                    when chr(8)
                    then do:
                        assign
                            p-out-string = p-out-string + " ":U
                        .
                    end.
                    when chr(9)
                    then do:
                        assign
                            p-out-string = p-out-string + " ":U
                        .
                    end.
                    when chr(29)
                    then do:
                        assign
                            p-out-string = p-out-string + " ":U
                        .
                    end.
                    when chr(10)
                    then do:
                        assign
                            p-out-string = p-out-string + " ":U
                        .
                    end.
                    when chr(13)
                    then do:
                        assign
                            p-out-string = p-out-string + " ":U
                        .
                    end.
                    otherwise do:
                        assign
                            p-out-string = p-out-string + v-current-char
                        .
                    end.
                end case.
            end.
        end.
    end case.
end.
end .
procedure xmlchar-decode :
define input parameter p-in-string      as character        no-undo.
define output parameter p-out-string    as character        no-undo.
    define variable v-position      as integer      no-undo.
    define variable v-last-position as integer      no-undo.
    define variable v-temp-integer  as integer      no-undo.
    define variable v-current-char  as character    no-undo.
    define variable v-next-char     as character    no-undo.
    define variable v-success       as logical      no-undo.
do
on error undo, return error
:
    assign
        p-out-string = "":U
        v-position   = 0
    .
    replace-cycle:
    do while yes
    on error undo, return error
    :
        assign
            v-last-position = index( p-in-string, "&":U, v-position + 1 )
        .
        if v-last-position <= v-position
        then do:
            if v-position = 0
            then do:
                assign
                    p-out-string = p-in-string
                .
            end.
            else do:
                assign
                    p-out-string = p-out-string + substring( p-in-string, v-position + 1 )
                .
            end.
            leave replace-cycle.
        end.
        else do:
            assign
                p-out-string    = p-out-string + substring( p-in-string, v-position + 1, v-last-position - v-position - 1 )
                v-position      = v-last-position
                v-current-char  = substring( p-in-string, v-position + 1, 1 )
            .
            if v-current-char = "#":U
            then do:
                assign
                    v-last-position = index( p-in-string, ";":U, v-position + 2 )
                .
                if v-last-position > 0
                then do:
                    run xmlchar-read-integer in this-procedure
                     (
                          input substring( p-in-string, v-position + 2, v-last-position - v-position - 2 )
                        , output v-temp-integer
                        , output v-success
                    ).
                    if v-success = yes
                    and v-temp-integer >= 1
                    and v-temp-integer <= 255
                    then do:
                        assign
                            p-out-string = p-out-string + chr( v-temp-integer )
                            v-position   = v-last-position + 1
                        .
                    end.
                    else do:
                        assign
                            p-out-string = p-out-string + "&":U
                            v-position   = v-position   + 1
                        .
                    end.
                end.
                else do:
                    assign
                        p-out-string = p-out-string + "&":U
                        v-position   = v-position   + 1
                    .
                end.
            end.
            else do:
                case substring( p-in-string, v-position + 1, 3 )
                :
                    when "lt;":U
                    then do:
                        assign
                            p-out-string = p-out-string + "<":U
                            v-position   = v-position   + 3
                        .
                    end.
                    when "gt;":U
                    then do:
                        assign
                            p-out-string = p-out-string + ">":U
                            v-position   = v-position   + 3
                        .
                    end.
                    otherwise do:
                        if substring( p-in-string, v-position + 1, 4 ) = "amp;":U
                        then do:
                            assign
                                p-out-string = p-out-string + "&":U
                                v-position   = v-position   + 4
                            .
                        end.
                        else do:
                            case substring( p-in-string, v-position + 1, 5 )
                            :
                                when "quot;":U
                                then do:
                                    assign
                                        p-out-string = p-out-string + '"':U
                                        v-position   = v-position   + 5
                                    .
                                end.
                                when "apos;":U
                                then do:
                                    assign
                                        p-out-string = p-out-string + "'":U
                                        v-position   = v-position   + 5
                                    .
                                end.
                                otherwise do:
                                    assign
                                        p-out-string = p-out-string + "&":U
                                    .
                                end.
                            end case.
                        end.
                    end.
                end case.
            end.
        end.
    end.
end.
end .
procedure xmlchar-read-integer :
define input parameter p-input-string      as character        no-undo.
define output parameter p-output-integer   as integer          no-undo.
define output parameter p-success       as logical          no-undo.
do
on error undo, return error
:
    assign
        p-output-integer = integer( p-input-string )
    no-error.
    if error-status :error
    then do:
        assign
            p-success           = no
            p-output-integer    = 0
        .
    end.
    else do:
        assign
            p-success           = yes
        .
    end.
end.
end.
define variable v-bgelib-bgeclall           as logical      no-undo.
define variable v-bgelib-bgedict            as logical      no-undo.
define temp-table temp_ext-doc-type no-undo
    field edt-key               as integer
    field ext-doc-type          as character
    field ext-doc-type-label    as character
    index pi is primary unique
        edt-key
.
define temp-table temp_bgelib_goods no-undo
    field gds-code as integer
    index pi is primary unique
        gds-code
.
define temp-table temp_bgelib_clients no-undo
    field obj-type as character
    field obj-code as integer
    index pi is primary unique
        obj-type
        obj-code
.
define temp-table temp_bgelib_dis-card no-undo
    field d-card as character
    index pi is primary unique
        d-card
.
define temp-table temp_bgelib_trn-doc no-undo
    field doc-code as integer
.
procedure bgelib-tag-open:
do
on error undo, return error
:
define input parameter v-tag-level  as integer      no-undo.
define input parameter v-tag-name   as character    no-undo.
define input parameter v-tag-value  as character    no-undo.
    put stream stmXMLOut unformatted
        chr(10)
        + fill(" ", 4 * v-tag-level)
        + "<" + v-tag-name
        + ( if v-tag-value = "" or v-tag-value = ? then "" else " " )
        + v-tag-value + ">"
    .
end.
end procedure.
procedure bgelib-tag-put:
do
on error undo, return error
:
define input parameter v-tag-level      as integer      no-undo.
define input parameter v-tag-name       as character    no-undo.
define input parameter v-tag-value      as character    no-undo.
define input parameter v-empty-mode     as integer      no-undo.
    v-tag-name = trim(v-tag-name).
    if  v-empty-mode = 1
    or (v-empty-mode = 0 and (v-tag-value <> "" and v-tag-value <> ?) )
    or (v-empty-mode = 2 and (v-tag-value <> "" and v-tag-value <> ? and v-tag-value <> "0"))
    or (v-empty-mode = 3 and (v-tag-value <> "" and v-tag-value <> ? and caps(v-tag-value) <> "no"))
    then do:
        run xmlchar-encode in this-procedure (
              input v-tag-value
            , output v-tag-value
        ).
        put stream stmXMLOut unformatted
            chr(10) + fill(" ", 4 * v-tag-level)
                        + '<' + v-tag-name + '>'
                        + v-tag-value
                        + '</' + v-tag-name + '>'
        .
    end.
end.
end procedure.
procedure bgelib-tag-close:
do
on error undo, return error
:
define input parameter v-tag-level as integer      no-undo.
define input parameter v-tag-name  as character    no-undo.
    put stream stmXMLOut unformatted
        chr(10)
        + fill( " ", 4 * v-tag-level)
        + '</' + v-tag-name + '>'
    .
end.
end procedure.
procedure bgelib-write-log:
do
on error undo, return error
:
define input parameter v-filename   as character    no-undo.
define input parameter v-log-level  as integer      no-undo.
define input parameter v-out-string as character    no-undo.
    output stream stmXMLLog to value( v-filename ) append.
    put stream stmXMLLog unformatted
        chr(10)
    .
    put stream stmXMLLog unformatted
        ( if v-log-level = 0
          or v-out-string = "&DLine"
          or v-out-string = "&Line"
          then ""
          else cur-time-string-sec() + " " )
    .
    put stream stmXMLLog unformatted
        ( if v-out-string = "&Line"
          then fill( "-", 80 )
          else if v-out-string = "&DLine"
               then fill( "=", 80 )
               else v-out-string )
    .
    output stream stmXMLLog close.
end.
end procedure.
procedure bgelib-write-edt:
do
on error undo, return error
:
define input parameter v-editor-handle    as handle       no-undo.
define input parameter v-log-level        as integer      no-undo.
define input parameter v-out-string       as character    no-undo.
    if valid-handle ( v-editor-handle )
    then do:
        v-editor-handle :move-to-eof().
        v-editor-handle :insert-string( ( if v-log-level = 0
                                          or v-out-string = "&DLine"
                                          or v-out-string = "&Line"
                                          then ""
                                          else cur-time-string-sec() + " "
                                      ) ).
        v-editor-handle :insert-string( ( if v-out-string = "&Line"
                                          then fill( "-", 80 )
                                          else if v-out-string = "&DLine" then fill("=", 80)
                                          else fill( " ", v-log-level) + v-out-string
                                      ) ).
        v-editor-handle :insert-string( chr(10) ).
    end.
    process events.
    output to 'bgescn.txt' append.
        put unformatted
            chr(10)
            string( ( if v-log-level = 0
                      or v-out-string = "&DLine"
                      or v-out-string = "&Line"
                      then ""
                      else string( today ) + " " + string( time, "hh:mm:ss" ) + " "
                  ) )
            string( ( if v-out-string = "&Line"
                      then fill( "-", 80 )
                      else if v-out-string = "&DLine"
                           then fill( "=", 80 )
                           else fill( " ", v-log-level ) + v-out-string
                  ) )
        .
    output close.
end.
end procedure.
procedure bgelib-show-cnt:
do
on error undo, return error
:
define input parameter v-fillin-handle     as handle   no-undo.
    if valid-handle( v-fillin-handle )
    then do:
        assign
            v-fillin-handle :visible = true
        .
    end.
end.
end procedure.
procedure bgelib-hide-cnt:
do
on error undo, return error
:
define input parameter v-fillin-handle     as handle   no-undo.
    if valid-handle( v-fillin-handle )
    then do:
        assign v-fillin-handle :visible = false.
    end.
end.
end procedure.
procedure bgelib-write-cnt:
do
on error undo, return error
:
define input parameter v-fillin-handle    as handle       no-undo.
define input parameter v-fillin-string    as character    no-undo.
    if valid-handle( v-fillin-handle )
    then do:
        assign
            v-fillin-handle :SCREEN-value = v-fillin-string
        .
    end.
end.
end procedure.
procedure bgelib-write-header:
do
on error undo, return error
:
define input parameter p-first-file     as logical      no-undo.
define input parameter p-xml-file-name  as character    no-undo.
define input parameter p-list-file-name as character    no-undo.
define input parameter p-file-number    as integer      no-undo.
define input parameter p-have-prev      as logical      no-undo.
define input parameter p-prev-filename  as character    no-undo.
define input parameter p-obj-list       as character    no-undo.
define input parameter p-doc-type-list  as character    no-undo.
define input parameter p-parameter-list as character    no-undo.
    define variable v-counter    as integer        no-undo.
    output stream stmXMLOut to value( p-xml-file-name + "tmp" ) convert target "1251" append.
    put stream stmXMLOut unformatted
        "<?xml version='1.0' encoding='windows-1251'?>"
    .
    run bgelib-tag-open( input 0, input "root"  , input "" ).
    run bgelib-tag-open( input 0, input "header", input "" ).
    run bgelib-tag-put( input 1, input "fileName"       , input p-xml-file-name + "xml":U  , input 0 ).
    run bgelib-tag-put( input 1, input "fileNumber"     , input string( p-file-number     ), input 0 ).
    run bgelib-tag-put( input 1, input "havePrev"       , input string( p-have-prev       ), input 3 ).
    run bgelib-tag-put( input 1, input "prevFileName"   , input p-prev-filename            , input 0 ).
    run bgelib-tag-put( input 1, input "objList"        , input p-obj-list                 , input 0 ).
    run bgelib-tag-put( input 1, input "docTypeList"    , input p-doc-type-list            , input 0 ).
    do v-counter = 1 to integer( entry( 1, p-parameter-list ) )
    :
        run bgelib-tag-put(
              input 1
            , input entry( 2 * v-counter, p-parameter-list )
            , input entry( 2 * v-counter + 1, p-parameter-list )
            , input 0
        ).
    end.
    run bgelib-tag-close( input 0, input "header" ).
    output stream stmXMLOut close.
    output stream stmXMLOut to value( p-list-file-name + "tmp" ) convert target "1251" append.
    if p-first-file = yes
    then do:
        put stream stmXMLOut unformatted
            "<?xml version='1.0' encoding='windows-1251'?>"
        .
        run bgelib-tag-open( input 0, input "export", input "" ).
    end.
    run bgelib-tag-open( input 1, input "file", input "" ).
    run bgelib-tag-put( input 2, input "fileName"       , input p-xml-file-name + "xml":U  , input 0 ).
    run bgelib-tag-put( input 2, input "fileNumber"     , input string( p-file-number     ), input 0 ).
    run bgelib-tag-put( input 2, input "havePrev"       , input string( p-have-prev       ), input 3 ).
    run bgelib-tag-put( input 2, input "prevFileName"   , input p-prev-filename            , input 0 ).
    run bgelib-tag-put( input 2, input "objList"        , input p-obj-list                 , input 0 ).
    run bgelib-tag-put( input 2, input "docTypeList"    , input p-doc-type-list            , input 0 ).
    do v-counter = 1 to integer( entry( 1, p-parameter-list ) )
    :
        run bgelib-tag-put(
              input 2
            , input trim(entry( 2 * v-counter, p-parameter-list ))
            , input trim(entry( 2 * v-counter + 1, p-parameter-list ))
            , input 0
        ).
    end.
    run bgelib-tag-close( input 1, input "file" ).
    output stream stmXMLOut close.
end.
end procedure.
procedure bgelib-write-footer:
do
on error undo, return error
:
define input parameter p-last-file      as logical      no-undo.
define input parameter p-xml-file-name  as character    no-undo.
define input parameter p-list-file-name as character    no-undo.
define input parameter p-have-next      as logical      no-undo.
define input parameter p-next-file-name as character    no-undo.
    define variable v-error-num     as integer           no-undo.
    output stream stmXMLOut to value( p-xml-file-name + "tmp" ) convert target "1251" append.
    if p-have-next = yes
    then do:
        run bgelib-tag-open( input 0, input "footer", "" ).
        run bgelib-tag-put( input 1, input "haveNext"       , string( p-have-next ) , 3 ).
        run bgelib-tag-put( input 1, input "nextFileName"   , p-next-file-name      , 0 ).
        run bgelib-tag-close( input 0, input "footer" ).
    end.
    run bgelib-tag-close( input 0, input "root" ).
    output stream stmXMLOut close.
    run bge/os_copy.p (
          input "M"
        , input p-xml-file-name + "tmp"
        , input p-xml-file-name + "xml"
        , output v-error-num
    ).
    if p-last-file = yes
    then do:
        output stream stmXMLOut to value( p-list-file-name + "tmp" ) convert target "1251" append.
            run bgelib-tag-close( input 0, input "export" ).
        output stream stmXMLOut close.
        run bge/os_copy.p (
              input "M"
            , input p-list-file-name + "tmp"
            , input p-list-file-name + "xml"
            , output v-error-num
        ).
    end.
end.
end procedure.
procedure bgelib-filename :
do
on error undo, return error
:
define input parameter p-prefix             as character    no-undo.
define output parameter p-xml-file-name     as character    no-undo.
define output parameter p-log-file-name     as character    no-undo.
define output parameter p-list-file-name    as character    no-undo.
    define variable v-home-dir  as character    no-undo.
    define variable v-error-num as integer      no-undo.
    get-key-value section "BGE" key "outdir" value v-home-dir.
    if v-home-dir = ?
    then do:
        message
          skip "Не найден параметр ini-файла, определяющий каталог экспорта."
          skip(1)
          skip "Обратитесь к администратору."
        view-as alert-box error.
        undo, return error .
    end.
    run gbl/dir-cre.p (
        input v-home-dir
    ) no-error.
    if error-status :error
    then do:
        message
          skip "Неверно задан каталог экспорта."
          skip(1)
          skip "Обратитесь к администратору."
        view-as alert-box error.
        undo, return error .
    end.
    run bge/genfname.p (
          input v-home-dir
        , input p-prefix
        , input ""
        , input "xml"
        , input "tmp"
        , output p-xml-file-name
    ).
    assign
        p-xml-file-name     = substring( p-xml-file-name, 1, length( p-xml-file-name ) - 3 )
        p-log-file-name     = v-home-dir + chr(92) + "actions.log"
        p-list-file-name    = v-home-dir + chr(92) + "lst":U + substring( p-xml-file-name, length( p-xml-file-name ) - 5, 5 ) + ".":U
    .
end.
end procedure.
procedure bgelib-read-config :
do
on error undo, return error
:
define variable v-par-type as character     no-undo.
  define variable v-param-type      as character  no-undo .
  define variable v-value-character as character  no-undo .
  define variable v-value-date      as date       no-undo .
  define variable v-value-decimal   as decimal    no-undo .
  define variable v-value-integer   as integer    no-undo .
  define variable v-value-logical   as logical    no-undo .
  define variable v-tth             as handle     no-undo .
    assign
        v-bgelib-bgeclall = no
        v-bgelib-bgedict  = no
    .
    run adm/shattri.p ( input "get":U
                      , input  '':u
                      , input  0
                      , input  'bge-export':U
                      , input  'bgeclall':U
                      , output v-value-character
                      , output v-value-date
                      , output v-value-decimal
                      , output v-value-integer
                      , output v-value-logical
                      , output v-param-type
                      , input-output table-handle v-tth
                      ) no-error .
    if error-status :error
    then do:
      assign
        v-bgelib-bgeclall = no
      .
    end.
    else do:
      assign
        v-bgelib-bgeclall = v-value-logical
      .
    end.
    delete object v-tth.
    run adm/shattri.p ( input "get":U
                      , input  '':u
                      , input  0
                      , input  'bge-export':U
                      , input  'bgedict':U
                      , output v-value-character
                      , output v-value-date
                      , output v-value-decimal
                      , output v-value-integer
                      , output v-value-logical
                      , output v-param-type
                      , input-output table-handle v-tth
                      ) no-error .
    if error-status :error
    then do:
      assign
        v-bgelib-bgedict = no
      .
    end.
    else do:
      assign
        v-bgelib-bgedict = v-value-logical
      .
    end.
    delete object v-tth.
    run adm/shattri.p ( input "get":U
                      , input  '':u
                      , input  0
                      , input  'bge-export':U
                      , input  'bgefmt':U
                      , output v-value-character
                      , output v-value-date
                      , output v-value-decimal
                      , output v-value-integer
                      , output v-value-logical
                      , output v-param-type
                      , input-output table-handle v-tth
                      ) no-error .
    if error-status :error
    then do:
      assign
        v-bgelib-bgefmt  = "xml":U
      .
    end.
    else do:
      assign
        v-bgelib-bgefmt  = v-value-character
      .
    end.
    delete object v-tth.
    run adm/shattri.p ( input "get":U
                      , input  '':u
                      , input  0
                      , input  'bge-export':U
                      , input  'bgeflold':U
                      , output v-value-character
                      , output v-value-date
                      , output v-value-decimal
                      , output v-value-integer
                      , output v-value-logical
                      , output v-param-type
                      , input-output table-handle v-tth
                      ) no-error .
    if error-status :error
    then do:
      assign
        v-bgelib-bgeflold  = "old":U
      .
    end.
    else do:
      assign
        v-bgelib-bgeflold  = v-value-character
      .
    end.
    delete object v-tth.
end.
end procedure.
procedure bgelib-check-file-size :
do
on error undo, return error
:
define input parameter p-out-filename   as character    no-undo.
define output parameter p-is-big        as logical      no-undo.
    define variable v-current-position    as integer        no-undo.
    assign
        v-current-position = seek( stmXMLOut )
    .
    if v-current-position / 1024 / 1024  >= 100
    then do:
        assign
            p-is-big = yes
        .
    end.
end.
end procedure.
procedure bgelib-init-ext-doc-type :
    define variable v-counter    as integer      no-undo.
    define buffer buf_temp_ext-doc-type     for temp_ext-doc-type.
do
for buf_temp_ext-doc-type
on error undo, return error
:
    empty temp-table buf_temp_ext-doc-type.
    do v-counter = 1 to num-entries( 'ie,ee,ep,es,re,rs,we,vt,vp,iv,ev,rv,em,wm,im,ot,ap,mp,pc,io,eo':U )
    :
        create buf_temp_ext-doc-type.
        assign
            buf_temp_ext-doc-type.edt-key               = v-counter
            buf_temp_ext-doc-type.ext-doc-type          = entry( v-counter, 'ie,ee,ep,es,re,rs,we,vt,vp,iv,ev,rv,em,wm,im,ot,ap,mp,pc,io,eo':U )
            buf_temp_ext-doc-type.ext-doc-type-label    = entry( v-counter, 'приход внешний,расход внешний,возврат пост.,касса продажа,возврат внешний,касса возврат,списание,инвентаризация,пересортица,приход внутренний,расход внутренний,возврат внутренний,расход  произв.,списан. произв.,приход  произв.,переоценка,коррекция учетных цен,корректировка отрицательных партий,смена типа приобретения,приход внутриобъектный,расход внутриобъектный':U )
        .
    end.
end.
end procedure.
define variable vss-include-info7 as character format "x(65)" no-undo initial "@(#)$Workfile$ $Revision$".
define variable v-xml-file-name     as character            no-undo.
define variable v-xml-file-name-path as character            no-undo.
define variable v-log-file-name     as character            no-undo.
define variable v-locked            as logical              no-undo.
define variable v-log-string        as character            no-undo.
define variable v-oper-num          as integer              no-undo.
define variable v-obj-list          as character            no-undo.
DEF VAR strDummy    AS CHAR view-as editor size 50 by 4 NO-UNDO.
DEF VAR intRep      AS INT NO-UNDO.
define variable hEDT             AS HANDLE NO-UNDO.
define variable hCNT             AS HANDLE NO-UNDO.
procedure xml-cd-write-header:
do
on error undo, return error
:
define input parameter p-xml-file-name       as character    no-undo.
define input parameter p-xml-file-name-path  as character    no-undo.
define input parameter p-doc-name            as character    no-undo.
define input parameter p-version             as character    no-undo.
define input parameter p-obj-list            as character    no-undo.
define input parameter p-correspondent       as character    no-undo .
define input parameter p-write-header        as logical      no-undo .
define variable OS-time as character no-undo .
define variable id as character no-undo .
define buffer buf_db for ub.db.
output stream stmXMLOut to value( p-xml-file-name-path + "xm1":U ) convert target "1251" append.
put stream stmXMLOut unformatted "<?xml version='1.0' encoding='windows-1251'?>".
assign
OS-time =  string( ( today - date( "01/01/1996" ) ) * 24 * 3600 + time, ">>>>>>>>9" )
.
run bgelib-tag-open in this-procedure (
                                     1
                                    ,p-doc-name
                                    ,substitute("type='REQUEST' id='&1' from='&2' to='&3' tstamp='&4'", p-xml-file-name, p-obj-list, p-correspondent, OS-time )
                                      ).
if p-write-header then do:
  run bgelib-tag-open(2, "Header","").
  run bgelib-tag-put( 3, "DocumentName", p-doc-name, 1).
  run bgelib-tag-put( 3, "DateFormat", "DD.MM.YYYY":U, 1).
  run bgelib-tag-put( 3, "DocumentVersion", "1.02":U, 1).
  run bgelib-tag-put( 3, "DocumentVersionDate", "09.09.2004":U, 1).
  run bgelib-tag-put( 3, "ExportDate", string(today, "99.99.9999":U), 1).
  run bgelib-tag-put( 3, "ExportTime", string(time, "hh:mm:ss":U), 1).
  run bgelib-tag-put( 3, "objList",             p-obj-list                    , 1).
  find first buf_db where buf_db.db-num = g#db-num no-lock.
  run bgelib-tag-put( 3, "dbEncKey",            buf_db.db-key-enc, 1).
  run bgelib-tag-close( 2, "Header" ).
end.
output stream stmXMLOut close.
end.
end procedure.
procedure xml-cd-write-footer:
do
on error undo, return error
:
define input parameter p-pos-type      like ub.cash-desk.pos-type no-undo .
define input parameter p-xml-file-name as character    no-undo.
define input parameter p-doc-name      as character    no-undo .
define variable v-error-num     as integer           no-undo.
define variable v-md5-signature as character no-undo .
output stream stmXMLOut to value( p-xml-file-name + "xm1" ) convert target "1251" append.
run bgelib-tag-close( 0, p-doc-name ).
put stream stmXMLOut unformatted skip.
output stream stmXMLOut close.
run bge/os_copy.p ("M", p-xml-file-name + "xm1", p-xml-file-name + "xml", output v-error-num ).
if v-error-num > 0
then do:
   return error.
end.
if opsys = "unix"
then do:
    os-command silent chmod 666 value (p-xml-file-name + "xml") 2>/dev/null.
end.
end.
end procedure.
procedure xml-cd-filename :
do
on error undo, return error
:
define input parameter  p-out               as character no-undo .
define output parameter p-xml-file-name     as character    no-undo.
define output parameter p-xml-file-name-path   as character    no-undo.
define output parameter p-log-file-name     as character    no-undo.
define output parameter p-locked            as logical      no-undo.
define variable v-out as character     no-undo.
define variable loc#log as logical no-undo .
define variable BadFlag as logical no-undo .
define variable fq as integer no-undo .
define variable v-remote as character no-undo .
assign
p-xml-file-name = substring( string( next-value( s-spool, ub), '99999999999999999999'), 13, 8 )
p-xml-file-name-path = p-out + p-xml-file-name + ".":U
p-log-file-name = p-out + "actions.log"
p-locked = ( search ( p-xml-file-name-path + "lk" ) <> ? )
.
end.
end procedure.
FUNCTION Xml-CD-DatetoString returns character(input  p-date as date):
define variable v-date-str as character no-undo .
assign
v-date-str = string(YEAR(p-date), "9999":U) + "-":U +
             string(Month(p-date), "99":U) + "-":U +
             string(DAY(p-date), "99":U).
return v-date-str.
END FUNCTION.
FUNCTION Xml-CD-DateTimetoString returns character (input  p-date as date, p-time as integer):
define variable v-date-str as character no-undo .
assign
v-date-str = string(YEAR(p-date), "9999":U) + "-":U +
             string(Month(p-date), "99":U) + "-":U +
             string(DAY(p-date), "99":U) + chr(32) +
             string(p-time, "HH:MM:SS").
return v-date-str.
END FUNCTION.
function string-to-date returns date ( input p-string  as character):
  define variable v-date as date no-undo .
  assign
  v-date = date(integer(substring(p-string, 4, 2))
                ,integer(substring(p-string, 1, 2))
                ,integer(substring(p-string, 7, 4))
               ) no-error .
  if error-status:error then return ?.
  return v-date.
END FUNCTION.
FUNCTION string-IS0-8601-to-sec returns integer (input p-string-iso-8601 as character ):
define variable v-time as integer no-undo init ?.
define variable v-dop1 as character no-undo .
define variable v-dop2 as character no-undo .
assign
v-dop1 = entry(1, p-string-iso-8601, chr(32) )
v-dop2 = entry(2, p-string-iso-8601, chr(32) )
no-error .
if error-status:error then return ?.
assign
v-time =  integer(entry(1, v-dop2, ";":U)) * 3600 +
          integer(entry(2, v-dop2, ";":U)) * 60 +
          integer(entry(3, v-dop2, ";":U)) no-error .
return v-time.
END FUNCTION.
define variable vss-include-info8 as character format "x(65)" no-undo initial "@(#)$Workfile$ $Revision$".
define variable vss-include-info9 as character format "x(65)" no-undo initial "@(#)$Workfile$ $Revision$".
procedure alienini-getkey :
define input parameter i-filename as char.
define input parameter i-section as char.
define input parameter i-key as char.
define output parameter o-value as char.
define variable EntryPointer as integer no-undo.
define variable mem1 as memptr no-undo.
define variable mem2 as memptr no-undo.
define variable mem1size as integer no-undo.
define variable mem2size as integer no-undo.
define variable ii       as integer    no-undo.
define variable cbReturnSize  as integer    no-undo.
assign
set-size(mem1)  = 4000
mem1size = 4000.
if i-key = "" then EntryPointer = 0.
else do:
  assign
  set-size(mem2) = 128
  mem2size = 128
  EntryPointer = get-pointer-value(mem2)
  put-string(mem2, 1) = i-key.
end.
run getprivateprofilestringA
                              (i-section,
                               EntryPointer,
                               "",
                               get-pointer-value(mem1),
                               input mem1size,
                               i-filename,
                               output cbReturnSize).
do ii = 1 to cbReturnSize:
  o-value = if (get-byte(mem1, ii) = 0 and ii ne cbReturnSize)
               then o-value + ","
               else o-value + chr(get-byte(mem1, ii)).
end.
  set-size(mem1) = 0.
  set-size(mem2) = 0.
end procedure.
procedure alienini-putkey :
define input parameter i-filename as char.
define input parameter i-section as char.
define input parameter i-key as char.
define input parameter i-value as char.
define variable cbReturnSize as integer.
run writeprivateprofilestringA
                               (i-section,
                                i-key,
                                i-value,
                                i-filename,
                                output cbReturnSize ).
end procedure.
PROCEDURE GetPrivateProfileStringA EXTERNAL "kernel32" :
  DEFINE INPUT  PARAMETER lpszSection     AS CHAR.
  DEFINE INPUT  PARAMETER lpszEntry       AS LONG.
  DEFINE INPUT  PARAMETER lpszDefault     AS CHAR.
  DEFINE INPUT  PARAMETER memBuffer       AS LONG.
  DEFINE INPUT  PARAMETER cbReturnBuffer  AS LONG.
  DEFINE INPUT  PARAMETER lpszFilename    AS CHAR.
  DEFINE RETURN PARAMETER cbReturnedChars AS LONG.
END PROCEDURE.
PROCEDURE WritePrivateProfileStringA EXTERNAL "kernel32" :
  DEFINE INPUT  PARAMETER lpszSection  AS CHAR.
  DEFINE INPUT  PARAMETER lpszEntry    AS CHAR.
  DEFINE INPUT  PARAMETER lpszString   AS CHAR.
  DEFINE INPUT  PARAMETER lpszFilename AS CHAR.
  DEFINE RETURN PARAMETER lpszValue    AS LONG.
END PROCEDURE.
define   temp-table temp-tekka-tsk no-undo
field filename      as character
field obj-num       as integer
field obj-name      as character
field num-records   as integer
field max-records   as integer
field min-plu       as integer
field max-plu       as integer
field num-fields    as integer
field task-num      as character
field by-record     as logical
field send-get      as character
field cash-num      as integer
field cash-num-char as character
field port-num      as character
field way           as character
field is-script     as logical
field pswd          as character
field waiting-sek   as integer
field other-info    as character
field order-num     as integer
field secondary     as integer
field shift-fields  as integer
field binary        as logical
field range         as integer
index pi is unique primary
filename
range
index lpi
filename
min-plu
index gpi
filename
max-plu
index iorder
order-num
.
define   temp-table temp-tekka-schema no-undo
field obj-num as integer
field obj-name as character
field field-num as integer
field field-name as character
field num-records as integer
field size_ as integer
field host as character
field progress-type as character
field custom-type as character
field start-pos as integer
field end-pos as integer
field bin-group as character
index pi is unique primary
host obj-num field-num
.
define temp-table temp-tekka-record no-undo
field obj-num as integer
field plu as integer
field body as character
field shift as integer
index pi is unique primary obj-num plu.
FUNCTION tekka-is-closed-shift-journal returns integer ( input p-journal-num as integer ):
define variable v-is-closed-shift-journal as integer no-undo .
assign
v-is-closed-shift-journal = (if lookup( string( p-journal-num), '30,31,32,33':U) > 0 then 1 else 0)
                            +
                            (if lookup( string( p-journal-num),  '43':U) > 0 then 1 else 0)
                            +
                            (if lookup( string( p-journal-num),  '17':U) > 0 then 1 else 0)
.
return v-is-closed-shift-journal.
END FUNCTION.
FUNCTION tekka-is-first-journal returns logical ( input p-journal-num as integer ) :
define variable v-is-first-journal as logical no-undo .
assign
v-is-first-journal = (p-journal-num =  integer(entry(1, '30,31,32,33':U)))
                  or (p-journal-num = integer(entry(1, '26,27,28,29':U)))
                  or (p-journal-num =  integer(entry(1, '17':U)))
                  or (p-journal-num = integer(entry(1, '16':U)))
.
return v-is-first-journal.
END FUNCTION.
FUNCTION tekka-is-petrol-journal returns logical ( input p-journal-num as integer ) :
define variable v-is-petrol-journal as logical no-undo .
assign
v-is-petrol-journal = lookup(string(p-journal-num), '26,27,28,29,30,31,32,33':U) > 0.
return v-is-petrol-journal.
END FUNCTION.
FUNCTION tekka-get-max-journal-record-num returns integer ( input p-journal-num as integer ) :
define variable v-max-record-num as integer no-undo .
assign
v-max-record-num = (if lookup(string(p-journal-num), '26,27,28,29,30,31,32,33':U) > 0
                    then 1489
                    else 2340).
return v-max-record-num.
END FUNCTION.
FUNCTION tekka-get-max-record-num returns integer ( input p-journal-num as integer ) :
define variable v-max-record-num as integer no-undo .
assign
v-max-record-num = (if lookup(string(p-journal-num), '26,27,28,29,30,31,32,33':U) > 0
                    then 1489 * num-entries('30,31,32,33':U)
                    else 2340 * num-entries('17':U)).
return v-max-record-num.
END FUNCTION.
FUNCTION tekka-num-recs returns integer( input p-journal-num as integer
                                        ,input p-rec-no as integer):
define variable v-num-recs as integer no-undo .
if tekka-is-petrol-journal (p-journal-num) then do:
  if tekka-is-closed-shift-journal(p-journal-num) = 1 then do:
    assign
    v-num-recs = (p-journal-num - integer(entry(1, '30,31,32,33':U))) * 1489 + p-rec-no
    .
  end.
  else do:
    assign
    v-num-recs = (p-journal-num - integer(entry(1, '26,27,28,29':U)) ) * 1489 + p-rec-no
    .
  end.
end.
else do:
  if lookup(string(p-journal-num), '16,17':U) > 0 then do:
    if tekka-is-closed-shift-journal(p-journal-num) > 0 then do:
      assign
      v-num-recs = (p-journal-num - integer(entry(1, '17':U))) * 2340 + p-rec-no
      .
    end.
    else do:
      assign
      v-num-recs = (p-journal-num - integer(entry(1, '16':U)) ) * 2340 + p-rec-no
      .
    end.
  end.
  else do:
    if tekka-is-closed-shift-journal(p-journal-num) > 0 then do:
      assign
      v-num-recs = (p-journal-num - integer(entry(1, '43':U))) * 2978 + p-rec-no
      .
    end.
    else do:
      assign
      v-num-recs = (p-journal-num - integer(entry(1, '42':U)) ) * 2978 + p-rec-no
      .
    end.
  end.
end.
return v-num-recs.
END FUNCTION.
FUNCTION tekka-get-obj-num returns integer( input p-num-recs as decimal
                                           ,input p-is-petrol as logical
                                           ,input p-is-current as logical
                                           ,output p-rec-no as decimal
                                           ):
define variable v-obj-num0 as integer no-undo .
define variable v-obj-num as integer no-undo .
define variable v-obj-num2 as integer no-undo .
define variable p-num-recs2 as integer no-undo .
define variable p-rec-no2 as integer no-undo .
if p-is-petrol then do:
  assign
  v-obj-num0 = trunc(p-num-recs / 1489, 0)
  .
  if p-is-current and num-entries('26,27,28,29':U) >= v-obj-num0 + 1
  then
  assign
  v-obj-num = integer(entry(v-obj-num0 + 1, '26,27,28,29':U))
  p-rec-no = p-num-recs modulo 1489
  .
  if not p-is-current and num-entries('30,31,32,33':U) >= v-obj-num0 + 1
  then
  assign
  v-obj-num = integer(entry(v-obj-num0 + 1, '30,31,32,33':U))
  p-rec-no = p-num-recs modulo 1489
  .
end.
else do:
  assign
  p-num-recs2 = (p-num-recs - trunc(p-num-recs, 0)) * 10000
  p-num-recs = trunc(p-num-recs, 0)
  v-obj-num0 = trunc(p-num-recs / 2340, 0)
  v-obj-num2 = trunc(p-num-recs2 / 2978, 0)
  .
  if p-is-current and num-entries('16':U) >= v-obj-num0 + 1
  then
  assign
  v-obj-num = integer(entry(v-obj-num0 + 1, '16':U))
  p-rec-no = p-num-recs modulo 2340
  .
  if not p-is-current and num-entries('17':U) >= v-obj-num0 + 1
  then
  assign
  v-obj-num = integer(entry(v-obj-num0 + 1, '17':U))
  p-rec-no = p-num-recs modulo 2340
  .
  if p-is-current and num-entries('42':U) >= v-obj-num2 + 1
  then
  assign
  v-obj-num2 = integer(entry(v-obj-num2 + 1, '42':U))
  p-rec-no2 = p-num-recs2 modulo 2978
  .
  if not p-is-current and num-entries('43':U) >= v-obj-num2 + 1
  then
  assign
  v-obj-num2 = integer(entry(v-obj-num2 + 1, '43':U))
  p-rec-no2 = p-num-recs2 modulo 2978
  .
  assign
  p-rec-no = p-rec-no + p-rec-no2 / 10000
  .
end.
if v-obj-num = 0 then v-obj-num = 100.
return v-obj-num.
END FUNCTION.
FUNCTION tekka-get-next-obj-num returns integer ( input p-obj-num as integer, input p-is-ptrl as logical):
if lookup (string(p-obj-num), '30,31,32,33':U) > 0 then return integer(entry(1, '17':U)).
if lookup (string(p-obj-num), '17':U) > 0 then do:
   if p-is-ptrl then
   return integer(entry(1, '26,27,28,29':U)).
   if not p-is-ptrl then
   return integer(entry(1, '16':U)).
end.
if lookup (string(p-obj-num), '26,27,28,29':U) > 0 then return integer(entry(1, '16':U)).
if lookup (string(p-obj-num), '16':U) > 0 then return 100.
return 0.
END FUNCTION.
FUNCTION tekka-get-next-current-obj-num returns integer ( input p-obj-num as integer, input p-is-ptrl as logical ):
if lookup (string(p-obj-num), '30,31,32,33':U) > 0 then return integer(entry(1, '26,27,28,29':U)).
if lookup (string(p-obj-num), '17':U) > 0 then do:
  if p-is-ptrl then
  return integer(entry(1, '26,27,28,29':U)).
  if not p-is-ptrl then
  return integer(entry(1, '16':U)).
end.
if lookup (string(p-obj-num), '26,27,28,29':U) > 0 then return integer(entry(1, '16':U)).
if lookup (string(p-obj-num), '16':U) > 0 then return 100.
return 0.
END FUNCTION.
PROCEDURE maria-put:
define parameter buffer buf_cash-desk for ub.cash-desk.
define input parameter p-out    as character no-undo .
define input parameter p-fname as character no-undo .
define input parameter p-by-record as logical no-undo .
define input parameter p-shift-fields as integer no-undo .
define input parameter p-binary as logical no-undo .
define input parameter p-obj-num as integer no-undo .
define input parameter p-max-records as integer no-undo .
define input parameter p-plu as integer no-undo .
define input parameter p-value as character no-undo .
define variable v-file-name as character no-undo .
define variable v-create as logical no-undo .
define buffer buf_temp-tekka-tsk for temp-tekka-tsk.
v-file-name =  p-out + p-fname + '.' + string(p-obj-num,  '999') .
output stream Dirstream
to value(v-file-name) append .
Put  stream Dirstream unformatted
p-plu
chr(3)
p-value
skip.
output stream Dirstream
close.
if not p-by-record then do:
  find first buf_temp-tekka-tsk where
            buf_temp-tekka-tsk.filename  = v-file-name no-error .
  if not available buf_temp-tekka-tsk then do:
    v-create = yes.
  end.
end.
else do:
  find first buf_temp-tekka-tsk where
            buf_temp-tekka-tsk.filename  = v-file-name
        and buf_temp-tekka-tsk.max-plu = (p-plu - 1) use-index gpi no-error .
  if not available buf_temp-tekka-tsk
  then do:
    find first buf_temp-tekka-tsk where
              buf_temp-tekka-tsk.filename  = v-file-name
          and buf_temp-tekka-tsk.min-plu = (p-plu + 1) use-index lpi no-error .
    if not available buf_temp-tekka-tsk
    then do:
      v-create = yes.
    end.
  end.
end.
if v-create then do:
  create buf_temp-tekka-tsk.
  assign
  buf_temp-tekka-tsk.filename = v-file-name
  buf_temp-tekka-tsk.range    = p-plu
  buf_temp-tekka-tsk.obj-num = p-obj-num
  buf_temp-tekka-tsk.obj-name = '':U
  buf_temp-tekka-tsk.num-records = 0
  buf_temp-tekka-tsk.max-records = p-max-records
  buf_temp-tekka-tsk.num-fields = num-entries(p-value, chr(4) )
  buf_temp-tekka-tsk.task-num = p-fname
  buf_temp-tekka-tsk.by-record = p-by-record
  buf_temp-tekka-tsk.shift-fields = p-shift-fields
  buf_temp-tekka-tsk.binary = p-binary
  buf_temp-tekka-tsk.send-get = 'send'
  buf_temp-tekka-tsk.cash-num = BUF_CASH-DESK.cash-num
  buf_temp-tekka-tsk.cash-num-char = entry(3, BUF_CASH-DESK.addr-path, chr(4))
  buf_temp-tekka-tsk.port-num = entry(2, BUF_CASH-DESK.addr-path, chr(4))
  buf_temp-tekka-tsk.way = if entry(1, BUF_CASH-DESK.addr-path, chr(4)) = 'remote'
                        then entry(2, entry(2, BUF_CASH-DESK.addr-path, chr(4)), '+')
                        else (if entry(1, BUF_CASH-DESK.addr-path, chr(4)) = 'shared'
                              then 'local'
                              else entry(1, BUF_CASH-DESK.addr-path, chr(4)))
  buf_temp-tekka-tsk.is-script = (entry(1, BUF_CASH-DESK.addr-path, chr(4)) = 'shared')
  buf_temp-tekka-tsk.pswd = entry(4, BUF_CASH-DESK.addr-path, chr(4))
  buf_temp-tekka-tsk.waiting-sek = 30
  buf_temp-tekka-tsk.min-plu     = p-plu
  buf_temp-tekka-tsk.max-plu     = p-plu
  .
end.
assign
buf_temp-tekka-tsk.num-records = buf_temp-tekka-tsk.num-records + 1
buf_temp-tekka-tsk.min-plu     = minimum(buf_temp-tekka-tsk.min-plu, p-plu)
buf_temp-tekka-tsk.max-plu     = maximum(buf_temp-tekka-tsk.max-plu, p-plu)
.
END PROCEDURE.
PROCEDURE maria-get:
define parameter buffer buf_cash-desk for ub.cash-desk.
define input parameter p-out    as character no-undo .
define input parameter p-fname as character no-undo .
define input parameter p-by-record as logical no-undo .
define input parameter p-obj-num as integer no-undo .
define input parameter p-num-fields as integer no-undo .
define input parameter p-max-records as integer no-undo .
define input parameter p-min-plu as integer no-undo .
define input parameter p-max-plu as integer no-undo .
define input parameter p-other as character no-undo .
define input parameter p-order-num as integer no-undo .
define variable v-file-name as character no-undo .
define variable v-secondary-obj-num as character no-undo .
define buffer buf_temp-tekka-tsk for temp-tekka-tsk.
if p-by-record then do:
  v-file-name =  p-out + p-fname + '-' + string(buf_cash-desk.cash-num) + '.' + string(p-obj-num,  '999') .
end.
else do:
  v-file-name =  p-out + p-fname + '-' + string(buf_cash-desk.cash-num) + '_html.' + string(p-obj-num,  '999').
end.
find first buf_temp-tekka-tsk where
          buf_temp-tekka-tsk.filename  = v-file-name no-error .
if not available buf_temp-tekka-tsk then do:
  create buf_temp-tekka-tsk.
  assign
  buf_temp-tekka-tsk.filename = v-file-name
  buf_temp-tekka-tsk.obj-num = p-obj-num
  buf_temp-tekka-tsk.obj-name = '':U
  buf_temp-tekka-tsk.max-records = p-max-records
  buf_temp-tekka-tsk.num-fields = p-num-fields
  buf_temp-tekka-tsk.task-num = p-fname
  buf_temp-tekka-tsk.by-record = p-by-record
  buf_temp-tekka-tsk.send-get = 'get'
  buf_temp-tekka-tsk.cash-num = BUF_CASH-DESK.cash-num
  buf_temp-tekka-tsk.cash-num-char = entry(3, BUF_CASH-DESK.addr-path, chr(4))
  buf_temp-tekka-tsk.port-num = entry(2, BUF_CASH-DESK.addr-path, chr(4))
  buf_temp-tekka-tsk.way = if entry(1, BUF_CASH-DESK.addr-path, chr(4)) = 'remote'
                          then entry(2, entry(2, BUF_CASH-DESK.addr-path, chr(4)), '+')
                          else (if entry(1, BUF_CASH-DESK.addr-path, chr(4)) = 'shared'
                                then 'local'
                                else entry(1, BUF_CASH-DESK.addr-path, chr(4)))
  buf_temp-tekka-tsk.is-script = (entry(1, BUF_CASH-DESK.addr-path, chr(4)) = 'shared')
  buf_temp-tekka-tsk.pswd = entry(4, BUF_CASH-DESK.addr-path, chr(4))
  buf_temp-tekka-tsk.waiting-sek = 30
  buf_temp-tekka-tsk.min-plu     = p-min-plu
  buf_temp-tekka-tsk.max-plu     = p-max-plu
  buf_temp-tekka-tsk.num-records = (if p-min-plu <> ?
                                    and p-max-plu <> ?
                                    then p-max-plu - p-min-plu + 1
                                    else 0)
  buf_temp-tekka-tsk.other-info = p-other
  buf_temp-tekka-tsk.order-num = p-order-num
  .
  if index('16-42,17-43,':U, string(buf_temp-tekka-tsk.obj-num) + '-') > 0 then do:
    assign
    v-secondary-obj-num =  substring('16-42,17-43,':U, index('16-42,17-43,':U, string(buf_temp-tekka-tsk.obj-num) + '-'))
    v-secondary-obj-num = entry(2, v-secondary-obj-num, '-':U)
    v-secondary-obj-num = entry(1, v-secondary-obj-num)
    no-error
    .
    buf_temp-tekka-tsk.secondary = integer(v-secondary-obj-num).
  end.
end.
END PROCEDURE.
PROCEDURE maria-task:
define parameter buffer buf_cash-desk for ub.cash-desk.
define input parameter p-fname as character no-undo .
define input parameter p-obj-num-list as character no-undo .
define input parameter p-parameters as character no-undo .
define buffer buf_temp-tekka-tsk for temp-tekka-tsk.
find first buf_temp-tekka-tsk where
          buf_temp-tekka-tsk.task-num  = p-fname no-error .
if not available buf_temp-tekka-tsk then do:
  create buf_temp-tekka-tsk.
  assign
  buf_temp-tekka-tsk.filename = ''
  buf_temp-tekka-tsk.range = 1
  buf_temp-tekka-tsk.obj-num = 0
  buf_temp-tekka-tsk.obj-name = p-obj-num-list
  buf_temp-tekka-tsk.task-num = p-fname
  buf_temp-tekka-tsk.by-record = no
  buf_temp-tekka-tsk.send-get = 'task'
  buf_temp-tekka-tsk.cash-num = BUF_CASH-DESK.cash-num
  buf_temp-tekka-tsk.cash-num-char = entry(3, BUF_CASH-DESK.addr-path, chr(4))
  buf_temp-tekka-tsk.port-num = entry(2, BUF_CASH-DESK.addr-path, chr(4))
  buf_temp-tekka-tsk.way = if entry(1, BUF_CASH-DESK.addr-path, chr(4)) = 'remote'
                          then entry(2, entry(2, BUF_CASH-DESK.addr-path, chr(4)), '+')
                          else (if entry(1, BUF_CASH-DESK.addr-path, chr(4)) = 'shared'
                                then 'local'
                                else entry(1, BUF_CASH-DESK.addr-path, chr(4)))
  buf_temp-tekka-tsk.is-script = (entry(1, BUF_CASH-DESK.addr-path, chr(4)) = 'shared')
  buf_temp-tekka-tsk.pswd = entry(4, BUF_CASH-DESK.addr-path, chr(4))
  buf_temp-tekka-tsk.waiting-sek = 30
  buf_temp-tekka-tsk.other-info = p-parameters
  buf_temp-tekka-tsk.order-num = 0
  .
end.
END PROCEDURE.
procedure tekkatsk-verify-schema :
define input parameter p-obj-list as character no-undo .
define input parameter p-dir-path as character no-undo .
define variable v-obj-num as integer no-undo .
define variable v-obj-name as character no-undo .
define variable v-num-records as integer no-undo .
define variable v-size_ as integer no-undo .
define variable v-value as character no-undo .
define variable ii as integer no-undo .
define variable jj as integer no-undo .
define variable ii-ibs as integer no-undo .
define variable ii-tekka as integer no-undo .
define variable v-result as character no-undo .
define buffer buf_temp-tekka-schema for temp-tekka-schema.
define buffer buf2_temp-tekka-schema for temp-tekka-schema.
  do
  on error undo, return error
  :
     for each buf_temp-tekka-schema:
       delete buf_temp-tekka-schema.
     end.
     input from value('tekkasch.d').
     repeat :
       create buf_temp-tekka-schema.
       import buf_temp-tekka-schema.
       assign
       buf_temp-tekka-schema.host = 'IBS'
       ii = ii + 1.
       .
     end.
     input close.
     ii-ibs = ii.
      _ii:
      do ii = 1 to 256:
        if p-obj-list = "ALL"
        or lookup(string(ii), p-obj-list) > 0 then do:
          assign
          v-obj-num = 0
          v-obj-name = ''
          v-num-records = 0
          v-size_ = 0
          .
          run alienini-getkey in this-procedure (
                                                   input (trim(p-dir-path, chr(92)) + chr(92) + 'datastru.ini')
                                                  ,input ('obj' + string(ii, '999'))
                                                  ,input 'oname'
                                                  ,output v-value) no-error .
          if v-value = ? then next _ii.
          assign
          v-obj-num = ii
          v-obj-name = v-value
          .
          run alienini-getkey in this-procedure (
                                                   input (trim(p-dir-path, chr(92)) + chr(92) + 'datastru.ini')
                                                  ,input ('obj' + string(ii, '999'))
                                                  ,input 'size'
                                                  ,output v-value) no-error .
          assign
          v-num-records = integer(v-value) no-error  .
          if error-status:error
          or v-num-records = 0 then next _ii.
          run alienini-getkey in this-procedure (
                                                   input  (trim(p-dir-path, chr(92)) + chr(92) + 'datastru.ini')
                                                  ,input 'obj' + string(ii, '999')
                                                  ,input 'f000'
                                                  ,output v-value) no-error .
          assign
          v-size_ = integer(v-value) no-error  .
          if error-status:error
          or v-size_ = 0 then next _ii.
          _jj:
          do jj = 1 to 256:
            run alienini-getkey in this-procedure (
                                                     input (trim(p-dir-path, chr(92)) + chr(92) + 'datastru.ini')
                                                    ,input 'obj' + string(ii, '999')
                                                    ,input 'f' + string(jj, '999')
                                                    ,output v-value) no-error .
            if v-value = ? then next _ii.
            create buf_temp-tekka-schema.
            assign
            buf_temp-tekka-schema.host = 'tekka'
            buf_temp-tekka-schema.obj-num = v-obj-num
            buf_temp-tekka-schema.obj-name = v-obj-name
            buf_temp-tekka-schema.num-records = v-num-records
            buf_temp-tekka-schema.size_ = v-size_
            buf_temp-tekka-schema.field-num = jj
            buf_temp-tekka-schema.custom-type = entry(1, entry(2, v-value, '#'), ':')
            buf_temp-tekka-schema.bin-group = (if num-entries(entry(2, v-value, '#'), ':') > 1
                                               then entry(2, entry(2, v-value, '#'), ':')
                                               else '':U)
            buf_temp-tekka-schema.start-pos = integer(entry(1, entry(1, v-value, '#'), '-'))
            buf_temp-tekka-schema.end-pos = integer(entry(2, entry(1, v-value, '#'), '-'))
            buf_temp-tekka-schema.progress-type = entry( LOOKUP(buf_temp-tekka-schema.custom-type, 'Sx,B,BF,BN,UI,UL,FL,SL,VL':U)
                                                        , 'C,I,I,I,D,D,D,D,D':U)
            no-error
            .
            if error-status:error then do:
              delete buf_temp-tekka-schema.
              next _jj.
            end.
            run alienini-getkey in this-procedure (
                                                    input (trim(p-dir-path, chr(92)) + chr(92) + 'datastru.ini')
                                                    ,input 'obj' + string(ii, '999') + 'name'
                                                    ,input 'n' + string(jj, '999')
                                                    ,output v-value) no-error .
            if v-value <> ? then
            buf_temp-tekka-schema.field-name = v-value.
          end.
        end.
      end.
      ii-tekka = ii - 1.
     if p-obj-list <> 'ALL' then do:
      if ii-tekka <> ii-ibs then do:
        return error substitute("Несовпадание структур данных для ТЭККА:&1по данным IBS &1 объектов&1по даным OLE-сервера &2"
                                , ii-ibs
                                , ii-tekka).
      end.
     end.
     for each buf_temp-tekka-schema where
            buf_temp-tekka-schema.host = 'tekka':
       find first buf2_temp-tekka-schema where
                 buf2_temp-tekka-schema.obj-num = buf_temp-tekka-schema.obj-num
             AND buf2_temp-tekka-schema.host = 'ibs'
             AND buf2_temp-tekka-schema.field-num = buf_temp-tekka-schema.field-num no-error .
       if not available buf2_temp-tekka-schema then do:
        return error substitute("Несовпадание структур данных для ТЭККА:&1по данным IBS нет поля &1 для объекта &2"
                                , buf_temp-tekka-schema.field-num
                                , buf_temp-tekka-schema.obj-num).
       end.
       buffer-compare buf_temp-tekka-schema
       to buf2_temp-tekka-schema
       save result in v-result.
       if v-result <> '':U then do:
        return error substitute("Несовпадание структур данных для ТЭККА:&1по данным IBS для поля &1 объекта &2"
                                , buf_temp-tekka-schema.field-num
                                , buf_temp-tekka-schema.obj-num).
       end.
     end.
  end.
end procedure.
FUNCTION set-Sx returns character (input p-string as character):
return p-string.
END FUNCTION.
FUNCTION get-Sx returns character (input p-string  as character):
return p-string.
END FUNCTION.
FUNCTION set-B returns character (input p-string  as character):
return chr(integer(p-string)).
END FUNCTION.
FUNCTION get-B returns character (input p-string  as character):
return string(asc(p-string)).
END FUNCTION.
FUNCTION set-BF returns character (input p-string  as character):
define variable v-dopi as integer no-undo .
define variable ii as integer no-undo .
do ii = 1 to 8:
  put-bits(v-dopi, ii, 1) = integer(substring(p-string, 8 - ii + 1, 1)).
end.
return chr(v-dopi).
END FUNCTION.
FUNCTION get-BF returns character (input p-string  as character):
define variable v-dopi as integer no-undo .
define variable v-dops as character no-undo .
define variable ii as integer no-undo .
v-dopi = asc(p-string).
do ii = 8 to 1 BY -1:
  v-dops = v-dops + string(get-bits(v-dopi, ii, 1) ).
end.
return v-dops.
END FUNCTION.
FUNCTION set-BN returns character (input p-string  as character
                                  ,input p-bin-group as character):
define variable v-dopi as integer no-undo .
define variable ii as integer no-undo .
define variable jj as integer no-undo .
define variable v-grp-nums as integer no-undo .
define variable v-dopi2 as integer no-undo .
v-grp-nums = num-entries(p-bin-group).
do jj = 0 to v-grp-nums - 1:
  v-dopi2 = integer(substring(p-string, jj + 1, 3)).
  do ii = 1 to 8:
    put-bits(v-dopi, ii, 1) = integer(substring(p-string, 8 - ii + 1, 1)).
  end.
end.
return chr(v-dopi).
END FUNCTION.
FUNCTION get-BN returns character (input p-string  as character
                                  ,input p-bin-group as character):
define variable v-dopi as integer no-undo .
define variable v-dops as character no-undo .
define variable v-grp-nums as integer no-undo .
define variable ii as integer no-undo .
define variable jj as integer no-undo .
v-dopi = asc(p-string).
v-grp-nums = num-entries(p-bin-group).
do jj = 1 to v-grp-nums:
do ii = 8 to 1 BY -1:
  v-dops = v-dops + string(get-bits(v-dopi, ii, 1) ).
end.
end.
return v-dops.
END FUNCTION.
define variable vss-include-info10 as character format "x(65)" no-undo initial "@(#)$Workfile$ $Revision$".
define temp-table thbjattr_thbj-attr no-undo like ub.thbj-attr.
def var vss-include-info11 as character format "x(65)" no-undo initial "@(#)$Workfile$ $Revision$".
procedure gen-key-rec :
  define input  parameter p-tbl-name    as character no-undo.
  define input  parameter p-bh_tbl-name as handle    no-undo.
  define output parameter p-key-rec     as character no-undo.
  do
  on error  undo, return error substitute( "&1 (gen-key-rec). &2&3&4", vss-workfile, return-value, chr(10), error-status :get-message ( error-status :num-messages ) )
  on stop   undo, return error substitute( "&1 (gen-key-rec). stop", vss-workfile )
  on endkey undo, return error substitute( "&1 (gen-key-rec). endkey", vss-workfile )
  :
    define variable fh               as handle    no-undo .
    define variable v-ok             as logical   no-undo .
    define variable v-inform         as character no-undo .
    define variable v-ind            as integer   no-undo .
    define variable v-idx-field-qnty as integer   no-undo .
    if p-tbl-name = ?
      or p-tbl-name = "":U
    then do:
      return error substitute( "&1 (gen-key-rec). Ошибка задания входных параметров. Не задано имя таблицы.", vss-include-info11 ).
    end.
    if not p-bh_tbl-name:available then do:
      return error substitute( "&1 (gen-key-rec). Ошибка задания входных параметров. Переданый буфер таблицы &2 не доступен", vss-include-info11, p-tbl-name ).
    end.
    assign
      p-key-rec = p-tbl-name
      v-inform  = p-bh_tbl-name:index-information(1)
      v-ind     = 2
    .
    do while v-inform <> ? and entry( 3, v-inform, ",":U ) <> "1":U
    on error undo, return error
    :
      assign
        v-inform = p-bh_tbl-name:index-information( v-ind )
        v-ind    = v-ind + 1
      .
    end.
    if v-inform = ?
      or LC( entry( 1, v-inform, ",":U ) ) = "default":U
      or entry( 3, v-inform, ",":U ) <> "1":U
    then do:
      return error substitute( "&1. Таблица &2 не имеет первичного ключа в БД", vss-include-info11, p-tbl-name ).
    end.
    else do:
      assign
        v-idx-field-qnty = num-entries( v-inform ) - 4
      .
      if v-idx-field-qnty < 2 then do:
        return error substitute( "&1. Определенный первичный индекс (&2) не содержит списка полей для таблицы &3", vss-include-info11, v-inform, p-tbl-name ).
      end.
      do v-ind = 1 to v-idx-field-qnty by 2
      on error undo, return error
      :
        assign
          fh = p-bh_tbl-name:buffer-field( entry( 4 + v-ind, v-inform, ",":U ) ).
          p-key-rec = p-key-rec + chr(3) + substitute("&1", replace(fh:buffer-value(),chr(3),chr(2) + chr(9) + chr (2)))
        .
      end.
    end.
    if p-key-rec = ? then do:
      assign
        p-key-rec = "":U
      .
      return error substitute( "&1. Поле(поля) первичного ключа таблицы &2 имеет(ют) неопределенное значение", vss-include-info11, p-tbl-name ).
    end.
  end.
  return.
end procedure.
procedure gen-where-keyr-tab :
  define input  parameter i-tableSerach as character no-undo.
  define input  parameter i-tablekey   as character  no-undo.
  define input  parameter p-key-rec    as character  no-undo.
  define input  parameter p-key-handle as handle     no-undo .
  define input  parameter p-db-name    as character  no-undo .
  define input  parameter p-tt-handle  as handle     no-undo .
  define output parameter o-Where      as character  no-undo.
  do
  on error  undo, return error substitute( "&1 (gen-row-keyr). &2&3&4", vss-workfile, return-value, chr(10), error-status :get-message ( error-status :num-messages ) )
  on stop   undo, return error substitute( "&1 (gen-row-keyr). stop", vss-workfile )
  on endkey undo, return error substitute( "&1 (gen-row-keyr). endkey", vss-workfile )
  :
    define variable v-full-tbl-name  as character no-undo .
    define variable bh_tbl-name      as handle    no-undo .
    define variable fh_key           as handle    no-undo .
    define variable fh_search        as handle    no-undo .
    define variable v-field-num      as integer   no-undo .
    define variable v-count-fld      as integer   no-undo .
    define variable v-inform         as character no-undo .
    define variable v-ind            as integer   no-undo .
    define variable v-idx-field-qnty as integer   no-undo .
    define variable v-field-name     as character no-undo .
    define variable v-field-val      as character no-undo .
    define variable v-word-link      as character no-undo .
    define variable vTable           as character no-undo.
    define variable bh_tbl-key       as handle    no-undo .
    assign
      p-key-rec = trim( p-key-rec )
    .
    if p-key-handle <> ? then do:
      if not valid-handle(p-key-handle)
         or p-key-handle:type <> "buffer"
      then do:
        return error substitute( "&1 (gen-row-keyr). Ошибка задания входных параметров. Задан невалидный буфер для поиска.", vss-include-info11 ).
      end.
      if num-entries( p-key-rec, chr(3) ) > 1
        or p-key-rec = ?
        or p-key-rec = "":U
      then do:
        return error substitute( "&1 (gen-row-keyr). Ошибка задания входных параметров. При поиске по буферу вместо ключа (&2) должено быть 'имя таблицы'.", vss-include-info11, p-key-rec ).
      end.
    end.
    else do:
      if p-key-rec = ?
        or p-key-rec = "":U
      then do:
        return error substitute( "&1 (gen-row-keyr). Ошибка задания входных параметров. Не задан уникальный ключ.", vss-include-info11 ).
      end.
    end.
    assign
      vTable = entry( 1 , p-key-rec, chr(3) )
    .
    if p-tt-handle <> ?
      and ( not valid-handle(p-tt-handle)
            or p-tt-handle:type <> "buffer"
          )
    then do:
      return error substitute( "&1 (gen-row-keyr). Ошибка задания входных параметров. &2&3Передан невалидный handle для поиска или handle не типа BUFFER", vss-include-info11, vTable, chr(10) ).
    end.
    if p-tt-handle = ? then do:
      assign
        v-full-tbl-name = substitute( "&1.&2":U, p-db-name, vTable )
      .
      create buffer bh_tbl-name for table v-full-tbl-name .
    end.
    else do:
      create buffer bh_tbl-name for table p-tt-handle:table-handle .
    end.
    assign
      v-inform = bh_tbl-name:index-information(1)
      v-ind    = 2
    .
    do while v-inform <> ? and entry( 3, v-inform, ",":U ) <> "1":U
    on error undo, return error
    :
      assign
        v-inform = bh_tbl-name:index-information( v-ind )
        v-ind    = v-ind + 1
      .
    end.
    if v-inform = ?
      or LC( entry( 1, v-inform, ",":U ) ) = "default":U
      or entry( 3, v-inform, ",":U ) <> "1":U
    then do:
      delete object bh_tbl-name no-error.
      return error substitute( "&1. Таблица &2 не имеет первичного ключа", vss-include-info11, vTable ).
    end.
    assign
      v-idx-field-qnty = num-entries( v-inform ) - 4
    .
    if v-idx-field-qnty < 2 then do:
      delete object bh_tbl-name no-error.
      return error substitute( "&1. Определенный первичный индекс (&2) не содержит списка полей для таблицы &3", vss-include-info11, v-inform, vTable ).
    end.
    assign
      o-where     = "where":U
      v-word-link = "":U
      v-field-num = num-entries( p-key-rec, chr(3) ) - 1
      v-count-fld = 0
    .
    if i-tablekey ne "" and i-tablekey ne ?
    then do:
      assign
        v-full-tbl-name = substitute( "&1.&2":U, p-db-name, i-tablekey )
      .
      create buffer bh_tbl-key for table v-full-tbl-name .
    end.
    if i-tableSerach ne "" and i-tableSerach ne ?
    then do:
      delete object bh_tbl-name no-error.
      assign
        v-full-tbl-name = substitute( "&1.&2":U, p-db-name, i-tableSerach )
      .
      create buffer bh_tbl-name for table v-full-tbl-name .
    end.
    block_where:
    do v-ind = 1 to v-idx-field-qnty by 2
    on error undo, return error
    :
      assign
        v-count-fld = v-count-fld + 1
      .
      if p-key-handle = ?
        and v-count-fld > v-field-num
      then do:
        leave block_where.
      end.
      define variable VfieldKeyTable as handle no-undo.
      assign
        v-field-name = entry( 4 + v-ind, v-inform, ",":U )
        fh_search    = bh_tbl-name:buffer-field( v-field-name )
      .
      if     bh_tbl-key ne ?
      then do:
         VfieldKeyTable = bh_tbl-key:buffer-field( v-field-name ) no-error.
         if VfieldKeyTable eq ?
         then next block_where.
      end.
      if v-full-tbl-name ne "" and v-full-tbl-name ne ?
      then
         o-where = substitute( "&1 &2 &3.&4 =", o-where, v-word-link,v-full-tbl-name, v-field-name ).
      else
         o-where = substitute( "&1 &2 &3 =", o-where, v-word-link, v-field-name ).
      if p-key-handle = ? then do:
        assign
          v-field-val = replace (entry( v-count-fld + 1 , p-key-rec, chr(3) ),chr(2) + chr(9) + chr (2),chr(3))
        .
      end.
      else do:
        assign
          fh_key = p-key-handle:buffer-field( v-field-name )
        .
        if fh_key = ?
          or not valid-handle( fh_key )
        then do:
          delete object bh_tbl-name.
          if     bh_tbl-key ne ?
          then
             delete object bh_tbl-key.
          return error substitute( "&1. Буфер &2 не содержит поля &3 необходимого для поиска.", vss-include-info11, p-key-handle:name, v-field-name ).
        end.
        assign
          v-field-val = fh_key:buffer-value
        .
      end.
      if fh_search:data-type ="character":U then do:
        assign
          v-field-val = replace( v-field-val, '~~':U, '~~~~':U )
          v-field-val = replace( v-field-val, '"':U, '~~"':U )
          v-field-val = replace( v-field-val, "'":U, "~~'":U )
          v-field-val = replace( v-field-val, '~{':U, '~~~{':U )
          v-field-val = replace( v-field-val, '~}':U, '~~~}':U )
          v-field-val = replace( v-field-val, '~\':U, '~~~\':U )
          v-field-val = replace( v-field-val, chr(10), '~~n':U )
          v-field-val = replace( v-field-val, chr(9), '~~t':U )
          v-field-val = replace( v-field-val, chr(13), '~~r':U )
          v-field-val = replace( v-field-val, chr(27), '~~E':U )
          v-field-val = replace( v-field-val, chr(8), '~~b':U )
          v-field-val = replace( v-field-val, chr(12), '~~f':U )
          v-field-val = substitute( '"&1"', v-field-val )
        .
      end.
      assign
        o-where = substitute( "&1 &2", o-where, v-field-val )
      .
      if v-word-link = "":U then do:
        assign
          v-word-link = "and":U
        .
      end.
    end.
    delete object bh_tbl-name.
    if     bh_tbl-key ne ?
    then
       delete object bh_tbl-key.
    if p-key-handle = ?
      and v-count-fld <> v-field-num
    then do:
      return error substitute( "&1. Не совпадает количество полей первичного ключа для таблицы &2", vss-include-info11, vTable ).
    end.
  end.
end procedure.
procedure gen-hn-keyr-tab :
  define input  parameter i-tableSerach as character no-undo.
  define input  parameter i-tablekey   as character no-undo.
  define input  parameter p-key-rec    as character no-undo.
  define input  parameter p-key-handle as handle    no-undo .
  define input  parameter p-db-name    as character no-undo .
  define input  parameter p-tt-handle  as handle    no-undo .
  define input  parameter p-stts-lock  as integer   no-undo .
  define output parameter o-hn         as handle    no-undo.
  define variable v-full-tbl-name as character no-undo.
  define variable v-where         as character no-undo.
  define variable bh_tbl-name     as handle    no-undo.
  define variable vTable          as character no-undo.
  do
  on error  undo, return error substitute( "&1 (gen-row-keyr). &2&3&4", vss-workfile, return-value, chr(10), error-status :get-message ( error-status :num-messages ) )
  on stop   undo, return error substitute( "&1 (gen-row-keyr). stop", vss-workfile )
  on endkey undo, return error substitute( "&1 (gen-row-keyr). endkey", vss-workfile ):
      run gen-where-keyr-tab(i-tableSerach,
                             i-tablekey,
                             p-key-rec,
                             p-key-handle,
                             p-db-name,
                             p-tt-handle,
                             output v-where).
      if i-tableSerach ne "" and i-tableSerach ne ?
      then do:
         v-full-tbl-name = substitute( "&1.&2":U, p-db-name, i-tableSerach ).
         create buffer bh_tbl-name for table v-full-tbl-name .
      end.
      else do:
         if p-tt-handle = ? then do:
            assign
               vTable = entry( 1 , p-key-rec, chr(3) )
            .
            v-full-tbl-name = substitute( "&1.&2":U, p-db-name, vTable ).
            create buffer bh_tbl-name for table v-full-tbl-name .
         end.
         else do:
            create buffer bh_tbl-name for table p-tt-handle:table-handle .
         end.
      end.
      if p-tt-handle = ? then do:
         bh_tbl-name:find-first( v-where, p-stts-lock ) no-error .
      end.
      else do:
         bh_tbl-name:find-first( v-where ) no-error .
      end.
      o-hn = bh_tbl-name.
   end.
end procedure.
procedure gen-hn-keyr :
  define input  parameter p-key-rec    as character no-undo.
  define input  parameter p-key-handle as handle    no-undo .
  define input  parameter p-db-name    as character no-undo .
  define input  parameter p-tt-handle  as handle    no-undo .
  define input  parameter p-stts-lock  as integer   no-undo .
  define output parameter o-hn         as handle    no-undo.
  run gen-hn-keyr-tab(?,?,p-key-rec,p-key-handle,p-db-name,p-tt-handle,p-stts-lock,output o-hn).
end.
procedure gen-row-keyr :
  define input  parameter p-key-rec    as character no-undo.
  define input  parameter p-key-handle as handle    no-undo .
  define input  parameter p-db-name    as character no-undo .
  define input  parameter p-tt-handle  as handle    no-undo .
  define input  parameter p-stts-lock  as integer   no-undo .
  define output parameter p-tbl-row    as rowid     no-undo.
  define output parameter p-tbl-name   as character no-undo.
  define variable vHn as handle no-undo.
    run gen-hn-keyr-tab(?,?,p-key-rec,p-key-handle,p-db-name,p-tt-handle,p-stts-lock,output vHn).
    p-tbl-row = if vHn:available then vHn:rowid else ?.
    p-tbl-name =  vHn:table.
    delete object vHn no-error.
  if p-tbl-row = ? then do:
    return substitute( "Не найдена запись таблицы &2 по ключу &3", vss-include-info11, p-tbl-name, p-key-rec ).
  end.
  else do:
    return.
  end.
end procedure.
procedure gen-key-fv :
  define input  parameter p-key-rec    as character no-undo .
  define output parameter p-field-list as character no-undo .
  define output parameter p-value-list as character no-undo.
  do
  on error  undo, return error substitute( "&1 (gen-key-fv). &2&3&4", vss-workfile, return-value, chr(10), error-status :get-message ( error-status :num-messages ) )
  on stop   undo, return error substitute( "&1 (gen-key-fv). stop", vss-workfile )
  on endkey undo, return error substitute( "&1 (gen-key-fv). endkey", vss-workfile )
  :
    define variable v-full-tbl-name  as character no-undo .
    define variable bh_tbl-name      as handle    no-undo .
    define variable v-tbl-name       as character no-undo .
    define variable v-field-num      as integer   no-undo .
    define variable v-count-fld      as integer   no-undo .
    define variable v-inform         as character no-undo .
    define variable v-ind            as integer   no-undo .
    define variable v-idx-field-qnty as integer   no-undo .
    define variable v-delim-key      as character no-undo .
    if p-key-rec = ?
      or p-key-rec = "":U
    then do:
      return error substitute( "&1 (gen-key-fv). Ошибка задания входных параметров. Не задан уникальный ключ.", vss-include-info11 ).
    end.
    assign
      v-tbl-name      = entry( 1 , p-key-rec, chr(3) )
      v-full-tbl-name = substitute( "ub.&1":U, v-tbl-name )
    .
    create buffer bh_tbl-name for table v-full-tbl-name no-error .
    if error-status:error then return error substitute( "&1 (gen-key-fv). Ошибка задания входных параметров. Неверный уникальный ключ.", vss-include-info11 ).
    assign
      v-inform = bh_tbl-name:index-information(1)
      v-ind    = 2
    .
    do while v-inform <> ? and entry( 3, v-inform, ",":U ) <> "1":U
    on error undo, return error
    :
      assign
        v-inform = bh_tbl-name:index-information( v-ind )
        v-ind    = v-ind + 1
      .
    end.
    if v-inform = ?
      or LC( entry( 1, v-inform, ",":U ) ) = "default":U
      or entry( 3, v-inform, ",":U ) <> "1":U
    then do:
      delete object bh_tbl-name no-error.
      return error substitute( "&1. Таблица &2 не имеет первичного ключа в БД", vss-include-info11, v-tbl-name ).
    end.
    assign
      v-idx-field-qnty = num-entries( v-inform ) - 4
    .
    if v-idx-field-qnty < 2 then do:
      delete object bh_tbl-name no-error.
      return error substitute( "&1. Определенный первичный индекс (&2) не содержит списка полей для таблицы &3", vss-include-info11, v-inform, v-tbl-name ).
    end.
    assign
      p-field-list = "":U
      p-value-list = "":U
      v-delim-key  = "":U
      v-field-num  = num-entries( p-key-rec, chr(3) ) - 1
      v-count-fld  = 0
    .
    block_where:
    do v-ind = 1 to v-idx-field-qnty by 2
    on error undo, return error
    :
      assign
        v-count-fld = v-count-fld + 1
      .
      if v-count-fld > v-field-num then do:
        leave block_where.
      end.
      assign
        p-field-list = p-field-list + v-delim-key + entry( 4 + v-ind, v-inform, ",":U )
        p-value-list = p-value-list + v-delim-key + entry( v-count-fld + 1 , p-key-rec, chr(3) )
      .
      if v-ind = 1 then do:
        assign
          v-delim-key = chr(3)
        .
      end.
    end.
    delete object bh_tbl-name.
    if v-count-fld <> v-field-num then do:
      return error substitute( "&1. Не совпадает количество полей первичного ключа для таблицы &2 в БД", vss-include-info11, v-tbl-name ).
    end.
  end.
end procedure.
procedure gen-key-field :
  define input  parameter p-table      as character no-undo .
  define output parameter p-field-list as character no-undo .
  do
  on error  undo, return error substitute( "&1 (gen-key-fv). &2&3&4", vss-workfile, return-value, chr(10), error-status :get-message ( error-status :num-messages ) )
  on stop   undo, return error substitute( "&1 (gen-key-fv). stop", vss-workfile )
  on endkey undo, return error substitute( "&1 (gen-key-fv). endkey", vss-workfile )
  :
    define variable v-full-tbl-name  as character no-undo .
    define variable bh_tbl-name      as handle    no-undo .
    define variable v-tbl-name       as character no-undo .
    define variable v-field-num      as integer   no-undo .
    define variable v-count-fld      as integer   no-undo .
    define variable v-inform         as character no-undo .
    define variable v-ind            as integer   no-undo .
    define variable v-idx-field-qnty as integer   no-undo .
    define variable v-delim-key      as character no-undo .
    if p-table = ?
      or p-table = "":U
    then do:
      return error substitute( "&1 (gen-key-fv). Ошибка задания входных параметров. Не задан таблица.", vss-include-info11 ).
    end.
    assign
      v-tbl-name      = p-table
      v-full-tbl-name = substitute( "ub.&1":U, v-tbl-name )
    .
    create buffer bh_tbl-name for table v-full-tbl-name no-error .
    if error-status:error then return error substitute( "&1 (gen-key-fv). Ошибка задания входных параметров. Неверная таблица.", vss-include-info11 ).
    assign
      v-inform = bh_tbl-name:index-information(1)
      v-ind    = 2
    .
    do while v-inform <> ? and entry( 3, v-inform, ",":U ) <> "1":U
    on error undo, return error
    :
      assign
        v-inform = bh_tbl-name:index-information( v-ind )
        v-ind    = v-ind + 1
      .
    end.
    if v-inform = ?
      or LC( entry( 1, v-inform, ",":U ) ) = "default":U
      or entry( 3, v-inform, ",":U ) <> "1":U
    then do:
      return error substitute( "&1. Таблица &2 не имеет первичного ключа в БД", vss-include-info11, v-tbl-name ).
    end.
    assign
      v-idx-field-qnty = num-entries( v-inform ) - 4
    .
    if v-idx-field-qnty < 2 then do:
      return error substitute( "&1. Определенный первичный индекс (&2) не содержит списка полей для таблицы &3", vss-include-info11, v-inform, v-tbl-name ).
    end.
    assign
      p-field-list = "":U
      v-delim-key  = "":U
      v-count-fld  = 0
    .
    block_where:
    do v-ind = 1 to v-idx-field-qnty by 2
    on error undo, return error
    :
      assign
        v-count-fld = v-count-fld + 1
      .
      p-field-list = p-field-list + v-delim-key + entry( 4 + v-ind, v-inform, ",":U ).
      if v-ind = 1 then do:
        assign
          v-delim-key = chr(3)
        .
      end.
    end.
    delete object bh_tbl-name.
  end.
end procedure.
define variable vss-revision12    as character no-undo init "$Revision:$":U .
define variable vss-author12      as character no-undo init "$Author:$":U .
define variable vss-date12        as character no-undo init "$Date:$":U .
define variable vss-workfile12    as character no-undo init "$Workfile:$":U .
define variable vss-archive12     as character no-undo init "$Archive:$":U .
define variable vss-description12 as character no-undo init "Работа С сокетом".
procedure PutMesAsunc:
    define input  parameter Itext as character no-undo.
    define variable vflag as logical no-undo.
    Publish "WriteLogAsunc" (Itext, yes)  .
end.
procedure PutMesAsuncNoTime:
    define input  parameter Itext as character no-undo.
    define variable vflag as logical no-undo.
    Publish "WriteLogAsunc" (Itext,no)  .
end.
procedure PutStatAsunc:
    define input  parameter Itext as character no-undo.
    Publish "PutStatAsunc" (Itext,no) .
     run
    PutMesAsunc (itext).
end.
procedure PutStatAsuncNoTime:
    define input  parameter Itext as character no-undo.
    Publish "PutStatAsunc" (Itext,no)  .
     run
    PutMesAsuncNoTime (itext).
end.
procedure PutStatAsuncAdd:
    define input  parameter Itext as character no-undo.
    Publish "PutStatAsunc" (Itext,yes)  .
end.
procedure PutFileLogAsunc:
    define input  parameter IFile as character no-undo.
    Publish "PutFileLogAsunc" (ifile)  .
end.
define variable vss-include-info13 as character format "x(65)" no-undo initial "@(#)$Workfile$ $Revision$".
define variable v-waitfram-action01         as character   no-undo .
define variable v-waitfram-action02         as character   no-undo .
define variable v-waitfram-action03         as character   no-undo .
define variable mWaitFramTextBeg            as character   no-undo.
define variable mWaitFramTextEnd            as character   no-undo.
define variable mWaitFramView               as logical     no-undo.
define variable mWaitProcEvent              as logical     no-undo init yes.
define variable mWaitFramInterval           as integer     no-undo init 1 .
define variable mWaitFramStop               as logical     no-undo.
define variable mWaitFramStopUser           as logical     no-undo.
define variable mWaitFramStopTimeOut        as logical     no-undo.
define variable mWaitFramStartProc          as datetime-tz no-undo.
define variable mWaitFramTimeOut            as decimal     no-undo init ?.
define button B-WaitFramStop auto-end-key
     label "Стоп"
     size 10 by 1 tooltip "Остоновить процесс".
define button B-viewProcInfo
     label "Информация"
     size 15 by 1 tooltip "Информация о процесс".
define frame waitfram
  v-waitfram-action01 format "x(72)" no-label skip
  v-waitfram-action02 format "x(72)" no-label skip
  v-waitfram-action03 format "x(72)" no-label skip
  B-viewProcInfo
  B-WaitFramStop at row 4 col 30
  with view-as dialog-box side-labels three-d cancel-button B-WaitFramStop
  .
define new global shared variable mBatchMode as logical no-undo init ?.
define variable mFramBachModHandle as handle no-undo.
mFramBachModHandle = frame waitfram:handle.
define variable mFameOldVis as logical no-undo.
define variable mVisCUrentVin as logical no-undo.
if session:batch-mode
then
   mBatchMode = yes.
if mBatchMode = ? then do:
  mVisCUrentVin = current-window:visible.
  mFameOldVis = mFramBachModHandle:visible.
  mFramBachModHandle:visible  = yes.
  mBatchMode = mFramBachModHandle:visible ne yes.
  mFramBachModHandle:visible = mFameOldVis.
  current-window:visible = mVisCUrentVin.
end.
 if  log-manager:logfile-name ne ?
  then DO:
      log-manager:write-message("Logname=" + log-manager:logfile-name , "frameRepError").
      log-manager:write-message("Batch-mod=" + string(session:batch-mode) , "frameRepError").
      log-manager:write-message("visible-frame-mod=" + string(mFramBachModHandle:visible), "frameRepError").
  end.
on choose of B-WaitFramStop in frame waitfram
do:
  mWaitFramStop = yes.
  mWaitFramStopUser = yes.
end.
function waitfram-check-timeout returns logical():
   define variable vtime as int64 no-undo.
   if mWaitFramStopTimeOut
   then
      return yes.
   vtime = ( now - mWaitFramStartProc ) / 1000 .
   if     mWaitFramTimeOut ne ?
      and mWaitFramTimeOut ne 0
      and mWaitFramTimeOut lt vtime
   then do:
      mWaitFramStopTimeOut = yes.
   end.
   return mWaitFramStopTimeOut.
end.
procedure waitfram-hide :
  if not session:batch-mode
  then do
  on error undo, return error return-value
  :
    pause 0 before-hide .
    if not mBatchMode then
      hide frame waitfram .
  if     not mWaitFramView
     and mWaitProcEvent
  then
    process events .
  end.
end procedure.
procedure waitfram-show :
  define input  parameter p-message as character no-undo .
  define variable v-left-margin as integer   no-undo .
  if not session:batch-mode
  then do
  on error undo, return error return-value
  :
    if length(p-message) <= 70 then do:
      assign
        v-left-margin = integer((70 - length(p-message)) / 2)
      .
      assign
        v-left-margin = max(0, v-left-margin - (v-left-margin mod 5))
      .
      assign
        v-waitfram-action01 = " "
        v-waitfram-action02 = " "
                                 + fill(" ", v-left-margin)
                                 + p-message
        v-waitfram-action03 = " "
      .
    end.
    else do:
      define variable vRindex1 as integer no-undo.
      define variable vRindex2 as integer no-undo.
      vRindex1 = r-index(p-message," ",70).
      if vRindex1 = 0
      then
         vRindex1 = 70.
      if length(p-message)  <= vRindex1 + 70 then do:
        assign
          v-waitfram-action01 = " "
          v-waitfram-action02 = " " + substring(p-message,   1          , vRindex1)
          v-waitfram-action03 = " " + substring(p-message,  vRindex1 + 1, 70      )
        .
      end.
      else do:
        vRindex2 = r-index(p-message," ",vRindex1 + 70).
        if vRindex2 <= vRindex1
        then
           vRindex2 = vRindex1 + 70.
        assign
          v-waitfram-action01 = " " + substring(p-message,   1          , vRindex1)
          v-waitfram-action02 = " " + substring(p-message,  vRindex1 + 1, vRindex2 - vRindex1 )
          v-waitfram-action03 = " " + substring(p-message,  vRindex2 + 1, 70)
        .
      end.
    end.
    B-viewProcInfo:visible   in frame waitfram = no.
    B-viewProcInfo:sensitive in frame waitfram = no.
    B-WaitFramStop:visible   in frame waitfram = if not mBatchMode and mWaitFramView then yes else no .
    B-WaitFramStop:sensitive in frame waitfram = if not mBatchMode and mWaitFramView then yes else no .
    if  (   mWaitFramView
       or  mWaitProcEvent)
       and not mBatchMode
    then
       display
          v-waitfram-action01 skip
          v-waitfram-action02 skip
          v-waitfram-action03 skip
       with frame waitfram .
    if     mWaitFramView
       then do:
          if     mWaitFramInterval ne ?
             and not mBatchMode
          then
             wait-for go of frame waitfram pause mWaitFramInterval.
       end.
       else
          if     mWaitProcEvent
             and not mBatchMode
          then
             process events .
  end.
end procedure.
   procedure waitfram-show-this:
      define input  parameter iInterval as int64 no-undo.
      define variable vtime as int64 no-undo.
      vtime = ( now - mWaitFramStartProc  ) / 1000 .
      mWaitFramInterval = iInterval.
      run waitfram-show (substitute("&1&2 &3&4" ,
                                    mWaitFramTextBeg ,
                                    if vtime eq ? then "" else substitute (" Прошло: &1 сек" , string( vtime)),
                                    if mWaitFramTimeOut ne 0 and mWaitFramTimeOut ne ? then " из " + string(mWaitFramTimeOut) + " сек. " else "",
                                    mWaitFramTextEnd
                                   )
                        ).
   end.
   procedure WaitFramRunPause:
      define input  parameter iInterval as dec no-undo.
      define variable vStart  as datetime-tz no-undo.
      define variable vend    as datetime-tz no-undo.
      define variable vint as int64 no-undo.
      define variable vOk as logical no-undo.
      vStart = now.
      vend   = vStart.
      publish "WaitFramPause" (iInterval,output vOk).
      vend   =  now.
      vint = vend - vStart.
      vint = iInterval - vint / 1000.
      if     not mWaitFramStop
         and (   vint > 0
              or (    not vOk
                  and iInterval eq ?
                  )
              )
      then
         run waitfram-show-this (iInterval).
      vend   =  now.
      vint = vend - vStart.
      vint = iInterval - vint / 1000.
      if     not mWaitFramStop
         and vint > 0
      then do:
         run gbl/pause.p (vint * 1000).
      end.
      if iInterval ne ?
      then
         publish "WaitFramStop".
      waitfram-check-timeout().
   end.
   procedure WaitFramWaitFor:
      define input  parameter iInterval as dec no-undo.
      assign
         mWaitFramStartProc   = now
         mWaitFramStopUser    = no
         mWaitFramStopTimeOut = no
      .
      block-wait:
      do while not mWaitFramStop:
         run WaitFramRunPause (iInterval).
         if  waitfram-check-timeout()
         then do:
            leave block-wait.
         end.
      end.
      run waitfram-hide.
   end.
procedure waitfram-join :
  define input  parameter p-line-1  as character no-undo .
  define input  parameter p-line-2  as character no-undo .
  define input  parameter p-line-3  as character no-undo .
  define output parameter p-message as character no-undo .
  do
  on error undo, return error return-value
  :
    assign
      p-message = substring(p-line-1 + fill(' ', 70), 1, 70)
                + substring(p-line-2 + fill(' ', 70), 1, 70)
                + substring(p-line-3 + fill(' ', 70), 1, 70)
    .
  end.
end procedure.
function waitfram-join-function returns character
  (input p-line-1 as character
  ,input p-line-2 as character
  ,input p-line-3 as character
  ).
  define variable v-message as character no-undo .
  run waitfram-join in this-procedure
    (input  p-line-1
    ,input  p-line-2
    ,input  p-line-3
    ,output v-message
    ) .
  return v-message .
end function .
define variable mHSocket       as handle      no-undo.
define variable mWebRespHead   as longchar    no-undo.
define variable mWebResp       as longchar    no-undo.
define variable mWebRespMptr   as memptr      no-undo.
define variable OerrMsg        as character   no-undo.
define variable mFileLogSocet  as character   no-undo.
define variable mReturnHttp    as logical     no-undo.
define variable mAddTimeOut    as logical     no-undo init yes.
define variable mSocetBegTime  as datetime-tz no-undo.
define variable mSocetEndTime  as dec         no-undo.
define variable mWriteRespFile as character   no-undo.
define variable mTypeResponse  as character   no-undo init "POST".
define variable mContentType   as character   no-undo init "text/xml".
publish "getSocetLog" (output mFileLogSocet).
if
   (   mFileLogSocet eq ""
    or mFileLogSocet eq ?)
   and session:debug-alert
then
   mFileLogSocet = "socet.log".
procedure ConectSocet:
   define input  parameter iHost       as character no-undo.
   define input  parameter iPort       as character no-undo.
   define input  parameter iUrl        as character no-undo.
   define input  parameter iPostData   as longchar  no-undo.
   define input  parameter iReturnType as character no-undo.
   define input  parameter iTimeOut    as decimal   no-undo.
   define input  parameter iSilent     as logical   no-undo.
   define input  parameter iTextWait   as character no-undo.
   mWaitFramTextBeg = iTextWait.
   run SendReqSocet (iHost, iPort, iUrl, iPostData, iReturnType, 'getResponse').
   if OerrMsg eq ""
   then
      run waitrespsocet (iTimeOut, iSilent, iTextWait).
   mSocetEndTime = (now - mSocetBegTime) / 1000.
end.
procedure SendReqSocet:
   define input  parameter iHost            as character no-undo.
   define input  parameter iPort            as character no-undo.
   define input  parameter iUrl             as character no-undo.
   define input  parameter iPostData        as longchar  no-undo.
   define input  parameter iReturnType      as character no-undo.
   define input  parameter iProcGetResponse as character no-undo.
   mSocetBegTime = now.
   run writeLogSocet in this-procedure (substitute("Подключаемся к адресу &1 по порту &2",iHost,iPort )).
   assign
      mWebResp         = ""
      mWebResphead     = ""
      OerrMsg          = ""
      mReturnHttp      = iReturnType eq "xml" or iReturnType eq "http" or iReturnType eq "yes"
      iProcGetResponse = "getResponse"  when iProcGetResponse eq ? or iProcGetResponse eq ""
   .
   define variable vPostData as longchar                       no-undo.
   if    iHost eq ""
      or iHost eq ?
   then do:
      oErrMsg = substitute("Не задан host &1 или port &2.", ihost ,iport).
      run writeLogSocet in this-procedure (oErrMsg).
      return oErrMsg.
   end.
   run waitfram-show (substitute("Подключаемся к адресу &1 по порту &2",iHost,iPort )).
   create socket mHSocket.
   mHSocket:connect('-H ' + iHost + ' -S ' + iPort) no-error.
   if mHSocket:connected() = false
   then do:
      run waitfram-hide .
      oErrMsg = substitute( "Не удалось установить соединение: &1" , error-status:get-message(1)).
      run writeLogSocet in this-procedure (oErrMsg).
      delete object mHSocket.
      return oErrMsg.
   end.
   run waitfram-show ("Отправка данных").
   mHSocket:set-read-response-procedure(iProcGetResponse).
   run PostRequest (
    input iUrl,
    input iHost + ":" + iPort,
    input iPostData
    ).
    run waitfram-hide .
end.
procedure WaitRespSocet:
   define input  parameter iTimeOut   as decimal   no-undo.
   define input  parameter iSilent    as logical   no-undo.
   define input  parameter iTextWait  as character no-undo.
   if    not valid-handle (mHSocket )
   then do:
      run writeLogSocet in this-procedure (substitute("Потерян объект соединения")).
      return "End connected".
   end.
   if mHSocket:connected() = false
   then do:
      run writeLogSocet in this-procedure (substitute("Соединение было разорвано другой стороной WaitRespSocet")).
      oErrMsg = "Not connected".
      return oErrMsg.
   end.
   mWaitFramView = if iSilent ne yes then yes else no.
   mWaitFramTextBeg = iTextWait.
   mWaitFramTimeOut = iTimeOut.
   mWaitFramTextEnd = "".
   mWaitFramStop = no.
   if mAddTimeOut
   then do:
      mWaitFramTimeOut = 300.
      run writeLogSocet in this-procedure (substitute ("Таймаут увеличен до &1 при уcтановке соодинения",mWaitFramTimeOut)).
   end.
   run writeLogSocet in this-procedure (substitute("Ожидаем ответ TimeOut &1 сек.",iTimeOut )).
   subscribe   to "WaitFramStop" anywhere run-procedure "WaitRespTestStop".
   run WaitFramWaitFor(1).
   unsubscribe "WaitFramStop".
   if mWaitFramStopUser
   then do:
      OerrMsg = substitute("Операция прервана пользователем." ).
      run writeLogSocet in this-procedure (OerrMsg).
   end.
   else if mWaitFramStopTimeOut
   then do:
      OerrMsg = substitute("Привышено время ожидания &1 сек. Ответ не получен.",iTimeOut ).
      run writeLogSocet in this-procedure (OerrMsg).
   end.
   run waitfram-hide .
   mHSocket:disconnect() no-error.
   delete object mHSocket.
end.
procedure WaitRespTestStop:
   if mWaitFramStopTimeOut
   then
      return.
   if     (mWebResp ne ""
       and mWebResp ne ?)
   then do:
      mWaitFramStop = yes.
      return.
   end.
   else if mHSocket:connected() = false
   then do:
      mWaitFramStop = yes.
      run writeLogSocet in this-procedure (substitute("Соединение было разорвано другой стороной WaitRespTestStop")).
      oErrMsg = "Not connected".
      return oErrMsg.
   end.
   wait-for read-response of mHSocket pause 0.001.
end.
procedure PostRequest:
   define input parameter iPostUrl  as char.
   define input parameter iPostHost as char.
   define input parameter iPostData as longchar.
   define variable vCRequest      as longchar.
   define variable vMRequest       as memptr.
   if iPostUrl ne ?
   then do:
      vCRequest =substitute(
      '&5 /&2 HTTP/1.1&1'                                   +
      'Host: &4&1'                                           +
      'User-Agent: Apache-HttpClient/4.1.1 (java 1.5)&1'    +
      'Accept: */*&1' +
      'Content-Type: &6&1'               +
      'Content-Length: &3&1'                                  +
      '&1'
      ,
      chr(13) + chr(10),
      iPostUrl,
      length(iPostData),
      iPostHost,
      mTypeResponse,
      mContentType) + iPostData.
   end.
   else
      vCRequest = iPostData.
   run writeLogSocet in this-procedure (substitute("Отправляем запрос &1.",chr(13) + chr(10) )).
   run writeLogSocet in this-procedure (vCRequest).
   SET-SIZE(vMRequest)            = 0.
   SET-SIZE(vMRequest)            = length(vCRequest) + 1.
   SET-BYTE-ORDER(vMRequest)      = big-endian.
   PUT-STRING(vMRequest,1)        = vCRequest .
   if mHSocket:connected() = false then
   do:
      run writeLogSocet in this-procedure ("Соединение было разорвано другой стороной getResponse").
      oErrMsg = "Not connected".
      delete object mHSocket no-error.
      return oErrMsg.
   end.
   mHSocket:write(vMRequest, 1, length(vCRequest)).
   run writeLogSocet in this-procedure ("Запрос отправлен.").
end procedure.
function hex-to-int returns integer (
  input p-hex-code  as character  ).
  define variable v-int-code as integer   no-undo .
  define variable v-ind      as integer   no-undo .
  define variable v-digit    as integer   no-undo .
  define variable v-letter   as character no-undo .
  do v-ind = 1 to length(p-hex-code)
  :
    assign
      v-letter = caps(substring(p-hex-code, v-ind, 1))
    .
    assign
      v-digit = index('123456789ABCDEF':u, v-letter)
    .
    assign
      v-int-code = v-int-code * 16 + v-digit
    .
  end.
  return v-int-code .
end function .
procedure getResponse:
   define variable vFlagTag     as logical          no-undo init no.
   define variable vResponse    as memptr           no-undo.
   define variable vCnt         as int64            no-undo.
   define variable vMessage     as longchar         no-undo.
   define variable v-cont-length as int64 no-undo.
   define variable vi           as integer no-undo.
   define variable v-hd-line    as character no-undo.
   define variable level        as integer no-undo initial 2.
   repeat while program-name(level) <> ?:
     if program-name(level) = program-name(1) then do:
       run writeLogSocet in this-procedure (substitute("Повторный вызов getResponse.")).
       return "".
     end.
     level = level + 1.
   end.
   if mHSocket:connected() = false then
   do:
      run writeLogSocet in this-procedure (substitute("Соединение было разорвано другой стороной getResponse")).
      oErrMsg = "Not connected".
      return oErrMsg.
   end.
   if mAddTimeOut
   then do:
      mWaitFramTimeOut = 1000.
      run writeLogSocet in this-procedure (substitute ("Таймаут увеличен до &1 при получении ответа",mWaitFramTimeOut)).
   end.
   run writeLogSocet in this-procedure (substitute("Получаем ответ")).
   mWaitFramTextEnd = "Получаем ответ".
   define variable vWaitProcEvent as logical no-undo.
   vWaitProcEvent = mWaitProcEvent.
   mWaitProcEvent = no.
   run WaitFramRunPause (?).
   define variable vByte as int64 no-undo.
   define variable vNextMese as int64 no-undo init 100000.
   define variable VFlag as logical no-undo init ? .
   mWaitFramStop = no.
   mWaitFramStopTimeOut = no.
   block-wait:
   do while mHSocket:get-bytes-available() > 0:
      VFlag = no.
      define variable vNumByte as integer no-undo.
      vNumByte =   mHSocket:get-bytes-available().
      if vNumByte > 30000 then vNumByte = 30000.
      SET-SIZE(vResponse) = vNumByte + 1.
      SET-BYTE-ORDER(vResponse) = big-endian.
      mHSocket:read(vResponse,1,vNumByte).
      vMessage = vMessage + GET-STRING(vResponse,1).
      if  mReturnHTTp
      then do:
         vCnt = index(vMessage,chr(13) + chr(10) + chr(13) + chr(10)).
         if vCnt > 0
         then do:
            mReturnHttp = no.
            mWebResphead = substring (vMessage,1,vCnt).
            vMessage     = substring (vMessage,vCnt + 4).
            mWebResphead = replace (mWebResphead,";",chr(13) + chr(10)).
            do vi = 1 to num-entries(mWebResphead,chr(13) + chr(10)):
               v-hd-line = trim(entry(vi,mWebResphead,chr(13) + chr(10))).
               if  v-hd-line  begins "Content-Length"  then  do:
                  v-cont-length = INT(trim(substring(v-hd-line,16,length(v-hd-line)))).
               end.
               else if v-hd-line  begins "Transfer-Encoding"
               then do :
                  define variable vChunked as logical no-undo.
                  vchunked = index(v-hd-line,"chunked",19) > 0.
               end.
            end.
         end.
      end.
      vByte = vByte + vNumByte.
      SET-SIZE(vResponse) = 0.
      if v-cont-length > 0 and length (vMessage) >= v-cont-length
      then
         leave block-wait.
      if not mHSocket:get-bytes-available() > 0
      then do:
         VFlag = yes.
         run WaitFramRunPause (?).
         run gbl/pause.p (1000) .
      end.
      else if vByte > vNextMese
      then do:
         vNextMese = vNextMese + 100000.
         mWaitFramTextEnd = substitute ("Получаем ответ прочитано &1 байт ",vByte) .
         run WaitFramRunPause (?).
      end.
      if mWaitFramStopTimeOut
      then do:
         mWebResp = "".
         leave block-wait.
      end.
   end.
   if VFlag ne false
   then
      run writeLogSocet in this-procedure (substitute ("Завершена обработка &1",If VFlag eq  yes then " 0 байт за последнию секунду" else " пустой ответ(((")).
   mWaitFramStop = yes.
   run writeLogSocet         in this-procedure ("Получен ответ").
   run writeLogSocetOnlyText in this-procedure (mWebResphead).
   run writeLogSocetOnlyText in this-procedure (substitute("&1&2&1&2",chr(13) , chr(10) )).
   run writeLogSocetOnlyText in this-procedure (vMessage).
   run writeLogSocetOnlyText in this-procedure (substitute("&1&2",chr(13) , chr(10) )).
   mHSocket:disconnect() no-error.
   if v-cont-length > 0
   then
      mWebResp = substring (vMessage,1,v-cont-length).
   else if vChunked
   then do:
      define variable vByteCopy as int64 no-undo init 1.
      Block-Copy:
      do while length(vMessage) > 0:
         vByteCopy = 1.
         vCnt = index (vMessage,chr(13) + chr(10)) - 1.
         vByteCopy = vByteCopy +  vCnt + 2.
         v-cont-length = hex-to-int(string(substring (vMessage,1,vCnt))).
         if v-cont-length eq 0
         then
            leave Block-copy.
         mWebResp = mWebResp + substring (vMessage,vByteCopy,  v-cont-length).
         vByteCopy = vByteCopy + v-cont-length + 2.
         vMessage = substring  (vMessage,vByteCopy).
      end.
      run writeLogSocet         in this-procedure ("Заголовок").
      run writeLogSocetOnlyText in this-procedure (mWebResphead).
      run writeLogSocet         in this-procedure ("Тело ответа").
      run writeLogSocetOnlyText in this-procedure (mWebResp).
     run writeLogSocetOnlyText in this-procedure (substitute("&1&2",chr(13) , chr(10) )).
   end.
   else
      mWebResp = vMessage.
   mWaitProcEvent = vWaitProcEvent.
   mSocetEndTime = (now - mSocetBegTime) / 1000.
   copy-lob mWebResp to mWebRespMptr.
   if     mWriteRespFile ne ""
      and mWriteRespFile ne ?
   then
        run gbl/fileapnd.p
             ( mWriteRespFile
             , mWebResp + chr(13) + chr(10)
             ,input 10
             ) no-error .
end procedure.
procedure writeLogSocet:
   define input  parameter itext as longchar no-undo.
   if mFileLogSocet eq "Async"
   then
      run PutMesAsunc(itext).
   else if     mFileLogSocet ne ?
           and mFileLogSocet ne ""
   then do:
      run gbl/fileapnd.p
          ( mFileLogSocet
          , substitute("&1 &2 ", string(today), string(time, "HH:MM:SS"))
          ,input 10
          ) no-error .
      run writeLogSocetOnlyText(itext).
      run gbl/fileapnd.p
          ( mFileLogSocet
          , substitute(" &1&2", chr(13) , chr(10))
          ,input 10
          ) no-error .
   end.
end.
procedure writeLogSocetOnlyText:
   define input  parameter itext as longchar no-undo.
   if mFileLogSocet eq "Async"
   then
      run PutMesAsunc(itext).
   else if     mFileLogSocet ne ?
           and mFileLogSocet ne ""
   then do:
      if length(itext) > 32000
      then
         copy-lob
   from object itext
   to file mFileLogSocet append
   no-error
   .
      else
      run gbl/fileapnd.p
          ( mFileLogSocet
          , string(itext)
          ,input 10
          ) no-error .
   end.
end.
procedure Disconect:
   mHSocket:disconnect() no-error.
   delete object mHSocket no-error.
end.
def var objSrv as class ibs.th.gbl.sys.objsrv no-undo.
run gbl/getobjsrvhndl.p (input-output ObjSrv).
define variable p-obj-type like ub.clients.obj-type no-undo .
define variable p-obj-code like ub.clients.obj-code no-undo .
define variable p-remote as integer no-undo .
define variable p-auto   as integer no-undo .
define variable p-shft-close  as integer no-undo .
define variable p-other  as character no-undo .
define variable v-input-error as logical no-undo .
define variable v-view-log as logical no-undo .
define variable v-date as date      no-undo.
define variable v-time  as integer   no-undo.
define variable v-today-date as date      no-undo.
define variable v-today-time  as integer   no-undo.
define variable v-shift-num as integer no-undo .
define variable v-shift-name as character no-undo.
define variable v-z-count as integer no-undo .
define variable v-chk-num as integer no-undo .
define variable v-mes as character no-undo .
define variable v-param-prfx as character no-undo .
define variable v-shift-date  as date no-undo .
define variable l-shift-on as logical no-undo .
define variable v-esm as character no-undo .
define variable v-shift-date-chr as character no-undo .
define variable v-versiond as decimal no-undo .
define variable v-podbor as logical no-undo .
define variable log-file-name as character no-undo .
define variable ii as integer no-undo .
define variable v-spec-command as character no-undo .
define variable v-entry as character no-undo .
define variable v-attr-value as character no-undo .
define variable v-attr-type as character no-undo .
define variable v-is-script as logical no-undo .
define variable imaria as integer no-undo .
define variable shift-maria as integer no-undo .
define variable v-p-spl as character no-undo .
define variable v-spl-doc as character no-undo .
define variable v-spl as character no-undo .
define variable v-no-get-chk as logical no-undo .
define variable dflt-cd as character no-undo .
define variable v-param-type as character no-undo .
define variable v-value-character as character no-undo .
define variable v-value-date as date no-undo .
define variable v-value-decimal as decimal no-undo .
define variable v-value-integer as INTEGER no-undo .
define variable v-value-logical AS LOGICAL no-undo .
define variable v-tth as handle no-undo .
define variable vi as integer no-undo.
assign
v-tth = buffer thbjattr_thbj-attr:table-handle .
if num-entries(p-parameter, chr(4)) < 3
then do:
  assign
  v-input-error = yes
  v-esm         = "Неверное количество ENTRY в составном параметре"
  .
end.
else do:
  assign
  p-obj-type = entry(1, p-parameter, chr(4))
  p-obj-code = integer(entry(2, p-parameter, chr(4)))
  p-remote = integer(entry(3, p-parameter, chr(4)))
  p-auto   = if num-entries(p-parameter, chr(4)) >= 4
             then integer(entry(4, p-parameter, chr(4)))
             else 0
  p-shft-close  = if num-entries(p-parameter, chr(4)) >= 5
             then integer(entry(5, p-parameter, chr(4)))
             else 0
  no-error .
  if error-status:error then do:
    assign
    v-esm = error-status:get-message(1)
    v-input-error = yes
    .
  end.
  if num-entries(p-parameter, chr(4)) > 7 then do:
    p-other = p-parameter.
    entry(1, p-other, chr(4)) = ''.
    p-other = substring(p-other, 2).
    entry(1, p-other, chr(4)) = ''.
    p-other = substring(p-other, 2).
    entry(1, p-other, chr(4)) = ''.
    p-other = substring(p-other, 2).
    entry(1, p-other, chr(4)) = ''.
    p-other = substring(p-other, 2).
    entry(1, p-other, chr(4)) = ''.
    p-other = substring(p-other, 2).
    entry(1, p-other, chr(4)) = ''.
    p-other = substring(p-other, 2).
    entry(1, p-other, chr(4)) = ''.
    p-other = substring(p-other, 2).
  end.
  assign
  v-podbor = (if p-auto = -1 then yes else no)
  p-auto   = (if v-podbor then 0 else p-auto)
  p-auto = (if g#auto then 1 else 0)
  .
end.
assign
log-file-name = (if p-auto = 0 then 'get-chkf.log' else 'extgetcd.log').
if v-input-error = yes then do:
  run write-log-and-file in p-log-handle (
        input 1
      , input log-file-name
      , input 1
      , input substitute("Ошибка входных параметров &1:&2&3&4"
                         , p-parameter
                         , chr(10)
                         , v-esm
                         , return-value
                         )).
  assign
  v-view-log = yes.
  if p-auto = 0 then do:
define variable vss-include-info14 as character format "x(65)" no-undo initial "@(#)$Workfile$ $Revision$".
if v-view-log
and not g#news
and not g#auto
then do:
  message
  substitute('!!!При приеме информации с касс &1&2 произошли ошибки!!!'                                   ,p-obj-type                                                                                 ,p-obj-code)  skip
  "!!!Внимательно прочитайте Log-file!!"
  view-as alert-box error .
     define variable v-user-action15   as character no-undo .
  define variable v-printed15       as logical   no-undo .
  run gbl/prnfilen.w
    (input  (substitute('!!!При приеме информации с касс &1&2 произошли ошибки!!!'                                   ,p-obj-type                                                                                 ,p-obj-code))
    ,input  0
    ,input  (string("./":U) + 'get-chkf.log')
    ,input  7
    ,output v-user-action15
    ,output v-printed15
    ) .
end.
if v-view-log = true
and (g#news
or g#auto)
and valid-handle(p-parent-handle) and lookup("cb_set-view-log", p-parent-handle:internal-entries) > 0
then do:
   run cb_set-view-log in p-parent-handle ( input yes).
end.
if not v-view-log and search("cdviewlg_do-not-delete-log-file.txt") = ? then do:
  OS-DELETE value(string("./":U) + 'get-chkf.log').
end.
                        return "error":U.                  end.
end.
define variable vss-include-info16 as character format "x(65)" no-undo initial "@(#)$Workfile$ $Revision$".
define stream dirstream .
procedure waitp :
define input parameter p-auto as logical no-undo .
define input parameter fname           as character no-undo .
define input parameter mess            as character no-undo .
define input parameter btn-mess-start  as character no-undo .
define input parameter mess-auto-end   as character no-undo .
define input parameter btn-mess-end    as character no-undo .
define input parameter p-waiting       as integer   no-undo .
define variable v-start-time as int64   no-undo .
define variable v-exec-time as integer no-undo .
define variable v-exec-time0 as integer no-undo .
define variable v-file-name-del as character no-undo .
define variable v-dir-name as character no-undo .
define variable v-fn-add-mask as character no-undo .
define variable v-elapsed-time as integer no-undo .
define variable v-start-dir-watch-time as int64   no-undo .
define variable v-appear as logical no-undo .
  do
  on error undo, return error
  :
    if p-auto then do:
      assign
      v-file-name-del = entry(1, fname, chr(4))
      v-dir-name      = (if num-entries(fname, chr(4)) = 3
                        and v-file-name-del = "":U
                        then entry(2, fname, chr(4))
                        else "":U)
      v-fn-add-mask = (if num-entries(fname, chr(4)) = 3
                      and v-file-name-del = "":U
                      then entry(3, fname, chr(4))
                      else "":U)
      v-fn-add-mask = (if v-dir-name <> "":U and v-fn-add-mask = "":U
                      then "*.*"
                      else v-fn-add-mask)
      .
      assign
        v-start-time = etime
      .
      run show-counter in p-log-handle.
      run write-counter in p-log-handle ( input btn-mess-start ).
      run write-log-and-file in p-log-handle (
            input 1
          , input log-file-name
          , input 1
          , input mess).
      do while true
      :
        assign
          v-exec-time = (etime - v-start-time) / 1000
        .
        run show-counter in p-log-handle .
        if v-exec-time0 <> v-exec-time then
        run write-counter in p-log-handle (substitute("Время ожидания &1", string(v-exec-time, "HH:MM:SS"))).
        assign
        v-exec-time0 =  v-exec-time.
        if v-exec-time >= p-waiting then do:
          if v-file-name-del  <> ""
          or v-dir-name <> "":u
          then do:
            run write-log-and-file in p-log-handle (
                  input 1
                , input log-file-name
                , input 1
                , input substitute("&1"
                                  , mess-auto-end
                                  )).
            run hide-counter in p-log-handle .
            return .
          end.
          if v-dir-name = "":U then do:
            run hide-counter in p-log-handle .
            return .
          end.
        end.
        if v-file-name-del <> "" then do:
          if search(v-file-name-del) = ?
          then do:
            run hide-counter in p-log-handle .
            return .
          end.
        end.
        if v-dir-name <> "":U
        and v-exec-time > minimum(p-waiting / 4, 15)
        and (v-start-dir-watch-time = 0
            or
            (etime  - v-start-dir-watch-time) > v-elapsed-time * 10
            )
        then do:
          assign
          v-start-dir-watch-time = etime.
          run proc-read-dir in this-procedure (
                                              input v-dir-name
                                              ,input v-fn-add-mask
                                              ,output v-elapsed-time
                                              ,output v-appear
                                              ) no-error .
          if error-status:error then do:
            return.
          end.
          if v-appear then return.
        end.
      end.
    end.
    else do:
      run str/waitp.w (
                   input fname
                 , input mess
                 , input btn-mess-start
                 , input btn-mess-end
                 , input p-waiting
                  ) no-error .
      if error-status:error then return error .
    end.
  end.
end procedure.
procedure waitpxml :
define input parameter p-auto as logical no-undo .
define input parameter fname-out       as character no-undo .
define input parameter fname-in        as character no-undo .
define input parameter mess            as character no-undo .
define input parameter btn-mess-start  as character no-undo .
define input parameter btn-mess-end    as character no-undo .
define input parameter mess-continue-waiting as character no-undo .
define input parameter p-waiting       as integer   no-undo .
  define variable v-start-time as int64     no-undo .
  define variable v-exec-time as integer no-undo .
  define variable v-exec-time0 as integer no-undo .
  define variable v-continue-waiting as logical no-undo .
  do
  on error undo, return error
  :
    if p-auto then do:
      assign
        v-start-time = etime
      .
      run show-counter in p-log-handle.
      run write-counter in p-log-handle ( input btn-mess-start ).
      run write-log-and-file in p-log-handle (
            input 1
          , input log-file-name
          , input 1
          , input mess).
      do while true
      :
        assign
          v-exec-time = (etime - v-start-time) / 1000
        .
        run show-counter in p-log-handle .
        if v-exec-time0 <> v-exec-time then
        run write-counter in p-log-handle (substitute("Время ожидания &1", string(v-exec-time, "HH:MM:SS"))).
        assign
        v-exec-time0 =  v-exec-time.
        if v-exec-time >= p-waiting
        and not v-continue-waiting
        then do:
          if fname-out <> "" then do:
            run write-log-and-file in p-log-handle (
                  input 1
                , input log-file-name
                , input 1
                , input substitute("------------------------- &1&1------------------------- &2"
                                  , chr(10)
                                  , (if p-auto then 'Касса не ответила.' else btn-mess-end)
                                  )).
            return .
          end.
          else do:
            run hide-counter in p-log-handle .
            return .
          end.
        end.
        if fname-out <> "" then do:
          if search(fname-out) = ?
          then do:
            run hide-counter in p-log-handle .
            return .
          end.
          else do:
            if search(fname-in) <> ? then do:
                assign
                v-continue-waiting = yes
                .
            end.
          end.
        end.
      end.
    end.
    else do:
      run str/waitpxml.w (
                   input fname-out
                 , input fname-in
                 , input mess
                 , input btn-mess-start
                 , input btn-mess-end
                 , input mess-continue-waiting
                 , input p-waiting
                  ) no-error .
      if error-status:error then return error .
    end.
  end.
end procedure.
define variable vss-include-info17 as character format "x(65)" no-undo initial "@(#)$Workfile$ $Revision$".
PROCEDURE proc-read-dir :
DEFINE INPUT PARAMETER p-dir-name AS CHARACTER NO-UNDO.
DEFINE INPUT PARAMETER p-fn-add-mask AS CHARACTER NO-UNDO.
DEFINE output PARAMETER p-elapsed-time AS INTEGER NO-UNDO.
DEFINE output PARAMETER p-appear AS logical NO-UNDO.
define variable v-start-time as int64   no-undo.
define variable file as character no-undo.
define variable path as character no-undo.
define variable atr  as character no-undo.
define variable v-ext-split as integer   no-undo .
define variable v-ext-split-mask as integer   no-undo .
define variable v-file-name-no-ext as character no-undo .
define variable v-file-name-ext as character no-undo .
define variable v-mask-no-ext as character no-undo .
define variable v-mask-ext as character no-undo .
assign
v-start-time = etime.
input stream DirStream from os-dir (p-dir-name) .
REPEAT :
  import stream DirStream file path atr.
  if can-do( "f", atr )    then do:
    if file matches p-fn-add-mask then do:
      p-appear = yes.
      leave.
    end.
    assign
    v-ext-split = r-index(file, '.':u)
    v-ext-split-mask = r-index(p-fn-add-mask, '.':u)
    .
    if v-ext-split > 0 then do:
      assign
        v-file-name-no-ext = substring(file, 1, v-ext-split - 1)
        v-file-name-ext    = substring(file, v-ext-split + 1)
      .
    end.
    else do:
      assign
        v-file-name-no-ext = file
        v-file-name-ext    = ""
      .
    end.
    if v-ext-split-mask > 0 then do:
      assign
        v-mask-no-ext = substring(p-fn-add-mask, 1, v-ext-split-mask - 1)
        v-mask-ext    = substring(p-fn-add-mask, v-ext-split-mask + 1)
      .
    end.
    else do:
      assign
        v-mask-no-ext = p-fn-add-mask
        v-mask-ext    = ""
      .
    end.
    if v-file-name-no-ext matches v-mask-no-ext
    and v-file-name-ext matches v-mask-ext
    then do:
      p-appear = yes.
      leave.
    end.
  end.
END.
assign
p-elapsed-time = etime - v-start-time.
END PROCEDURE.
DEFINE VARIABLE var-found-not-remote  as logical no-undo .
DEFINE VARIABLE var-spl-suffix as character no-undo .
DEFINE VARIABLE var-spl-suffix-tmp as character no-undo .
define variable v-host-code like ub.sysconf.host-code no-undo .
define variable glog as logical no-undo .
if TRANSACTION then do:
  run write-log-and-file in p-log-handle (
        input 1
      , input log-file-name
      , input 1
      , input substitute("&1 &2 &3 Обратитесь к администратору системы&4" +
                         "Необходимо проверить, не включены ли одновременно настройки:&4" +
                         "<Значение цены в продаже брать из прайс-листа> = yes и&4" +
                         "<Тип автопереоценки> = before-margin, - это недопустимо."
                         , vss-workfile
                         , vss-revision
                         , vss-description
                         , chr(10)
                         )).
  assign
  v-view-log = yes.
  if p-auto = 0 then do:
define variable vss-include-info18 as character format "x(65)" no-undo initial "@(#)$Workfile$ $Revision$".
if v-view-log
and not g#news
and not g#auto
then do:
  message
  substitute('!!!При приеме информации с касс &1&2 произошли ошибки!!!'                                   ,p-obj-type                                                                                 ,p-obj-code)  skip
  "!!!Внимательно прочитайте Log-file!!"
  view-as alert-box error .
     define variable v-user-action19   as character no-undo .
  define variable v-printed19       as logical   no-undo .
  run gbl/prnfilen.w
    (input  (substitute('!!!При приеме информации с касс &1&2 произошли ошибки!!!'                                   ,p-obj-type                                                                                 ,p-obj-code))
    ,input  0
    ,input  (string("./":U) + 'get-chkf.log')
    ,input  7
    ,output v-user-action19
    ,output v-printed19
    ) .
end.
if v-view-log = true
and (g#news
or g#auto)
and valid-handle(p-parent-handle) and lookup("cb_set-view-log", p-parent-handle:internal-entries) > 0
then do:
   run cb_set-view-log in p-parent-handle ( input yes).
end.
if not v-view-log and search("cdviewlg_do-not-delete-log-file.txt") = ? then do:
  OS-DELETE value(string("./":U) + 'get-chkf.log').
end.
                        return "error":U.                  end.
end.
for each thbjattr_thbj-attr:
  delete thbjattr_thbj-attr.
end.
assign
v-tth = buffer thbjattr_thbj-attr:table-handle .
run adm/shattri.p (
      input "get":U
    ,input  '':U
    ,input  0
    ,input  'gds-ref':U
    ,input  "":U
    ,output v-value-character
    ,output v-value-date
    ,output v-value-decimal
    ,output v-value-integer
    ,output v-value-logical
    ,output v-param-type
    ,INPUT-OUTPUT table-handle v-tth
    ) no-error .
IF error-status:error then do:
  delete object v-tth.
  define variable v-disp-msg as character no-undo.
  v-disp-msg = substitute("Ошибка при получении опций работы со справочником товаров:&1&2 &3"
            , chr(10)
            , error-status:get-message(1)
            , return-value ) .
  message v-disp-msg view-as alert-box error .
  run write-log-and-file in p-log-handle (
        input 1
      , input log-file-name
      , input 1
      , input v-disp-msg).
  assign
  v-view-log = yes.
  undo, return .
end.
for each thbjattr_thbj-attr  where
        thbjattr_thbj-attr.obj-type = '':U
    and thbjattr_thbj-attr.obj-code = 0
    and thbjattr_thbj-attr.upper-prop-code = 'gds-ref':U
:
  case thbjattr_thbj-attr.prop-code:
    when 'unq-artc':U then do :
      unq-artc = thbjattr_thbj-attr.property-value-logical.
    end.
  end case.
end.
define buffer get-chk-lock_batchprocess  for ub.batchprocess .
define variable vss-include-info20 as character format "x(65)" no-undo initial "@(#)$Workfile$ $Revision$".
if (valid-handle(g#library) <> true) then do:   run gbl/library.p persistent no-error .   if error-status :error or (valid-handle(g#library) <> true) then do:     message       "Error starting library.p" skip       g#library skip       g#library :type skip       g#library :file-name skip       error-status :get-message(1) skip       return-value skip       view-as alert-box error .     stop .   end. end. run hostcode in g#library
  (input  p-obj-type
  ,input  p-obj-code
  ,output v-host-code
  )  .
define variable vss-include-info21 as character format "x(65)" no-undo initial "@(#)$Workfile$ $Revision$".
define variable v-param-type21 as character no-undo .
define variable v-value-character21 as character no-undo .
define variable v-value-date21 as date no-undo .
define variable v-value-decimal21 as decimal no-undo .
define variable v-value-integer21 as INTEGER no-undo .
define variable v-value-logical21 AS LOGICAL no-undo .
define variable v-tth21 as handle no-undo .
define variable hnum21 as logical no-undo .
run adm/shattri.p (
    input "get":U
    ,input  'орг':U
    ,input  v-host-code
    ,input  'get-chk':U
    ,input  'hnum':U
    ,output v-value-character21
    ,output v-value-date21
    ,output v-value-decimal21
    ,output v-value-integer21
    ,output v-value-logical21
    ,output v-param-type21
    ,INPUT-OUTPUT table-handle v-tth21
    ) no-error .
IF not error-status:error then  do:
  assign
  hnum21 = v-value-logical21
  .
end.
delete object v-tth21.
v-lock-global = hnum21.
define variable v-r-m as character no-undo .
run gbl/lock-prc.p
    (input 'gchk':U
    ,input (if v-lock-global then 0 else p-obj-code)    ,input 0
    ,input 0
    ,input (if v-lock-global then "" else p-obj-type)
    ,input ""
    ,input ""
    ,input (
            (if v-lock-global then "" else "Код объекта") + ",,," +
            (if v-lock-global then "" else "Тип объекта") +  ",,,Почта с касс"
           )
    ,input no
    ,buffer get-chk-lock_batchprocess
    ) no-error .
  if error-status :error then do:
  assign
  v-r-m = return-value .
run writelog in p-log-handle (
      input log-file-name
    , input 0
    , input  "&Dline"
                                  ).
run write-log-and-file in p-log-handle (
      input 1
    , input log-file-name
    , input 1
    , input substitute( "В данный момент уже читается почта с касс &1&2&3&4"
                        , p-obj-type
                        , p-obj-code
                        , chr(10)
                        , v-r-m
                      )
                                  ).
run writelog in p-log-handle (
      input log-file-name
    , input 0
    , input  "&Dline"
                                  ).
   undo, return .
end.
run writelog in p-log-handle (
      input log-file-name
    , input 0
    , input  "&Dline"
                                  ).
run adm/shattri.p (
    input "get":U
    ,input  p-obj-type
    ,input  p-obj-code
    ,input  'get-chk':U
    ,input  'no-get-chk':U
    ,output v-value-character
    ,output v-value-date
    ,output v-value-decimal
    ,output v-value-integer
    ,output v-value-logical
    ,output v-param-type
    ,INPUT-OUTPUT table-handle v-tth
    ) no-error .
assign
v-no-get-chk = v-value-logical
no-error .
if v-no-get-chk then do:
  run write-log-and-file in p-log-handle (
        input 1
      , input log-file-name
      , input 1
      , input substitute( "Согласно настроечным параметрам НЕТ приема чеков в &1&2!!!&3"
                          , p-obj-type
                          , p-obj-code
                          , chr(10)
                        )
                                    ).
   return.
end.
run write-log-and-file in p-log-handle (
      input 1
    , input log-file-name
    , input 1
    , input substitute( "&1 &2&3"
                        , (if p-remote = 1 then "Запрос на удаленные кассы" else "Прием данных с касс")
                        , p-obj-type
                        , p-obj-code
                      )
                                  ).
define variable v-cd-prfx as character no-undo .
define variable v-spl-obj-cash-name as character no-undo .
define variable vss-include-info22 as character format "x(65)" no-undo initial "@(#)$Workfile$ $Revision$".
define variable v-param-type22 as character no-undo .
define variable v-value-date22 as date no-undo .
define variable v-value-decimal22 as decimal no-undo .
define variable v-value-integer22 as INTEGER no-undo .
define variable v-value-logical22 AS LOGICAL no-undo .
define variable v-tth22 as handle no-undo .
run adm/shattri.p (
    input "get":U
    ,input  p-obj-type
    ,input  p-obj-code
    ,input  'cd-sending':U
    ,input  'dflt-cd':U
    ,output dflt-cd
    ,output v-value-date22
    ,output v-value-decimal22
    ,output v-value-integer22
    ,output v-value-logical22
    ,output v-param-type22
    ,INPUT-OUTPUT table-handle v-tth22
    ) no-error .
delete object v-tth22 no-error.
_cash-desk:
FOR EACH ub.cash-desk NO-LOCK WHERE
         ub.cash-desk.db-num = g#db-num and
         ub.cash-desk.obj-code = p-obj-code AND
         ub.cash-desk.cash-on
BREAK
By ub.cash-desk.pos-type
with frame a :
  IF FIRST-OF(ub.cash-desk.pos-type) then do:
    v-index = index(p-other, ub.cash-desk.pos-type + '=').
    if v-index > 0 then do:
      assign
      v-spec-command  = substring(p-other, v-index)
      v-index = index(v-spec-command , chr(4))
      v-spec-command  = if v-index > 0
                        then substring(v-spec-command , 1, v-index - 1)
                        else v-spec-command
      v-spec-command = replace(v-spec-command, cash-desk.pos-type + '=', '':U)
      .
    end.
    else do:
      v-spec-command = '':U.
    end.
    CASE cash-desk.pos-type:
      when 'MAGIA-XML':U then do:
        assign
        v-cd-prfx = 'magia':U
        .
      end.
      when 'IBM-XML':U then do:
        assign
        v-cd-prfx = 'IBM-XML':U
        v-param-prfx = 'ibm':U
        .
      end.
      when 'IBM':U then do:
        assign
        v-cd-prfx = 'IBM':U
        v-param-prfx = 'ibm':U
        .
      end.
      when 'Emulator-NKT-IBM':U then do:
        assign
        v-cd-prfx = 'NKT-IBM':U
        v-param-prfx = 'ibm':U
        .
      end.
      when 'NCR-GM':U then do:
        assign
        v-cd-prfx = 'ncr-gm':U
        .
      end.
      when 'NCR-AS@R':U then do:
        assign
        v-cd-prfx = 'ncr-as-r':U
        .
      end.
      when 'r-keeper':U then do:
        assign
        v-cd-prfx = 'r-keeper':U
        .
      end.
      when 'MARIA':U then do:
        assign
        v-cd-prfx = 'maria':U
        v-param-prfx = 'maria':U
        .
      end.
      when 'Autotank':U then do:
        assign
        v-cd-prfx = 'autotank':U
        v-param-prfx = 'autotank':U
        .
      end.
    END CASE.
    CASE cash-desk.pos-type :
      when 'IBM':U
      or
      when 'IBM-XML':U
      or
      when 'MAGIA-XML':U
      or
      when 'Emulator-NKT-IBM':U
      or
      when 'Autotank':U
      then  do:
        run str/get-inis.p (
                         input p-obj-type
                       , input p-obj-code
                       , input cash-desk.pos-type
                       , input cash-desk.remote
                       , input "get":U
                       , output out
                       , output out2
                       , output in_
                       , output spl
                       , output sav
                       , output v-remote
                       )  no-error .
        if error-status:error then do:
          run write-log-and-file in p-log-handle (
                input 1
              , input log-file-name
              , input 1
              , input substitute(
                                "!!!Не удалось получить настройки для  POS типа &1 для маг&2 из ini-файла:&3&4 &5"
                                , cash-desk.pos-type
                                , p-obj-code
                                , chr(10)
                                , error-status:get-message(1)
                                , return-value
                                )).
          assign
          v-view-log = yes.
          if p-auto = 0 then do:
define variable vss-include-info23 as character format "x(65)" no-undo initial "@(#)$Workfile$ $Revision$".
if v-view-log
and not g#news
and not g#auto
then do:
  message
  substitute('!!!При приеме информации с касс &1&2 произошли ошибки!!!'                                   ,p-obj-type                                                                                 ,p-obj-code)  skip
  "!!!Внимательно прочитайте Log-file!!"
  view-as alert-box error .
     define variable v-user-action24   as character no-undo .
  define variable v-printed24       as logical   no-undo .
  run gbl/prnfilen.w
    (input  (substitute('!!!При приеме информации с касс &1&2 произошли ошибки!!!'                                   ,p-obj-type                                                                                 ,p-obj-code))
    ,input  0
    ,input  (string("./":U) + 'get-chkf.log')
    ,input  7
    ,output v-user-action24
    ,output v-printed24
    ) .
end.
if v-view-log = true
and (g#news
or g#auto)
and valid-handle(p-parent-handle) and lookup("cb_set-view-log", p-parent-handle:internal-entries) > 0
then do:
   run cb_set-view-log in p-parent-handle ( input yes).
end.
if not v-view-log and search("cdviewlg_do-not-delete-log-file.txt") = ? then do:
  OS-DELETE value(string("./":U) + 'get-chkf.log').
end.
                        return "error":U.                  end.
          else undo,  return "error".
        end.
        if cash-desk.pos-type = 'MAGIA-XML':U then do:
          assign
          kassa-rub-code = 0
          ibmgroup = no
          ibmspool = "3"
          .
        end.
        else do:
          define variable v-effective-pos-type as character no-undo .
          v-effective-pos-type =  (if (cash-desk.pos-type = 'IBM':U
                                      or
                                      cash-desk.pos-type = 'Emulator-NKT-IBM':U)
                                  then 'cd-type-ibm':U
                                  else 'cd-type-IBM-XML':U
                                  ).
          run adm/shattri.p (
              input "get":U
              ,input  p-obj-type
              ,input  p-obj-code
              ,input  v-effective-pos-type
              ,input  '':U
              ,output v-value-character
              ,output v-value-date
              ,output v-value-decimal
              ,output v-value-integer
              ,output v-value-logical
              ,output v-param-type
              ,INPUT-OUTPUT table-handle v-tth
              ) no-error .
          IF error-status:error then do:
            assign
            v-mes =  substitute(
                                  "Не удалось получить настройки для  POS типа &1 для маг&2"
                                  , cash-desk.pos-type
                                  , p-obj-code).
            run write-log-and-file in p-log-handle (
              input 1
            , input log-file-name
            , input 1
            , input v-mes).
            v-view-log = yes.
            undo, return error v-mes.
          end.
          for each thbjattr_thbj-attr where
                  thbjattr_thbj-attr.obj-type = p-obj-type
              and thbjattr_thbj-attr.obj-code = p-obj-code
              and thbjattr_thbj-attr.upper-prop-code =  v-effective-pos-type
          on error undo, return error :
            case thbjattr_thbj-attr.prop-code :
              when 'ibmgroup':U then do:
                assign
                ibmgroup = thbjattr_thbj-attr.property-value-logical.
              end.
              when 'ibmrubc':U
              or when 'ibmrubc':U then do:
                kassa-rub-code = thbjattr_thbj-attr.property-value-integer.
              end.
              when 'specgrp':U
              or when 'specgrp':U then do:
                specgrp = thbjattr_thbj-attr.property-value-character.
              end.
              when 'ibmspool':U then do:
                if cash-desk.pos-type = 'IBM':U
                or cash-desk.pos-type = 'Emulator-NKT-IBM':U
                then do:
                  assign
                  ibmspool = string(thbjattr_thbj-attr.property-value-integer).
                end.
              end.
              when 'cash-pay-list':U then do:
              end.
            end case.
          end.
          if cash-desk.pos-type = 'IBM-XML':U
          and entry(1, v-spec-command) = "version" then do:
            define variable v-field-list as character no-undo .
            define variable v-value-list as character no-undo .
            define variable v-pos-type as character no-undo .
            define variable v-cash-num as integer no-undo init ?.
            run gen-key-fv in this-procedure ( input replace(v-spec-command, "version" + chr(44), '')
                                              ,output v-field-list
                                              ,output v-value-list
                                              ).
            assign
            v-pos-type = entry(lookup("pos-type"
                                      , v-field-list
                                      , chr(3))
                                , v-value-list, chr(3))
            v-cash-num = integer(entry(lookup("cash-num"
                                              , v-field-list
                                              , chr(3))
                                        , v-value-list, chr(3))).
          end.
        end.
        assign
        var-found-not-remote = no
        .
        if entry(1, v-spec-command) ne "version"
        then do:
           run str/get-tran-fuel.p(parparentproc,
                                   p-parent-handle,
                                   p-log-handle,
                                   log-file-name,
                                   p-obj-type,
                                   p-obj-code,
                                   output v-value-logical) no-error.
           if error-status:error then do:
              run write-log-and-file in p-log-handle (
                           input 1
                         , input log-file-name
                         , input 1
                         , input return-value).
           end.
        end.
        run str/get-chk-slips.p(parparentproc,
                                p-parent-handle,
                                p-log-handle,
                                log-file-name,
                                p-obj-type,
                                p-obj-code,
                                output v-value-logical) no-error.
        if error-status:error then do:
           run write-log-and-file in p-log-handle (
                        input 1
                      , input log-file-name
                      , input 1
                      , input return-value).
        end.
        if p-shft-close = 1 and
          (cash-desk.pos-type = 'IBM-XML':U or
           cash-desk.pos-type = 'Autotank':U) then do:
                    run str/get-chk-report.p(parparentproc,
                        p-parent-handle,
                        p-log-handle,
                        log-file-name,
                        p-obj-type,
                        p-obj-code,
                        cash-desk.pos-type,
                        output v-value-logical) no-error.
                    if error-status:error then
                    do:
                        run write-log-and-file in p-log-handle (
                            input 1
                            , input log-file-name
                            , input 1
                            , input return-value).
                    end.
        end.
        _ibm-cash-desk:
        FOR EACH for-cash-desk NO-LOCK WHERE
                for-cash-desk.db-num = g#db-num and
                for-cash-desk.pos-type = cash-desk.pos-type AND
                for-cash-desk.obj-code = p-obj-code AND
                for-cash-desk.cash-on = yes :
          if for-cash-desk.autonomy = integer('2':U)
          and for-cash-desk.pos-type <> 'Autotank':U
          then next _ibm-cash-desk.
          if for-cash-desk.autonomy = integer('1':U)
          and for-cash-desk.pos-type = 'Autotank':U
          then next _ibm-cash-desk.
          if v-cash-num <> ? and
          not (for-cash-desk.cash-num = v-cash-num
               and for-cash-desk.pos-type = v-pos-type)
          then next.
          if for-cash-desk.remote = 1 then do:
            if p-remote = 0 then NEXT _ibm-cash-desk.
            assign
            v-spl-obj-cash-name = string(for-cash-desk.obj-code, "99999") + "-":U +
                             trim(string(for-cash-desk.cash-num, ">999"))
            v-dir-remote-tmp = v-remote + "tmp":U
            v-dir-remote =  v-remote + "out":U + v-spl-obj-cash-name
            .
            run gbl/dir-cre.p ( input v-dir-remote-tmp) no-error .
            if error-status:error then do:
              run write-log-and-file in p-log-handle (
                    input 1
                  , input log-file-name
                  , input 1
                  , input substitute(
                                    "!!!Каталог &1 для отсылки запроса на удаленную кассу &2 маг&3 не найден&4" +
                                    "и/или попытка его создания не удалась:&4 &5 &6"
                                    , v-dir-remote-tmp
                                    , for-cash-desk.cash-num
                                    , p-obj-code
                                    , chr(10)
                                    , error-status:get-message(1)
                                    , return-value
                                    )).
              assign
              v-view-log = yes.
              NEXT _ibm-cash-desk.
            end.
            assign
            var-spl-suffix = v-dir-remote + chr(47) +
                            "spl":U + v-spl-obj-cash-name
            var-spl-suffix-tmp = v-dir-remote-tmp + chr(47) +
                            "spl":U + v-spl-obj-cash-name
            .
          end.
          else do:
            if p-remote = 1  then NEXT _ibm-cash-desk.
            assign
            v-spl-obj-cash-name = string(for-cash-desk.obj-code, "99999") + "-":U + trim(string(for-cash-desk.cash-num, ">999"))
            var-spl-suffix = "spl":U  + v-spl-obj-cash-name
            var-spl-suffix-tmp = "spl":U  + v-spl-obj-cash-name
            .
          end.
          if (p-remote = 0 and Not for-cash-desk.remote = 1) or
              (p-remote = 1 and for-cash-desk.remote = 1 )  then do:
            if cash-desk.pos-type = 'IBM':U
            or cash-desk.pos-type = 'Emulator-NKT-IBM':U
            then do:
              if search( (if for-cash-desk.remote = 1 then "":U else out) + var-spl-suffix-tmp + '.dat':U ) = ? then  do:
                output to value( (if for-cash-desk.remote = 1 then "":U else out) + var-spl-suffix-tmp + '.dat':U ) convert target "ibm866".
                put unformatted '<' spl '>'.
                output close.
              end.
              else do:
                run write-log-and-file in p-log-handle (
                      input 1
                    , input log-file-name
                    , input 1
                    , input substitute(
                                      "!!!Не могу отправить запрос на кассу &1 маг&2 по адресу &3&4" +
                                      "Возможно, в каталоге &5&4" +
                                      "остались файлы spl*.adr и spl*.dat&4" +
                                      "предыдущего недошедшего до кассы запроса - УДАЛЯЮТСЯ..."
                                      , for-cash-desk.cash-num
                                      , p-obj-code
                                      , for-cash-desk.addr-path
                                      , chr(10)
                                      , ( if for-cash-desk.remote = 1 then v-dir-remote-tmp else out)
                                      )).
                assign
                v-view-log = yes.
                OS-DELETE value( (if for-cash-desk.remote = 1 then "":U else out) + var-spl-suffix-tmp + '.adr':U ) .
                OS-DELETE value( (if for-cash-desk.remote = 1 then "":U else out) + var-spl-suffix-tmp + '.ad0':U ) .
                OS-DELETE value( (if for-cash-desk.remote = 1 then "":U else out) + var-spl-suffix-tmp + '.dat':U ) .
                output to value( (if for-cash-desk.remote = 1 then "":U else out) + var-spl-suffix-tmp + '.dat':U ) convert target "ibm866".
                put unformatted '<' spl '>'.
                output close.
              end.
              output to value( (if for-cash-desk.remote = 1 then "":U else out) + var-spl-suffix-tmp + '.ad0':U ) convert target "ibm866".
              put ' ' skip(1).
              put unformatted '  ' for-cash-desk.addr-path ' spool' skip.
              output close.
              OS-RENAME
              VALUE((if for-cash-desk.remote = 1 then "":U else out) + var-spl-suffix-tmp + '.ad0':U)
              VALUE((if for-cash-desk.remote = 1 then "":U else out) + var-spl-suffix-tmp + '.adr':U).
              os-er = OS-ERROR.
              if os-er <> 0 then do:
                run write-log-and-file in p-log-handle (
                      input 1
                    , input log-file-name
                    , input 1
                    , input substitute(
                                      "!!!Ошибки при записи файлов запроса на кассу &1 маг&2 по адресу &3&4" +
                                      "Ошибки в работе локальной сети или нарушение прав доступа!"
                                      , for-cash-desk.cash-num
                                      , p-obj-code
                                      , ((if for-cash-desk.remote = 1 then "":U else out) + var-spl-suffix-tmp + '.adr':U)
                                      , chr(10)
                                      )).
                assign
                v-view-log = yes.
                return error.
              end.
              if for-cash-desk.remote = 1 then do:
                run gbl/dir-cre.p ( input v-dir-remote) no-error .
                if error-status:error then do:
                  run write-log-and-file in p-log-handle (
                        input 1
                      , input log-file-name
                      , input 1
                      , input substitute(
                                        "!!!Каталог &1 для отсылки запроса на удаленную кассу &2 маг&3 не найден&4" +
                                        "и/или попытка его создания не удалась:&4 &5 &6"
                                        , v-dir-remote
                                        , for-cash-desk.cash-num
                                        , p-obj-code
                                        , chr(10)
                                        , error-status:get-message(1)
                                        , return-value
                                        )).
                  assign
                  v-view-log = yes.
                  NEXT _ibm-cash-desk.
                end.
                OS-RENAME
                VALUE(var-spl-suffix-tmp + '.adr':U)
                VALUE(var-spl-suffix + '.adr':U).
                OS-RENAME
                VALUE(var-spl-suffix-tmp + '.dat':U)
                VALUE(var-spl-suffix + '.dat':U).
              end.
              else do:
                assign
                var-found-not-remote = yes
                .
                RUN waitp in this-procedure (
                    input p-auto
                    ,input (out + var-spl-suffix + '.dat':U)
                    ,input 'Запрос на чтение данных с кассы ' + for-cash-desk.addr-path
                    ,input ' Подождите 15 сек '
                    ,input 'Касса не ответила.'
                    ,input 'Касса не ответила. Если Вы уверены, что с ней нет связи нажмите кнопку!'
                    ,input 15) NO-ERROR .
                if error-status:error then do:
                  nEXT _IBM-CASH-DESK.
                end.
              end.
            end.
            else do:
              run xml-cd-filename in this-procedure (
                                                        input out
                                                       ,output v-xml-file-name
                                                       ,output v-xml-file-name-path
                                                       ,output v-log-file-name
                                                       ,output v-locked
                                                       ).
                assign
                v-obj-list = 'маг':U + string(for-cash-desk.obj-code)
                .
              run cur-time in this-procedure(output v-today-date, output v-today-time).
              if cash-desk.pos-type = 'MAGIA-XML':U then do:
                 run xml-cd-write-header in this-procedure (
                      input v-xml-file-name
                    , input v-xml-file-name-path
                    , input "spool":U
                    , input "14.0 " + replace( vss-revision + vss-date, "$", " " )
                    , input v-obj-list
                    , input (v-obj-list + "_":U + "касса" + string(for-cash-desk.cash-num))
                    , no
                ).
              output stream stmxmlout to value( v-xml-file-name-path + "xm1" ) convert target "1251" append.
                run get-last-check-date-time in this-procedure (
                                                                          input g#db-num
                                                                          ,input for-cash-desk.obj-code
                                                                          ,input for-cash-desk.pos-type
                                                                          ,input for-cash-desk.cash-num
                                                                          ,output v-date
                                                                          ,output v-time) no-error.
                if error-status:error then do:
                  run write-log-and-file in p-log-handle (
                        input 1
                      , input log-file-name
                      , input 1
                      , input substitute(
                                        "!!!Ошибка при получении данных о последнм принятом чеке по кассе &1 &2&3:&4" +
                                        "&5 &6!"
                                        , for-cash-desk.cash-num
                                        , 'маг':U
                                        , p-obj-code
                                        , chr(10)
                                        , error-status:get-message(1)
                                        , return-value
                                        )).
                  assign
                  v-view-log = yes.
                  assign
                  v-date = v-today-date - 10
                  v-time = v-today-time
                  .
                end.
                run bgelib-tag-open in this-procedure ( input 2, input "SpoolData", input "":U).
                run bgelib-tag-put in this-procedure ( input 3, input "SpoolStation":U, input string(for-cash-desk.cash-num), input 1 ).
                run bgelib-tag-put in this-procedure ( input 3, input "SpoolDateFrom":U,
                                                      input (Xml-CD-DatetoString (v-date) + chr(32)  + string(v-time, "HH:MM:SS":U)), input 1 ).
                run bgelib-tag-put in this-procedure ( input 3, input "SpoolDateTo":U,
                                                      input (Xml-CD-DatetoString (v-today-date + 2) + chr(32) + string(0, "HH:MM:SS":U)), input 1 ).
                run bgelib-tag-put in this-procedure ( input 3, input "SpoolCheckType":U,  string(0), input 1 ).
                run bgelib-tag-close in this-procedure ( input 2, input "SpoolData").
                run write-log-and-file in p-log-handle (
                      input 1
                    , input log-file-name
                    , input 1
                    , input substitute(
                                      "Запрашиваем чеки с &1 &2 по &3 &4"
                                      ,string(v-date, "99/99/9999")
                                      ,string(v-time, "HH:MM:SS")
                                      ,string(v-today-date + 2, "99/99/9999")
                                      ,string(0, "HH:MM:SS"))).
             output stream stmxmlout close.
              run xml-cd-write-footer in this-procedure ( input for-cash-desk.pos-type, input v-xml-file-name-path, input "spool":U ) no-error .
              if error-status:error then do:
                run write-log-and-file in p-log-handle (
                      input 1
                    , input log-file-name
                    , input 1
                    , input substitute(
                                      "!!!Ошибки при записи файлов запроса на кассу &1 маг&2 по адресу &3&4" +
                                      "Ошибки в работе локальной сети или нарушение прав доступа!"
                                      , for-cash-desk.cash-num
                                      , p-obj-code
                                      , v-xml-file-name-path
                                      , chr(10)
                                      )).
                assign
                v-view-log = yes.
                if p-auto = 0 then do:
define variable vss-include-info25 as character format "x(65)" no-undo initial "@(#)$Workfile$ $Revision$".
if v-view-log
and not g#news
and not g#auto
then do:
  message
  substitute('!!!При приеме информации с касс &1&2 произошли ошибки!!!'                                   ,p-obj-type                                                                                 ,p-obj-code)  skip
  "!!!Внимательно прочитайте Log-file!!"
  view-as alert-box error .
     define variable v-user-action26   as character no-undo .
  define variable v-printed26       as logical   no-undo .
  run gbl/prnfilen.w
    (input  (substitute('!!!При приеме информации с касс &1&2 произошли ошибки!!!'                                   ,p-obj-type                                                                                 ,p-obj-code))
    ,input  0
    ,input  (string("./":U) + 'get-chkf.log')
    ,input  7
    ,output v-user-action26
    ,output v-printed26
    ) .
end.
if v-view-log = true
and (g#news
or g#auto)
and valid-handle(p-parent-handle) and lookup("cb_set-view-log", p-parent-handle:internal-entries) > 0
then do:
   run cb_set-view-log in p-parent-handle ( input yes).
end.
if not v-view-log and search("cdviewlg_do-not-delete-log-file.txt") = ? then do:
  OS-DELETE value(string("./":U) + 'get-chkf.log').
end.
                        return "error":U.                  end.
                else undo,  return .
              end.
              end.
              else do:
                 define variable Mreq as longchar no-undo.
                 define variable hSAXWriter as handle no-undo.
                 define variable mReadBuffer as logical no-undo.
                 mReadBuffer = not objSrv:SystemSetting:GetCashCurl.
                 create sax-writer hSAXWriter.
                 if mReadBuffer
                 then
                    hSAXWriter:set-output-destination("longchar", Mreq) no-error.
                 else
                    hSAXWriter:set-output-destination("file"    , v-xml-file-name-path + 'xml':U) no-error.
                 hSAXWriter:formatted = true.
                 hSAXWriter:encoding = "windows-1251".
                 hSAXWriter:start-document() no-error.
                 define variable OS-time as character  no-undo.
                 OS-time =  string( ( today - date( "01/01/1996" ) ) * 24 * 3600 + time, ">>>>>>>>9" ).
                 hSAXWriter:start-element("spool") no-error.
                 hSAXWriter:insert-attribute("type",   "REQUEST")       no-error.
                 hSAXWriter:insert-attribute("id",     v-xml-file-name) no-error.
                 hSAXWriter:insert-attribute("from",   string(v-obj-list))      no-error.
                 hSAXWriter:insert-attribute("to",     (v-obj-list + "_":U + "касса" + string(for-cash-desk.cash-num))) no-error.
                 hSAXWriter:insert-attribute("tstamp", string(OS-time))     no-error.
                 if entry(1, v-spec-command) = "version" then do:
                 end.
                 else do:
                    run get-last-check-params in this-procedure (
                                                                               input g#db-num
                                                                               ,input for-cash-desk.obj-code
                                                                               ,input for-cash-desk.pos-type
                                                                               ,input for-cash-desk.cash-num
                                                                               ,output v-date
                                                                               ,output v-time
                                                                               ,output v-shift-num
                                                                               ,output v-z-count
                                                                               ,output v-chk-num
                                                                               ) no-error.
                    hSAXWriter:START-ELEMENT("Check").
                    hSAXWriter:insert-attribute("ctrl",   "READ")      no-error.
                    hSAXWriter:insert-attribute("id",     '>') no-error.
                    hSAXWriter:WRITE-data-ELEMENT("CDateFrom" , Xml-CD-DatetoString (v-date) + chr(32)  + string(v-time, "HH:MM:SS":U) ) no-error.
                    if error-status:error then do:
                       run write-log-and-file in p-log-handle (
                          input 1
                        , input log-file-name
                        , input 1
                        , input substitute(
                                          "!!!Ошибка при получении данных о последнем принятом чеке по кассе &1 &2&3:&4" +
                                          "&5 &6!"
                                          , for-cash-desk.cash-num
                                          , 'маг':U
                                          , p-obj-code
                                          , chr(10)
                                          , error-status:get-message(1)
                                          , return-value
                                          )).
                       v-view-log = yes.
                       assign
                          v-date = v-today-date - 10
                          v-time = v-today-time
                       .
                  end.
                  hSAXWriter:END-ELEMENT("Check" ).
                end.
                hSAXWriter:end-element("spool") no-error.
                hSAXWriter:end-document() no-error.
                if hSAXWriter:write-status = 7 then do:
                   delete object hSAXWriter no-error.
                   return error.
                end.
                delete object hSAXWriter no-error.
                run write-log-and-file in p-log-handle (
                      input 1
                    , input log-file-name
                    , input 1
                    , input substitute(
                                      if entry(1, v-spec-command) = "version"
                                      then "Запрашиваем версию кассы"
                                      else "Запрашиваем чеки с &1 &2"
                                      ,string(v-date, "99/99/9999")
                                      ,string(v-time, "HH:MM:SS"))).
              end.
              if for-cash-desk.remote = 1 then do:
                run gbl/dir-cre.p ( input v-dir-remote) no-error .
                if error-status:error then do:
                  run write-log-and-file in p-log-handle (
                        input 1
                      , input log-file-name
                      , input 1
                      , input substitute(
                                        "!!!Каталог &1 для отсылки запроса на удаленную кассу &2 маг&3 не найден&4" +
                                        "и/или попытка его создания не удалась:&4 &5 &6"
                                        , v-dir-remote
                                        , for-cash-desk.cash-num
                                        , p-obj-code
                                        , chr(10)
                                        , error-status:get-message(1)
                                        , return-value
                                        )).
                  assign
                  v-view-log = yes.
                  NEXT _ibm-cash-desk.
                end.
                OS-RENAME
                VALUE(v-xml-file-name-path + 'xml':U)
                VALUE(var-spl-suffix + '.xml':U).
              end.
              else do:
                assign
                var-found-not-remote = yes
                .
                if for-cash-desk.autonomy = integer('0':U)
                or (for-cash-desk.autonomy = integer('2':U)
                    and
                    for-cash-desk.pos-type = 'Autotank':U)
                then do:
                  if not v-podbor then do:
                    if not mReadBuffer
                    then do:
                       run str/post-xml.p
                         (
                          input parparentproc
                         ,input p-parent-handle
                         ,input p-log-handle
                         ,input g#news
                         ,input g#auto
                         ,input 'get'
                         ,input log-file-name
                         ,input (entry(1, for-cash-desk.addr-path, chr(4)) + '://' + entry(2, for-cash-desk.addr-path, chr(4)))
                         ,input (v-xml-file-name-path + 'xml':U)
                         ,input (replace(in_ + spl + "/" + v-xml-file-name, "/", "\" ) + ".xml")
                         ,input 30
                         ,input substitute('Чтение данных с кассы &1://&2'
                                           ,entry(1, for-cash-desk.addr-path, chr(4))
                                           ,entry(2, for-cash-desk.addr-path, chr(4))
                                         )
                         ) no-error .
                       if error-status:error
                       or return-value = "error" then do:
                         run write-log-and-file in p-log-handle (
                               input 1
                             , input log-file-name
                             , input 1
                             , input substitute( "!!!Касса &1 маг&2 не ответила:&3&4 &5"
                                                   ,for-cash-desk.cash-num
                                                   ,for-cash-desk.obj-code
                                                   , chr(10)
                                                   , error-status:get-message(1)
                                                   , return-value
                                               )
                                                               ).
                         assign
                         v-view-log = yes
                         .
                         nEXT _IBM-CASH-DESK.
                       end.
                    end.
                    else do:
                       run write-log-and-file in p-log-handle (
                               input 1
                             , input log-file-name
                             , input 1
                             , input substitute('Чтение данных с кассы &1://&2'
                                           ,entry(1, for-cash-desk.addr-path, chr(4))
                                           ,entry(2, for-cash-desk.addr-path, chr(4))
                                         )
                                                               ).
                       mWriteRespFile = replace(in_ + sav + "/" + v-xml-file-name, "/", "\" ) + ".xml_sckt".
                       run ConectSocet (entry(1,entry(2, for-cash-desk.addr-path, chr(4)),":"),
                                        entry(2,entry(2, for-cash-desk.addr-path, chr(4)),":"),
                                         "",
                                         Mreq,
                                         "xml",
                                         30,
                                         no,
                                         substitute ("Чтение данных с кассы &1. ",entry(2, for-cash-desk.addr-path, chr(4)))
                                         ).
                        if mWebResp eq ""
                        then do:
                           run write-log-and-file in p-log-handle (
                               input 1
                             , input log-file-name
                             , input 1
                             , input substitute( "!!!Касса &1 маг&2 не ответила:&3&4 &5"
                                                   ,for-cash-desk.cash-num
                                                   ,for-cash-desk.obj-code
                                                   , chr(10)
                                                   , OerrMsg
                                                   , return-value
                                               )
                                                               ).
                            assign
                            v-view-log = yes
                            .
                            nEXT _IBM-CASH-DESK.
                         end.
                         else do:
                            run write-log-and-file in p-log-handle (
                               input 1
                             , input log-file-name
                             , input 1
                             , input substitute('Время ожидания выполнения задания на кассе - &1 c',
                                           mSocetEndTime
                                         )
                                                               ).
                        end.
                    end.
                  end.
                end.
                else do:
                  RUN waitpxml in this-procedure (
                                input p-auto
                                ,input (v-xml-file-name-path + 'xml':U)
                                ,input (replace(in_ + spl + "/" + v-xml-file-name, "/", "\" ) + ".xml")
                                ,input 'Чтение данных с кассы ' + for-cash-desk.addr-path
                                ,input ' Подождите 15 сек '
                                ,input 'Касса не ответила. Если Вы уверены, что с ней нет связи нажмите кнопку!'
                                ,input 'Подождите: касса обрабатывает запрос'
                                ,input 15) NO-ERROR .
                  if error-status:error then do:
                    nEXT _IBM-CASH-DESK.
                  end.
                end.
              end.
            end.
          end.
        if p-remote = 1 then do:
          return.
        end.
        if not var-found-not-remote
        then do:
        end.
        else do:
          if (cash-desk.pos-type = 'IBM-XML':U
          and cash-desk.autonomy = integer('0':U))
          or (cash-desk.pos-type = 'Autotank':U
             and cash-desk.autonomy = integer('2':U))
          then do:
          end.
          else do:
            run waitp in this-procedure (
                        input p-auto
                        ,input (chr(4) + (in_ + spl) + chr(4) + "fl*")
                        ,input "Прием данных с кассы"
                        ,input substitute("Подождите &1 сек",  15)
                        ,input substitute("Подождите &1 сек",  15)
                        ,input substitute("Подождите &1 сек",  15)
                        ,input 15) no-error .
          end.
        end.
        run write-log-and-file in p-log-handle (
              input 1
            , input log-file-name
            , input 1
            , input substitute( "Данные касс &1 &2&3: спул-файлы: &4, архив: &5"
                                , cash-desk.pos-type
                                , p-obj-type
                                , p-obj-code
                                , (in_ + spl)
                                , (in_ + sav))
                                          ).
        if cash-desk.pos-type = 'IBM':U
        or cash-desk.pos-type = 'Emulator-NKT-IBM':U
        then do:
          run str/get-ibmf.p (
                         input parparentproc
                        ,input p-log-handle
                        ,input p-obj-type
                        ,input p-obj-code
                        ,input v-host-code
                        ,input cash-desk.pos-type
                        ,input in_
                        ,input spl
                        ,input (in_ + sav)
                        ,input v-spec-command
                        ,input-output v-view-log
                        ) no-error  .
          if return-value = "error":U then do:
            v-view-log = yes.
            undo, return .
          end.
          run str/get-ibmf.p (
                         input parparentproc
                        ,input p-log-handle
                        ,input p-obj-type
                        ,input p-obj-code
                        ,input v-host-code
                        ,input cash-desk.pos-type
                        ,input in_
                        ,input spl
                        ,input (in_ + sav)
                        ,input v-spec-command
                        ,input-output v-view-log
                        ) no-error .
          if return-value = "error":U then do:
            v-view-log = yes.
            if p-auto = 0 then do:
define variable vss-include-info27 as character format "x(65)" no-undo initial "@(#)$Workfile$ $Revision$".
if v-view-log
and not g#news
and not g#auto
then do:
  message
  substitute('!!!При приеме информации с касс &1&2 произошли ошибки!!!'                                   ,p-obj-type                                                                                 ,p-obj-code)  skip
  "!!!Внимательно прочитайте Log-file!!"
  view-as alert-box error .
     define variable v-user-action28   as character no-undo .
  define variable v-printed28       as logical   no-undo .
  run gbl/prnfilen.w
    (input  (substitute('!!!При приеме информации с касс &1&2 произошли ошибки!!!'                                   ,p-obj-type                                                                                 ,p-obj-code))
    ,input  0
    ,input  (string("./":U) + 'get-chkf.log')
    ,input  7
    ,output v-user-action28
    ,output v-printed28
    ) .
end.
if v-view-log = true
and (g#news
or g#auto)
and valid-handle(p-parent-handle) and lookup("cb_set-view-log", p-parent-handle:internal-entries) > 0
then do:
   run cb_set-view-log in p-parent-handle ( input yes).
end.
if not v-view-log and search("cdviewlg_do-not-delete-log-file.txt") = ? then do:
  OS-DELETE value(string("./":U) + 'get-chkf.log').
end.
                        return "error":U.                  end.
          end.
        end.
        else do:
          block-del:
          for each chk-doc where (chk-doc.obj-type eq p-obj-type
                             and chk-doc.obj-code eq p-obj-code
                             and chk-doc.pay-desk eq cash-desk.cash-num
                             and chk-doc.out-code  = ?)
                             or (chk-doc.obj-type eq p-obj-type
                             and chk-doc.obj-code eq p-obj-code
                             and chk-doc.pay-desk eq cash-desk.cash-num
                             and chk-doc.out-code  = ?):
             if     (chk-doc.chk-date eq v-date
                and chk-doc.chk-time  ge v-time)
                or   chk-doc.chk-date gt v-date
             then do:
                if chk-doc.office eq ?
                then do:
                   delete chk-doc.
                   next block-del.
                end.
                else do vi = 1 to num-entries(chk-doc.office):
                   if can-do('0,сум-ош,сер-ош,при-ош,опл-ош,скидка-ош,тов-ош,кол-ош,прт-ош':U,entry(vi,chk-doc.office))
                   then do:
                      delete chk-doc.
                      next block-del.
                   end.
                end.
             end.
          end.
          run str/getxibmf.p (
                         input parparentproc
                        ,input p-log-handle
                        ,input p-obj-type
                        ,input p-obj-code
                        ,input v-host-code
                        ,input in_
                        ,input spl
                        ,input (in_ + sav)
                        ,input cash-desk.pos-type
                        ,input (if (cash-desk.pos-type = 'IBM-XML':U
                                and cash-desk.autonomy = integer('0':U))
                                or (cash-desk.pos-type = 'Autotank':U
                                and cash-desk.autonomy = integer('2':U))
                                then "utf-8":U
                                else "windows-1251")
                        ,input log-file-name
                        ,input (if mReadBuffer then "readbuffer_" else "") +  "spool":U + (if p-other <> '':U then chr(4) + v-spec-command else '':U)
                        ,input
                          if mReadBuffer then mWebResp else
                                (if entry(1, v-spec-command) = "version"
                                and cash-desk.pos-type = 'IBM-XML':U
                                then v-xml-file-name-path
                                else "":U)
                        ,input-output v-view-log
                        ) no-error .
          if return-value = "error":U then do:
            assign
            v-view-log = yes.
            if p-auto = 0 then do:
define variable vss-include-info29 as character format "x(65)" no-undo initial "@(#)$Workfile$ $Revision$".
if v-view-log
and not g#news
and not g#auto
then do:
  message
  substitute('!!!При приеме информации с касс &1&2 произошли ошибки!!!'                                   ,p-obj-type                                                                                 ,p-obj-code)  skip
  "!!!Внимательно прочитайте Log-file!!"
  view-as alert-box error .
     define variable v-user-action30   as character no-undo .
  define variable v-printed30       as logical   no-undo .
  run gbl/prnfilen.w
    (input  (substitute('!!!При приеме информации с касс &1&2 произошли ошибки!!!'                                   ,p-obj-type                                                                                 ,p-obj-code))
    ,input  0
    ,input  (string("./":U) + 'get-chkf.log')
    ,input  7
    ,output v-user-action30
    ,output v-printed30
    ) .
end.
if v-view-log = true
and (g#news
or g#auto)
and valid-handle(p-parent-handle) and lookup("cb_set-view-log", p-parent-handle:internal-entries) > 0
then do:
   run cb_set-view-log in p-parent-handle ( input yes).
end.
if not v-view-log and search("cdviewlg_do-not-delete-log-file.txt") = ? then do:
  OS-DELETE value(string("./":U) + 'get-chkf.log').
end.
                        return "error":U.                  end.
          end.
        end.
        END .
        _ibm-cash-desk-remote:
        FOR EACH for-cash-desk NO-LOCK WHERE
                for-cash-desk.db-num = g#db-num and
                for-cash-desk.pos-type = cash-desk.pos-type AND
                for-cash-desk.obj-code = p-obj-code AND
                for-cash-desk.cash-on = yes :
          if for-cash-desk.remote = 1 then do:
            assign
            v-dir-remote =  v-remote + "in":U +
                            string(for-cash-desk.obj-code, "99999") + "-":U +
                          trim(string(for-cash-desk.cash-num, ">999"))
            .
            run gbl/dir-cre.p ( input v-dir-remote) no-error .
            if error-status:error then do:
              run write-log-and-file in p-log-handle (
                    input 1
                  , input log-file-name
                  , input 1
                  , input substitute(
                                    "!!!Каталог &1 для отсылки запроса на удаленную кассу &2 маг&3 не найден&4" +
                                    "и/или попытка его создания не удалась:&4 &5 &6"
                                    , v-dir-remote
                                    , for-cash-desk.cash-num
                                    , p-obj-code
                                    , chr(10)
                                    , error-status:get-message(1)
                                    , return-value
                                    )).
              assign
              v-view-log = yes.
              NEXT _ibm-cash-desk-remote.
            end.
            if cash-desk.pos-type = 'IBM':U
            or cash-desk.pos-type = 'Emulator-NKT-IBM':U
            then do:
              run str/get-ibmf.p (
                            input parparentproc
                            ,input p-log-handle
                            ,input p-obj-type
                            ,input p-obj-code
                            ,input v-host-code
                            ,input cash-desk.pos-type
                            ,input v-dir-remote + chr(47)
                            ,input "":U
                            ,input (in_ + sav)
                            ,input v-spec-command
                            ,input-output v-view-log
                            ) no-error .
              if return-value = "error":U then do:
                v-view-log = yes.
                if p-auto = 0 then do:
define variable vss-include-info31 as character format "x(65)" no-undo initial "@(#)$Workfile$ $Revision$".
if v-view-log
and not g#news
and not g#auto
then do:
  message
  substitute('!!!При приеме информации с касс &1&2 произошли ошибки!!!'                                   ,p-obj-type                                                                                 ,p-obj-code)  skip
  "!!!Внимательно прочитайте Log-file!!"
  view-as alert-box error .
     define variable v-user-action32   as character no-undo .
  define variable v-printed32       as logical   no-undo .
  run gbl/prnfilen.w
    (input  (substitute('!!!При приеме информации с касс &1&2 произошли ошибки!!!'                                   ,p-obj-type                                                                                 ,p-obj-code))
    ,input  0
    ,input  (string("./":U) + 'get-chkf.log')
    ,input  7
    ,output v-user-action32
    ,output v-printed32
    ) .
end.
if v-view-log = true
and (g#news
or g#auto)
and valid-handle(p-parent-handle) and lookup("cb_set-view-log", p-parent-handle:internal-entries) > 0
then do:
   run cb_set-view-log in p-parent-handle ( input yes).
end.
if not v-view-log and search("cdviewlg_do-not-delete-log-file.txt") = ? then do:
  OS-DELETE value(string("./":U) + 'get-chkf.log').
end.
                        return "error":U.                  end.
              end.
            end.
            else do:
              run str/getxibmf.p (
                             input parparentproc
                            ,input p-log-handle
                            ,input p-obj-type
                            ,input p-obj-code
                            ,input v-host-code
                            ,input v-dir-remote + chr(47)
                            ,input "":U
                            ,input (in_ + sav)
                            ,input cash-desk.pos-type
                            ,input (if (cash-desk.pos-type = 'IBM-XML':U
                                    and cash-desk.autonomy = integer('0':U))
                                    or (cash-desk.pos-type = 'Autotank':U
                                    and cash-desk.autonomy = integer('2':U))
                                    then "utf-8":U
                                    else "windows-1251")
                            ,input log-file-name
                            ,input "spool":U + (if p-other <> '':U then chr(4) + v-spec-command else '':U)
                            ,input (if entry(1, v-spec-command) = "version"
                                    and cash-desk.pos-type = 'IBM-XML':U
                                    then v-xml-file-name-path
                                    else "":U)
                            ,input-output v-view-log
                            ) no-error .
              if return-value = "error":U then do:
                v-view-log = yes.
                if p-auto = 0 then do:
define variable vss-include-info33 as character format "x(65)" no-undo initial "@(#)$Workfile$ $Revision$".
if v-view-log
and not g#news
and not g#auto
then do:
  message
  substitute('!!!При приеме информации с касс &1&2 произошли ошибки!!!'                                   ,p-obj-type                                                                                 ,p-obj-code)  skip
  "!!!Внимательно прочитайте Log-file!!"
  view-as alert-box error .
     define variable v-user-action34   as character no-undo .
  define variable v-printed34       as logical   no-undo .
  run gbl/prnfilen.w
    (input  (substitute('!!!При приеме информации с касс &1&2 произошли ошибки!!!'                                   ,p-obj-type                                                                                 ,p-obj-code))
    ,input  0
    ,input  (string("./":U) + 'get-chkf.log')
    ,input  7
    ,output v-user-action34
    ,output v-printed34
    ) .
end.
if v-view-log = true
and (g#news
or g#auto)
and valid-handle(p-parent-handle) and lookup("cb_set-view-log", p-parent-handle:internal-entries) > 0
then do:
   run cb_set-view-log in p-parent-handle ( input yes).
end.
if not v-view-log and search("cdviewlg_do-not-delete-log-file.txt") = ? then do:
  OS-DELETE value(string("./":U) + 'get-chkf.log').
end.
                        return "error":U.                  end.
              end.
            end.
          end.
          else do:
            NEXT _ibm-cash-desk-remote.
          end.
        END .
      end.
      when 'OMRON':U then do:
        run str/get-inis.p (
                         input p-obj-type
                       , input p-obj-code
                       , input 'OMRON':U
                       , input cash-desk.remote
                       , input "get":U
                       , output out
                       , output out2
                       , output in_
                       , output spl
                       , output sav
                       , output v-remote
                       )  no-error .
        if error-status:error then do:
          run write-log-and-file in p-log-handle (
                input 1
              , input log-file-name
              , input 1
              , input substitute(
                                "!!!Не удалось получить настройки для  POS типа &1 для маг&2 из ini-файла:&3&4 &5"
                                , cash-desk.pos-type
                                , p-obj-code
                                , chr(10)
                                , error-status:get-message(1)
                                , return-value
                                )).
          v-view-log = yes.
          if p-auto = 0 then do:
define variable vss-include-info35 as character format "x(65)" no-undo initial "@(#)$Workfile$ $Revision$".
if v-view-log
and not g#news
and not g#auto
then do:
  message
  substitute('!!!При приеме информации с касс &1&2 произошли ошибки!!!'                                   ,p-obj-type                                                                                 ,p-obj-code)  skip
  "!!!Внимательно прочитайте Log-file!!"
  view-as alert-box error .
     define variable v-user-action36   as character no-undo .
  define variable v-printed36       as logical   no-undo .
  run gbl/prnfilen.w
    (input  (substitute('!!!При приеме информации с касс &1&2 произошли ошибки!!!'                                   ,p-obj-type                                                                                 ,p-obj-code))
    ,input  0
    ,input  (string("./":U) + 'get-chkf.log')
    ,input  7
    ,output v-user-action36
    ,output v-printed36
    ) .
end.
if v-view-log = true
and (g#news
or g#auto)
and valid-handle(p-parent-handle) and lookup("cb_set-view-log", p-parent-handle:internal-entries) > 0
then do:
   run cb_set-view-log in p-parent-handle ( input yes).
end.
if not v-view-log and search("cdviewlg_do-not-delete-log-file.txt") = ? then do:
  OS-DELETE value(string("./":U) + 'get-chkf.log').
end.
                        return "error":U.                  end.
          else undo,  return .
        end.
        for each thbjattr_thbj-attr:
          delete thbjattr_thbj-attr.
        end.
        run adm/shattri.p (
            input "get":U
            ,input  p-obj-type
            ,input  p-obj-code
            ,input  'cd-type-omron':U
            ,input  '':U
            ,output v-value-character
            ,output v-value-date
            ,output v-value-decimal
            ,output v-value-integer
            ,output v-value-logical
            ,output v-param-type
            ,INPUT-OUTPUT table-handle v-tth
            ) no-error .
        IF error-status:error then do:
          assign
          v-mes =  substitute(
                                "Не удалось получить настройки для  POS типа &1 для маг&2"
                                , cash-desk.pos-type
                                , p-obj-code).
          run write-log-and-file in p-log-handle (
                input 1
              , input log-file-name
              , input 1
              , input v-mes).
          v-view-log = yes.
          undo,  return error v-mes.
        end.
        for each thbjattr_thbj-attr where
                thbjattr_thbj-attr.obj-type = p-obj-type
            and thbjattr_thbj-attr.obj-code = p-obj-code
            and thbjattr_thbj-attr.upper-prop-code =  'cd-type-omron':U
        on error undo, return error :
          case thbjattr_thbj-attr.prop-code :
            when 'omrbase':U then do:
              assign
              base-cass = thbjattr_thbj-attr.property-value-integer.
            end.
            when 'omrcurl':U then do:
              curr-list = thbjattr_thbj-attr.property-value-character.
            end.
            when 'omrpayl':U then do:
              pay-list = thbjattr_thbj-attr.property-value-character.
            end.
            when 'omrnal':U then do:
              nal = thbjattr_thbj-attr.property-value-integer.
            end.
            when 'omrntnl':U then do:
              not-nal = thbjattr_thbj-attr.property-value-integer.
            end.
          end case.
        end.
        assign
        right-curs = ( if  base-cass = 0 then yes else no ) .
        if search( out + 'spl.dat' ) = ? then do:
                  output to value( out + 'spl.dat' ) convert target "ibm866".
                  put unformatted '<' spl '>'.
                  output close.
          end.
          else do:
            v-mes = "Не могу отправить запрос на кассу" .
            run write-log-and-file in p-log-handle (
                input 1
              , input log-file-name
              , input 1
              , input v-mes).
            v-view-log = yes.
              message v-mes.
              return error.
          end.
          FOR EACH for-cash-desk NO-LOCK WHERE
                  for-cash-desk.db-num = g#db-num and
                  for-cash-desk.pos-type = cash-desk.pos-type AND
                  for-cash-desk.obj-code = p-obj-code AND
                  for-cash-desk.cash-on  = yes:
            assign
            v-versiond = decimal(for-cash-desk.version)
            no-error .
            if error-status:error
            or v-versiond < 0 then do:
                assign
                v-mes = substitute("Неверное значение поля <ВЕРСИЯ> &1 для кассы № &2 типа &3 в справочнике касс&4" +
                            "Значение версии может быть только десятичным числом > 0"
                            ,for-cash-desk.version
                            ,for-cash-desk.cash-num
                            ,'OMRON-NEW':U
                            ,chr(10)
                            ).
              run write-log-and-file in p-log-handle (
                input 1
              , input log-file-name
              , input 1
              , input v-mes).
              v-view-log = yes.
                undo,  return error v-mes.
            end.
            output to value( out + 'spl.adr' ) convert target "ibm866".
            put ' ' skip(1).
            put unformatted '  ' for-cash-desk.addr-path ' spool' skip.
            kass-list =   kass-list + entry( 4, for-cash-desk.addr-path, '.' ) + ','.
            output close.
            RUN waitp in this-procedure (
                         input p-auto
                        ,input(out + 'spl.dat')
                        ,input ('Чтение данных с кассы ' + for-cash-desk.addr-path)
                        ,input ' Подождите 15 сек '
                        ,input 'Касса не ответила.'
                        ,input 'Касса не ответила. Если Вы уверены, что с ней нет связи нажмите кнопку!'
                        ,input 15
                        ) NO-ERROR .
           if error-stat:error then NEXT _CASH-DESK.
          END .
          run waitp in this-procedure (
                       input p-auto
                      ,input (chr(4) + (in_ + spl) + chr(4) + "fl*")
                      ,input "Прием данных с кассы"
                      ,input "Подождите 15 сек"
                      ,input "Подождите 15 сек"
                      ,input "Подождите 15 сек"
                      ,input 15
                      ) no-error .
          if error-stat:error then NEXT _CASH-DESK.
          run write-log-and-file in p-log-handle (
                input 1
              , input log-file-name
              , input 1
              , input substitute( "Данные касс &1 &2&3: спул-файлы: &4, архив: &5"
                                  , cash-desk.pos-type
                                  , p-obj-type
                                  , p-obj-code
                                  , (in_ + spl)
                                  , (in_ + spl))
                                            ).
           input stream DirStream from os-dir ( in_ + spl ) .
           REPEAT :
             import stream DirStream file path atr.
             if can-do( "f", atr ) AND substring( file, 1, 2 ) = "fl"
             AND
             can-do( kass-list, substring( file, 3, 1 ) ) then do:
              run write-log-and-file in p-log-handle (
                    input 1
                  , input log-file-name
                  , input 1
                  , input substitute( "Обработка спул-файла &1"
                                      , path
                                    )
                                                ).
              DO trans :
                  if right-curs then
                  run str/get-omrn.p (
                                  input parparentproc
                                , input p-log-handle
                                , input p-obj-type
                                , input p-obj-code
                                , input v-host-code
                                , input for-cash-desk.version
                                , input path
                                ,input-output v-view-log
                                ) no-error .
                  else
                  run str/get-omr.p (
                                input parparentproc
                                , input p-log-handle
                                , input p-obj-type
                                , input p-obj-code
                                , input v-host-code
                                , input path
                                , input-output v-view-log
                                ) no-error .
              END .
            end.
          END .
          input stream DirStream close.
        end.
        when 'OMRON-NEW':U then  do:
          for each thbjattr_thbj-attr:
            delete thbjattr_thbj-attr.
          end.
          run adm/shattri.p (
              input "get":U
              ,input  p-obj-type
              ,input  p-obj-code
              ,input  'cd-type-omron-new':U
              ,input  '':U
              ,output v-value-character
              ,output v-value-date
              ,output v-value-decimal
              ,output v-value-integer
              ,output v-value-logical
              ,output v-param-type
              ,INPUT-OUTPUT table-handle v-tth
              ) no-error .
          IF error-status:error then do:
            assign
            v-mes =  substitute(
                                  "Не удалось получить настройки для  POS типа &1 для маг&2"
                                  , cash-desk.pos-type
                                  , p-obj-code).
              run write-log-and-file in p-log-handle (
                input 1
              , input log-file-name
              , input 1
              , input v-mes).
              v-view-log = yes.
            undo,  return error v-mes.
          end.
          for each thbjattr_thbj-attr where
                  thbjattr_thbj-attr.obj-type = p-obj-type
              and thbjattr_thbj-attr.obj-code = p-obj-code
              and thbjattr_thbj-attr.upper-prop-code =  'cd-type-omron-new':U
          on error undo, return error :
            case thbjattr_thbj-attr.prop-code :
              when 'omrnbase':U then do:
                assign
                base-cass = thbjattr_thbj-attr.property-value-integer.
              end.
              when 'omrncurl':U then do:
                curr-list = thbjattr_thbj-attr.property-value-character.
              end.
              when 'omrnpayl':U then do:
                pay-list = thbjattr_thbj-attr.property-value-character.
              end.
              when 'omrnnal':U then do:
                nal = thbjattr_thbj-attr.property-value-integer.
              end.
              when 'omrnntnl':U then do:
                not-nal = thbjattr_thbj-attr.property-value-integer.
              end.
            end case.
          end.
          _omron-cash-desk:
          FOR EACH for-cash-desk NO-LOCK WHERE
                    for-cash-desk.db-num = g#db-num and
                    for-cash-desk.pos-type = cash-desk.pos-type AND
                    for-cash-desk.obj-code = p-obj-code AND
                    for-cash-desk.cash-on = yes:
               out = for-cash-desk.addr-path + "out\".
               output to value( out  + 'spool.adr' ) convert target "ibm866".
               output close.
               RUN waitp in this-procedure (
                           input p-auto
                          ,input (out + 'spool.adr')
                          ,input ('Чтение данных с кассы ' + out)
                          ,input ' Подождите 15 сек '
                          ,input 'Касса не ответила.'
                          ,input 'Касса не ответила. Если Вы уверены, что с ней нет связи нажмите кнопку!'
                          ,input 15) NO-ERROR .
               if error-status:error then  NEXT _OMRON-CASH-DESK.
          END .
          run waitp in this-procedure (
                          input p-auto
                         ,input (chr(4) + in_ + chr(4) + "*")
                         ,input "Прием данных с кассы"
                         ,input "Подождите 15 сек"
                         ,input "Подождите 15 сек"
                         ,input "Подождите 15 сек"
                         ,input 15) no-error .
          if error-status:error then.
          FOR EACH for-cash-desk NO-LOCK WHERE
                  for-cash-desk.db-num = g#db-num and
                  for-cash-desk.pos-type = cash-desk.pos-type AND
                  for-cash-desk.obj-code = p-obj-code AND
                  for-cash-desk.cash-on = yes:
            in_ = for-cash-desk.addr-path + "in\".
            run write-log-and-file in p-log-handle (
                  input 1
                , input log-file-name
                , input 1
                , input substitute( "Чеки касс &1 &2&3: спул-файлы: &4, архив: &5"
                                    , cash-desk.pos-type
                                    , p-obj-type
                                    , p-obj-code
                                    , in_
                                    , (in_ + "\sav\":U))
                                              ).
            input stream DirStream from os-dir (in_).
            REPEAT :
                import stream DirStream file path atr.
                if can-do( "f", atr ) then do:
                    run write-log-and-file in p-log-handle (
                          input 1
                        , input log-file-name
                        , input 1
                        , input substitute( "Обработка спул-файла &1"
                                            , path
                                          )
                                                      ).
                    DO trans:
                        run str/get-omrn.p (
                                        input parparentproc
                                      , input p-log-handle
                                      , input p-obj-type
                                      , input p-obj-code
                                      , input v-host-code
                                      , input for-cash-desk.version
                                      , input path
                                      ,input-output v-view-log
                                      ) no-error .
                    END .
                end.
             END .
             input stream DirStream close.
          END .
        end.
        when 'IPC-Servis+':U then do:
          for each thbjattr_thbj-attr:
            delete thbjattr_thbj-attr.
          end.
          run adm/shattri.p (
              input "get":U
              ,input  p-obj-type
              ,input  p-obj-code
              ,input  'cd-type-ipc-servispl':U
              ,input  '':U
              ,output v-value-character
              ,output v-value-date
              ,output v-value-decimal
              ,output v-value-integer
              ,output v-value-logical
              ,output v-param-type
              ,INPUT-OUTPUT table-handle v-tth
              ) no-error .
          IF error-status:error then do:
            assign
            v-mes =  substitute(
                                  "Не удалось получить настройки для  POS типа &1 для маг&2"
                                  , cash-desk.pos-type
                                  , p-obj-code).
              run write-log-and-file in p-log-handle (
                input 1
              , input log-file-name
              , input 1
              , input v-mes).
              v-view-log = yes.
            undo,  return error v-mes.
          end.
          for each thbjattr_thbj-attr where
                  thbjattr_thbj-attr.obj-type = p-obj-type
              and thbjattr_thbj-attr.obj-code = p-obj-code
              and thbjattr_thbj-attr.upper-prop-code =  'cd-type-ipc-servispl':U
          on error undo, return error :
            case thbjattr_thbj-attr.prop-code :
              when 'ipcspayn':U then do:
                assign
                pay-nal = thbjattr_thbj-attr.property-value-integer.
              end.
              when 'ipcsbasc':U then do:
                 base-cass = thbjattr_thbj-attr.property-value-integer.
              end.
              when 'ipcsccrd':U then do:
                cass-card = thbjattr_thbj-attr.property-value-character.
              end.
              when 'ipcstcrd':U then do:
                trade-card = thbjattr_thbj-attr.property-value-character.
              end.
              when 'ipcscurc':U then do:
                curr-card = thbjattr_thbj-attr.property-value-character.
              end.
            end case.
          end.
          cycle = no.
          FOR EACH for-cash-desk NO-LOCK WHERE
                for-cash-desk.db-num = g#db-num and
                for-cash-desk.pos-type = cash-desk.pos-type AND
                for-cash-desk.obj-code = p-obj-code AND
                for-cash-desk.cash-on = yes:
            DO jj = 1 TO 2 :
              if jj = 1
              then in_ = for-cash-desk.addr-path + "out\tmp" .
              else do:
                  FOR EACH chk_doc :
                      delete chk_doc.
                  END .
                  in_ = for-cash-desk.addr-path + "out".
              end.
              run write-log-and-file in p-log-handle (
                    input 1
                  , input log-file-name
                  , input 1
                  , input substitute( "Чеки касс &1 &2&3: спул-файлы: &4, архив: &5"
                                      , cash-desk.pos-type
                                      , p-obj-type
                                      , p-obj-code
                                      , in_
                                      , in_
                                                )).
              input stream DirStream from os-dir (in_).
              REPEAT :
                import stream DirStream file path atr.
                if can-do( "f", atr ) then  do:
                  if num-entries(file, ".") < 2 THEN NEXT.
                  IF NOT can-do("del,dat,ret":U, entry(2, file, ".")) then NEXT.
                  if entry(1, file, ".") = "cashdcrd" or
                      entry(1, file, ".") = "cashcmnt" then NEXT.
                  if jj = 2 AND  entry(1, file, ".") <> "cashsail":U then  NEXT .
                  run write-log-and-file in p-log-handle (
                        input 1
                      , input log-file-name
                      , input 1
                      , input substitute( "Обработка спул-файла &1"
                                          , path
                                        )
                                                    ).
                  DO TRANS :
                    run str/get-ipcs.p (
                                input parparentproc
                              , input p-log-handle
                              , input p-obj-type
                              , input p-obj-code
                              , input v-host-code
                              , in_
                              , input path
                              , input file
                              , input-output v-view-log
                              ) no-error .
                  END .
                end.
              END .
              input stream DirStream close.
            END .
          END .
        end.
      when 'NCR-GM':U
      or when 'NCR-AS@R':U
      then  do:
        run str/get-inis.p (
                         input p-obj-type
                       , input p-obj-code
                       , input cash-desk.pos-type
                       , input cash-desk.remote
                       , input "get":U
                       , output out
                       , output out2
                       , output in_
                       , output spl
                       , output sav
                       , output yestr
                       )  no-error .
        if error-status:error then do:
          run write-log-and-file in p-log-handle (
                input 1
              , input log-file-name
              , input 1
              , input substitute(
                                "!!!Не удалось получить настройки для  POS типа &1 для маг&2 из ini-файла:&3&4 &5"
                                , cash-desk.pos-type
                                , p-obj-code
                                , chr(10)
                                , error-status:get-message(1)
                                , return-value
                                )).
            v-view-log = yes.
            undo, return.
        end.
        if yestr <> ? and search( yestr + 'hocidc.001' ) <> ? then do:
          run write-log-and-file in p-log-handle (
                input 1
              , input log-file-name
              , input 1
              , input substitute( "Чеки касс &1 &2&3: спул-файлы: &4, архив: &5"
                                  , cash-desk.pos-type
                                  , p-obj-type
                                  , p-obj-code
                                  , yestr
                                  , (in_ + sav + "\"))
                                            ).
          run write-log-and-file in p-log-handle (
                input 1
              , input log-file-name
              , input 1
              , input substitute( "Обработка спул-файла &1"
                                  , (yestr + "HOCIDC.001":U)
                                )
                                            ).
          run str/get-ncr.p (
                        input parparentproc
                      , input p-log-handle
                      , input p-obj-type
                      , input p-obj-code
                      , input v-host-code
                      , input cash-desk.pos-type
                      , input cash-desk.version
                      , input (yestr + "HOCIDC.001":U)
                      , input-output v-view-log
                      ) no-error .
          os-append
          value( yestr + "HOCIDC.001":U )
          value( in_ + sav + "\" + string( day( today ), "99" ) + "_" +
          string( month( today ), "99" ) + "_" +
          string( year( today ) modulo 100, "99" ) + ".spl" ) .
          os-delete value( yestr + "HOCIDC.001":U ) .
          next _cash-desk.
        end.
        if search( out + 'spl.dat' ) = ? then  do:
          output to value( out + 'spl.da0' ) convert target "ibm866".
          put unformatted '<' spl '>'.
          output close.
        end.
        else do:
          run write-log-and-file in p-log-handle (
                input 1
              , input log-file-name
              , input 1
              , input substitute(
                                "!!!Не могу отправить запрос на сервер NCR маг&1" +
                                "Возможно, в каталоге &2&3" +
                                "остался файл spl.dat&3" +
                                "предыдущего недошедшего до кассы запроса - УДАЛЯЕТСЯ..."
                                , p-obj-code
                                , out
                                , chr(10)
                                )).
          assign
          v-view-log = yes.
          OS-DELETE value( out + 'spl.da0' ) .
          OS-DELETE value( out + 'spl.dat' ) .
          output to value( out + 'spl.da0' ) convert target "ibm866".
          put unformatted '<' spl '>'.
          output close.
        end.
        OS-RENAME VALUE(out + 'spl.da0') VALUE(out + 'spl.dat').
        os-er = OS-ERROR.
        if os-er <> 0 then do:
          run write-log-and-file in p-log-handle (
                input 1
              , input log-file-name
              , input 1
              , input substitute(
                                "!!!Ошибки при записи файлов запроса на маг&1 по адресу &2&3" +
                                "Ошибки в работе локальной сети или нарушение прав доступа!"
                                , p-obj-code
                                , (out + 'spl.dat')
                                , chr(10)
                                )).
          v-view-log = yes.
          undo, return.
        end.
        RUN waitp in this-procedure (
             input p-auto
            ,input (out + 'spl.dat')
            ,input 'Чтение данных с сервера NCR'
            ,input ' Подождите 15 сек '
            ,input 'Сервер не ответил.'
            ,input 'Сервер не ответил. Если Вы уверены, что с сервером нет связи нажмите кнопку!'
            ,input 15)
            NO-ERROR .
        if error-status:error then do:
          next _cash-desk.
        end.
        run waitp in this-procedure (
                     input p-auto
                    ,input (chr(4) + IN_ + SPL + chr(4) + (if spl = "":U then "":U else "\":U) + "HOCIDC.001":U)
                    ,input "Прием данных с кассы"
                    ,input "Подождите 20 сек"
                    ,input "Подождите 20 сек"
                    ,input "Подождите 20 сек"
                    ,input 20
                    ) no-error .
        if error-status:error then  NEXT _cASH-DESK.
        run write-log-and-file in p-log-handle (
              input 1
            , input log-file-name
            , input 1
            , input substitute( "Чеки касс &1 &2&3: спул-файлы: &4, архив: &5"
                                , cash-desk.pos-type
                                , p-obj-type
                                , p-obj-code
                                , (IN_ + SPL + (if spl = "":U then "":U else "\":U))
                                , (in_ + sav + "\"))
                                          ).
        if search( IN_ + SPL + (if spl = "":U then "":U else "\":U) + "HOCIDC.001":U ) = ? then NEXT _cash-desk.
          run write-log-and-file in p-log-handle (
                input 1
              , input log-file-name
              , input 1
              , input substitute( "Обработка спул-файла &1"
                                  , (IN_ + SPL + (if spl = "":U then "":U else "\":U) + "HOCIDC.001":U)
                                )
                                            ).
        run str/get-ncr.p (
                       input parparentproc
                      , input p-log-handle
                      , input p-obj-type
                      , input p-obj-code
                      , input v-host-code
                      , input cash-desk.pos-type
                      , input cash-desk.version
                      , input (IN_ + SPL + (if spl = "":U then "":U else "\":U) + "HOCIDC.001":U)
                      , input-output v-view-log
                      ) no-error .
        os-append
        value( IN_ + SPL + (if spl = "":U then "":U else "\":U) + "HOCIDC.001":U )
        value( in_ + sav + (if sav = "":U then "":U else "\":U) + string( day( today ), "99" ) + "_" +
        string( month( today ), "99" ) + "_" +
        string( year( today ) modulo 100, "99" ) + ".spl" ) .
        os-delete value( IN_ + SPL + (if spl = "":U then "":U else "\":U) + "HOCIDC.001":U ) .
      end.
      when 'r-keeper':U
      then  do:
        run str/get-inis.p (
                         input p-obj-type
                       , input p-obj-code
                       , input cash-desk.pos-type
                       , input cash-desk.remote
                       , input "get":U
                       , output out
                       , output out2
                       , output in_
                       , output spl
                       , output sav
                       , output yestr
                       )  no-error .
        if error-status:error then do:
          run write-log-and-file in p-log-handle (
                input 1
              , input log-file-name
              , input 1
              , input substitute(
                                "!!!Не удалось получить настройки для  POS типа &1 для маг&2 из ini-файла:&3&4 &5"
                                , cash-desk.pos-type
                                , p-obj-code
                                , chr(10)
                                , error-status:get-message(1)
                                , return-value
                                )).
            v-view-log = yes.
            undo, return.
        end.
        run str/get-rkpf.p (
                        input parparentproc
                      ,input p-log-handle
                      ,input p-obj-type
                      ,input p-obj-code
                      ,input v-host-code
                      ,input in_
                      ,input spl
                      ,input (in_ + sav)
                      ,input cash-desk.pos-type
                      ,input log-file-name
                      ,input-output v-view-log
                      ) no-error .
      end.
      when 'MARIA':U then do:
        define variable loc-is-ptrl as logical no-undo .
if (valid-handle(g#library) <> true) then do:   run gbl/library.p persistent no-error .   if error-status :error or (valid-handle(g#library) <> true) then do:     message       "Error starting library.p" skip       g#library skip       g#library :type skip       g#library :file-name skip       error-status :get-message(1) skip       return-value skip       view-as alert-box error .     stop .   end. end. run conf-rd in g#library
  (input  'is-ptrl'
  ,input  0
  ,input  '':U
  ,input  0
  ,input  '':U
  ,input  '':U
  ,input  '':U
  ,input  NO
  ,output conf-par
  ,output par-type
  ) NO-ERROR .
        assign
        loc-is-ptrl = logical(conf-par) no-error .
        run str/get-inis.p (
                          input p-obj-type
                        , input p-obj-code
                        , input cash-desk.pos-type
                        , input cash-desk.remote
                        , input "get":U
                        , output out
                        , output out2
                        , output in_
                        , output spl
                        , output sav
                        , output v-remote
                        )  no-error .
        if error-status:error then do:
          run write-log-and-file in p-log-handle (
                input 1
              , input log-file-name
              , input 1
              , input substitute(
                                "!!!Не удалось получить настройки для  POS типа &1 для маг&2 из ini-файла:&3&4 &5"
                                , cash-desk.pos-type
                                , p-obj-code
                                , chr(10)
                                , error-status:get-message(1)
                                , return-value
                                )).
          v-view-log = yes.
          undo, return "error".
        end.
        _maria-cash-desk:
        FOR EACH for-cash-desk NO-LOCK WHERE
                for-cash-desk.db-num = g#db-num and
                for-cash-desk.pos-type = cash-desk.pos-type AND
                for-cash-desk.obj-code = p-obj-code AND
                for-cash-desk.cash-on = yes :
          if for-cash-desk.autonomy = integer('2':U) then next _maria-cash-desk.
          file = substring( string( next-value( s-spool, ub ), '99999999999999999999'), 13, 8 ).
          if v-spec-command <> '':U then do:
            do ii = 1 to num-entries(v-spec-command, ';'):
              v-entry = entry(ii, v-spec-command, ';') .
              if v-entry begins 'Report' then do:
                do jj = 1 to num-entries(left-trim(v-entry, 'report')):
                  run maria-get in this-procedure (
                                                  buffer for-cash-desk
                                                , input in_ + spl + chr(47)
                                                , input 'fl' + file
                                                , input no
                                                , input integer(entry(jj, left-trim(v-entry, 'report')))
                                                , input 0
                                                , input 0
                                                , input ?
                                                , input ?
                                                , input ?
                                                , input jj
                                                      ).
                end.
              end.
            end.
          end.
          else do:
             define variable v-character as character no-undo.
             define variable v-attr-date as date      no-undo.
             define variable v-decimal   as decimal   no-undo.
             define variable v-integer   as integer   no-undo.
             define variable v-logical   as logical   no-undo.
             v-character = ''.
             run cd-attr-value in this-procedure (
                                                 input for-cash-desk.db-num
                                                ,input for-cash-desk.obj-code
                                                ,input 'MARIA':U
                                                ,input for-cash-desk.cash-num
                                                ,input 'MARIA_operative':U
                                                ,input 'last-check-maria':U
                                                ,output v-character
                                                ,output v-attr-date
                                                ,output v-decimal
                                                ,output v-integer
                                                ,output v-logical
                                                ,output v-attr-type     ) no-error.
            do shift-maria = (if entry(1, for-cash-desk.addr-path, chr(4)) = 'ftp' then 2 else 1) to 2:
              if shift-maria = 1 then do:
                 assign
                 v-p-spl = '30,31,32,33':U
                 v-spl-doc = '17':U
                 v-spl = '43':U
                 .
              end.
              if shift-maria = 2 then do:
                 assign
                 v-p-spl = '26,27,28,29':U
                 v-spl-doc = '16':U
                 v-spl = '42':U
                 .
              end.
              if loc-is-ptrl then do:
                do ii = 1 to num-entries(v-p-spl):
                  imaria = imaria + 1.
                  run maria-get in this-procedure (
                                                  buffer for-cash-desk
                                                , input in_ + spl + chr(47)
                                                , input 'fl' + file
                                                , input yes
                                                , input integer(entry(ii, v-p-spl))
                                                , input 17
                                                , input 0
                                                , input ?
                                                , input ?
                                                , input v-character
                                                , input imaria
                                                      ).
                end.
              end.
              do jj = 1 to num-entries(v-spl):
                imaria = imaria + 1.
                run maria-get in this-procedure (
                                                buffer for-cash-desk
                                              , input in_ + spl + chr(47)
                                              , input 'fl' + file
                                              , input yes
                                              , input integer(entry(jj, v-spl-doc))
                                              , input 11
                                              , input 0
                                              , input ?
                                              , input ?
                                              , input v-character
                                              , input imaria
                                                    ).
                imaria = imaria + 1.
                run maria-get in this-procedure (
                                                buffer for-cash-desk
                                              , input in_ + spl + chr(47)
                                              , input 'fl' + file
                                              , input yes
                                              , input integer(entry(jj, v-spl))
                                              , input 7
                                              , input 0
                                              , input ?
                                              , input ?
                                              , input v-character
                                              , input imaria
                                                    ).
              end.
            end.
          end.
        end.
        output stream DIrstream to VALUE(in_ + spl + chr(47) + file + '.tsk').
        v-is-script = no.
        for each temp-tekka-tsk
        by temp-tekka-tsk.order-num
        :
          if temp-tekka-tsk.task-num = 'fl' + file then do:
            export stream DIrStream temp-tekka-tsk.
            if temp-tekka-tsk.is-script = yes then do:
              v-is-script = yes.
            end.
          end.
          delete temp-tekka-tsk.
        end.
        output stream Dirstream close.
        run str/runtekka.p (
                            input parparentproc
                            ,input p-parent-handle
                            ,input p-log-handle
                            ,input out
                            ,input (in_ + spl + chr(47))
                            ,input file
                            ,input v-remote
                            ,input v-is-script
                            ) no-error .
        if error-status:error
        or return-value = "error" then do:
          run write-log-and-file in p-log-handle (
                input 1
              , input log-file-name
              , input 1
              , input substitute( "!!!Касса &1 маг&2 не ответила:&3&4 &5"
                                    , cash-desk.pos-type
                                    , cash-desk.obj-code
                                    , chr(10)
                                    , error-status:get-message(1)
                                    , return-value
                                )
                                                ).
          assign
          v-view-log = yes
          .
          return "error":U.
        end.
        run str/get-ibmf.p (
                       input parparentproc
                      ,input p-log-handle
                      ,input p-obj-type
                      ,input p-obj-code
                      ,input v-host-code
                      ,input cash-desk.pos-type
                      ,input in_
                      ,input spl
                      ,input (in_ + sav)
                      ,input v-spec-command
                      ,input-output v-view-log
                      ) no-error  .
        if return-value = "error":U then do:
          v-view-log = yes.
          undo, return .
        end.
      end.
    END CASE .
  END.
END.
run str/get-ffd.p(parparentproc,
                        p-parent-handle,
                        p-log-handle,
                        log-file-name,
                        p-obj-type,
                        p-obj-code,
                        output v-value-logical) no-error.
if error-status:error then do:
   run write-log-and-file in p-log-handle (
                input 1
              , input log-file-name
              , input 1
              , input return-value).
end.
define variable vss-include-info37 as character format "x(65)" no-undo initial "@(#)$Workfile$ $Revision$".
define new global shared variable g#trdcalib as handle no-undo.
procedure proc-exp-1s:
FIND FIRST ub.chk-doc-attr WHERE ub.chk-doc-attr.attr-code  = "CHFlag1S"
                             and ub.chk-doc-attr.attr-value = "no"
                             NO-ERROR.
IF AVAILABLE ub.chk-doc-attr THEN DO:
      FIND FIRST chk-doc WHERE ub.chk-doc-attr.doc-code = chk-doc.doc-code NO-ERROR.
      IF AVAILABLE chk-doc THEN DO:
if (valid-handle(g#library) <> true) then do:   run gbl/library.p persistent no-error .   if error-status :error or (valid-handle(g#library) <> true) then do:     message       "Error starting library.p" skip       g#library skip       g#library :type skip       g#library :file-name skip       error-status :get-message(1) skip       return-value skip       view-as alert-box error .     stop .   end. end. run rum-runa in g#library
  (input parparentproc
  ,input this-procedure:handle
  ,input p-log-handle
  ,input 'event_shift':U
  ,input  buffer chk-doc:handle
  ,input  buffer chk-doc:handle
  ,input ''
  ,input ''
  ) no-error .
          if error-status:error then  do :
            message " Ошибка выгрузки чеков в 1С " skip return-value skip error-status:get-message(1) view-as alert-box.
          end.
     END.
END.
end procedure.
run proc-exp-1s in this-procedure  no-error.
run write-log-and-file in p-log-handle (
      input 1
    , input log-file-name
    , input 1
    , input substitute( "Обработка спул-файлов завершена, всего с касс принято &1 чеков/записей"
                        , lll
                      )
                                  ).
define variable v-process-sale as logical no-undo .
run adm/shattri.p (
    input "get":U
    ,input  p-obj-type
    ,input  p-obj-code
    ,input  'cd-sending':U
    ,input  'process-sale':U
    ,output v-value-character
    ,output v-value-date
    ,output v-value-decimal
    ,output v-value-integer
    ,output v-process-sale
    ,output v-param-type
    ,INPUT-OUTPUT table-handle v-tth
    ) no-error .
if v-process-sale then do:
  run write-log-and-file in p-log-handle (
        input 1
      , input log-file-name
      , input 1
      , input substitute( "Согласно настроечным параметрам подкачиваем чеки в продажу и резервируем!!!"
                        )
                                    ).
  run str/afgetchk.p (
                        input parparentproc
                       ,input p-parent-handle
                       ,input p-log-handle
                       ,input (p-obj-type + chr(4)  + string(p-obj-code) + chr(4) + '')
                       ) no-error.
end.
catch exAppErrors as class Progress.Lang.AppError :
  v-disp-msg = exAppErrors:ReturnValue .
  if v-disp-msg > "" then . else do :
    v-disp-msg = exAppErrors:GetMessage(1) .
    if v-disp-msg > "" then . else v-disp-msg = "Ошибка A-chkf" .
  end .
  run write-log-and-file in p-log-handle (
                input 1
              , input log-file-name
              , input 1
              , input v-disp-msg
  ).
  v-view-log = yes .
end catch .
catch exProErrors as class Progress.Lang.ProError :
  v-disp-msg = exAppErrors:GetMessage(1) .
  if v-disp-msg > "" then . else v-disp-msg = "Ошибка P-chkf" .
  run write-log-and-file in p-log-handle (
                input 1
              , input log-file-name
              , input 1
              , input v-disp-msg
  ).
  v-view-log = yes .
end catch .
catch exAnyErrors as class Progress.Lang.Error:
  v-disp-msg = "Ошибка U-chkf" .
  run write-log-and-file in p-log-handle (
                input 1
              , input log-file-name
              , input 1
              , input v-disp-msg
  ).
  v-view-log = yes .
end catch .
finally :
  define variable v-save-file-name as character no-undo .
  v-save-file-name = substitute("&1get-cd.log", ibs.th.gbl.gbl-inipar:logDir) .
  if v-view-log and p-auto = 0 then do:
    message
  "!!!При получении данных с касс произвошли ошибки!!!" skip
  "По завершении сообщения об ошибках будут сохранены в файле" skip
    v-save-file-name
    view-as alert-box error .
  define variable v-user-action   as character no-undo .
  define variable v-printed       as logical   no-undo .
  run gbl/prnfilen.w
    (input  "Ошибки, возникшие при получении данных с касс"
    ,input  0
    ,input  "./get-chkf.log":U
    ,input  7
    ,output v-user-action
    ,output v-printed
    ) .
  end.
    run write-log-and-file in p-log-handle (
        input 1
      , input log-file-name
      , input 1
      , input substitute("&1", chr(10))
    ).
  OS-APPEND value(log-file-name) value(v-save-file-name).
  OS-DELETE value(log-file-name).
  if index (log-file-name, "get-chkf.log") > 0 then . else do:
    OS-APPEND value("get-chkf.log") value(v-save-file-name).
    OS-DELETE value("get-chkf.log").
  end.
end finally .
