block-level on error undo, throw.
define input parameter p-obj-type like ub.place-imp.obj-type no-undo .
define input parameter p-obj-code like ub.place-imp.obj-code no-undo .
define input parameter p-pl-code like ub.place-imp.pl-code no-undo .
define input parameter p-table-version like ub.place-imp.table-version no-undo .
define variable vss-revision    as character no-undo init "$Revision:$":U .
define variable vss-author      as character no-undo init "$Author:$":U .
define variable vss-date        as character no-undo init "$Date:$":U .
define variable vss-workfile    as character no-undo init "$Workfile:$":U .
define variable vss-archive     as character no-undo init "$Archive:$":U .
define variable vss-description as character no-undo init "".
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
define buffer buf_place-imp for ub.place-imp .
define buffer buf_pl-level-imp for ub.pl-level-imp .
define buffer buf_pl-level-mm-imp for ub.pl-level-mm-imp .
define buffer buf_place for ub.place .
define buffer buf_place-attr for ub.place-attr .
define buffer buf_pl-level for ub.pl-level .
define buffer buf_pl-level-attr for ub.pl-level-attr .
define buffer buf_pl-level-mm for ub.pl-level-mm .
define variable v-ok as logical no-undo .
define variable v-today as date no-undo .
define variable v-time as integer no-undo .
procedure placelib_write-attr:
define input  parameter p-code     like ub.place-attr.attr-code .
define input  parameter p-obj-code like ub.place-attr.obj-code .
define input  parameter p-obj-type like ub.place-attr.obj-type .
define input  parameter p-pl-code  like ub.place-attr.pl-code .
define input  parameter p-value    like ub.place-attr.attr-value .
define output parameter p-ok       as logical.
define buffer buf_place-attr for ub.place-attr .
  do on error undo, return error return-value :
     p-ok = false.
     find first buf_place-attr exclusive-lock where buf_place-attr.attr-code   = p-code
                                                and buf_place-attr.obj-code    = p-obj-code
                                                and buf_place-attr.obj-type    = p-obj-type
                                                and buf_place-attr.pl-code     = p-pl-code no-error.
     if not available buf_place-attr then do :
        create buf_place-attr.
        assign
          buf_place-attr.attr-code   = p-code
          buf_place-attr.attr-value  = p-value
          buf_place-attr.obj-code    = p-obj-code
          buf_place-attr.obj-type    = p-obj-type
          buf_place-attr.pl-code     = p-pl-code
        .
        p-ok = true.
     end.
     else do:
        buf_place-attr.attr-value  = p-value .
        p-ok = true.
     end.
  end.
end.
procedure placelib_get-attr:
define input  parameter  p-code     like ub.place-attr.attr-code .
define input  parameter  p-obj-code like ub.place-attr.obj-code .
define input  parameter  p-obj-type like ub.place-attr.obj-type .
define input  parameter  p-pl-code  like ub.place-attr.pl-code .
define output parameter  p-value    like ub.place-attr.attr-value .
define output parameter  p-ok       as logical.
define buffer buf_place-attr for ub.place-attr .
  do on error undo, return error return-value :
     p-ok = false.
     find first buf_place-attr no-lock where buf_place-attr.attr-code   = p-code
                                                and buf_place-attr.obj-code    = p-obj-code
                                                and buf_place-attr.obj-type    = p-obj-type
                                                and buf_place-attr.pl-code     = p-pl-code no-error.
     if available buf_place-attr then do :
       p-value = buf_place-attr.attr-value.
       p-ok = true.
     end.
     else do :
       p-ok = false.
     end.
  end.
end.
procedure placelib_del-attr:
define input parameter  p-code     like ub.place-attr.attr-code .
define input parameter  p-obj-code like ub.place-attr.obj-code .
define input parameter  p-obj-type like ub.place-attr.obj-type .
define input parameter  p-pl-code  like ub.place-attr.pl-code .
define input parameter  p-value    like ub.place-attr.attr-value .
define output parameter p-ok       as logical.
define buffer buf_place-attr for ub.place-attr .
  do on error undo, return error return-value :
     p-ok = false.
     find first buf_place-attr exclusive-lock where buf_place-attr.attr-code   = p-code
                                                and buf_place-attr.obj-code    = p-obj-code
                                                and buf_place-attr.obj-type    = p-obj-type
                                                and buf_place-attr.pl-code     = p-pl-code no-error.
     if available buf_place-attr then do :
        delete buf_place-attr.
        p-ok = true.
     end.
  end.
end.
define variable vss-include-info0 as character format "x(65)" no-undo initial "@(#)$Workfile$ $Revision$".
define new global shared variable g#language as character no-undo .
if g#language <> '' and g#language <> 'rus':U then do:
  undo, return error substitute( '&1. incorrect language&2str-glbl: rus&2db: &3':U, this-procedure :file-name, chr(10), g#language  ).
end.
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
do on error undo, return error return-value :
  find first buf_place-imp no-lock where buf_place-imp.obj-type = p-obj-type
                                     and buf_place-imp.obj-code = p-obj-code
                                     and buf_place-imp.pl-code  = p-pl-code
                                     and buf_place-imp.table-version = p-table-version
                                     no-error .
  if not available buf_place-imp
  then do :
    return .
  end .
  find first buf_place exclusive-lock where buf_place.obj-type = buf_place-imp.obj-type
                                        and buf_place.obj-code = buf_place-imp.obj-code
                                        and buf_place.pl-code  = buf_place-imp.pl-code
                                        no-error .
  if not available buf_place
  then do :
    return error error-status:get-message(1).
  end .
  if buf_place-imp.max-qnty <> ? then assign buf_place.max-qnty = buf_place-imp.max-qnty .
  if buf_place-imp.d-qnty <> ?
  then do :
    run placelib_write-attr  (input "dead-balance"
        ,input buf_place.obj-code
        ,input buf_place.obj-type
        ,input buf_place.pl-code
        ,input string(buf_place-imp.d-qnty)
        ,output v-ok      )
    no-error.
  end .
  if buf_place-imp.tank-d <> ?
  then do :
    run placelib_write-attr  (input "place-diameter"
        ,input buf_place.obj-code
        ,input buf_place.obj-type
        ,input buf_place.pl-code
        ,input string(buf_place-imp.tank-d)
        ,output v-ok      )
    no-error.
  end .
  if buf_place-imp.dc-height <> ?
  then do :
    run placelib_write-attr  (input "place-dead-high"
        ,input buf_place.obj-code
        ,input buf_place.obj-type
        ,input buf_place.pl-code
        ,input string(buf_place-imp.dc-height)
        ,output v-ok      )
    no-error.
  end .
  if buf_place-imp.dnsty <> ?
  then do :
    run placelib_write-attr  (input "dens-prov"
        ,input buf_place.obj-code
        ,input buf_place.obj-type
        ,input buf_place.pl-code
        ,input string(buf_place-imp.dnsty)
        ,output v-ok      )
    no-error.
  end .
  if buf_place-imp.main-mi-code <> ?
  then do :
    run placelib_write-attr  (input "place-SI"
        ,input buf_place.obj-code
        ,input buf_place.obj-type
        ,input buf_place.pl-code
        ,input string(buf_place-imp.main-mi-code)
        ,output v-ok      )
    no-error.
  end .
  if buf_place-imp.position <> ?
  then do :
    run placelib_write-attr  (input "place-local"
        ,input buf_place.obj-code
        ,input buf_place.obj-type
        ,input buf_place.pl-code
        ,input string(buf_place-imp.position)
        ,output v-ok      )
    no-error.
  end .
  if buf_place-imp.tank-tk <> ?
  then do :
    run placelib_write-attr  (input "place-temp-coef"
        ,input buf_place.obj-code
        ,input buf_place.obj-type
        ,input buf_place.pl-code
        ,input string(buf_place-imp.tank-tk)
        ,output v-ok      )
    no-error.
  end .
  if buf_place-imp.pontoon <> ?
  then do :
    run placelib_write-attr  (input "place-ponton"
        ,input buf_place.obj-code
        ,input buf_place.obj-type
        ,input buf_place.pl-code
        ,input (if buf_place-imp.pontoon = 1 then string(yes) else string(no))
        ,output v-ok      )
    no-error.
  end .
  if buf_place-imp.wght-pntn <> ?
  then do :
    run placelib_write-attr  (input "place-ponton-mass"
        ,input buf_place.obj-code
        ,input buf_place.obj-type
        ,input buf_place.pl-code
        ,input string(buf_place-imp.wght-pntn)
        ,output v-ok      )
    no-error.
  end .
  if buf_place-imp.srfcng-pntn <> ?
  then do :
    run placelib_write-attr  (input "place-ponton-height"
        ,input buf_place.obj-code
        ,input buf_place.obj-type
        ,input buf_place.pl-code
        ,input string(buf_place-imp.srfcng-pntn)
        ,output v-ok      )
    no-error.
  end .
  find first buf_pl-level-imp no-lock where buf_pl-level-imp.obj-type = buf_place-imp.obj-type
                                        and buf_pl-level-imp.obj-code = buf_place-imp.obj-code
                                        and buf_pl-level-imp.pl-code  = buf_place-imp.pl-code
                                        and buf_pl-level-imp.table-version = buf_place-imp.table-version
                                        no-error .
  if available buf_pl-level-imp
  then do :
    for each buf_pl-level exclusive-lock where buf_pl-level.obj-type = buf_place.obj-type
                                           and buf_pl-level.obj-code = buf_place.obj-code
                                           and buf_pl-level.pl-code  = buf_place.pl-code
    :
      for each buf_pl-level-attr exclusive-lock where buf_pl-level-attr.obj-type  = buf_place.obj-type
                                                  and buf_pl-level-attr.obj-code  = buf_place.obj-code
                                                  and buf_pl-level-attr.pl-code   = buf_place.pl-code
                                                  and buf_pl-level-attr.pl-level  = buf_pl-level.pl-level
      :
        delete buf_pl-level-attr.
      end.
      delete buf_pl-level .
    end .
    for each buf_pl-level-imp no-lock where buf_pl-level-imp.obj-type = buf_place-imp.obj-type
                                        and buf_pl-level-imp.obj-code = buf_place-imp.obj-code
                                        and buf_pl-level-imp.pl-code  = buf_place-imp.pl-code
                                        and buf_pl-level-imp.table-version = buf_place-imp.table-version
    :
      create buf_pl-level .
      buffer-copy buf_pl-level-imp to buf_pl-level .
      if buf_pl-level-imp.tarir-delta <> ?
      then do :
        find first buf_pl-level-attr exclusive-lock where buf_pl-level-attr.obj-type  = buf_place-imp.obj-type
                                                      and buf_pl-level-attr.obj-code  = buf_place-imp.obj-code
                                                      and buf_pl-level-attr.pl-code   = buf_place-imp.pl-code
                                                      and buf_pl-level-attr.pl-level  = buf_pl-level.pl-level
                                                      and buf_pl-level-attr.attr-code = "tarir-delta"
                                                      no-error .
        if not available buf_pl-level-attr
        then do :
          create buf_pl-level-attr .
          assign
            buf_pl-level-attr.obj-type  = buf_place-imp.obj-type
            buf_pl-level-attr.obj-code  = buf_place-imp.obj-code
            buf_pl-level-attr.pl-code   = buf_place-imp.pl-code
            buf_pl-level-attr.pl-level  = buf_pl-level.pl-level
            buf_pl-level-attr.attr-code = "tarir-delta"
          .
        end.
        assign buf_pl-level-attr.attr-value = string(buf_pl-level-imp.tarir-delta).
      end .
      if buf_pl-level-imp.deltaV >= 0
      then do :
        find first buf_pl-level-attr exclusive-lock where buf_pl-level-attr.obj-type  = buf_place-imp.obj-type
                                                      and buf_pl-level-attr.obj-code  = buf_place-imp.obj-code
                                                      and buf_pl-level-attr.pl-code   = buf_place-imp.pl-code
                                                      and buf_pl-level-attr.pl-level  = buf_pl-level.pl-level
                                                      and buf_pl-level-attr.attr-code = "deltaV"
                                                      no-error .
        if not available buf_pl-level-attr
        then do :
          create buf_pl-level-attr .
          assign
            buf_pl-level-attr.obj-type  = buf_place-imp.obj-type
            buf_pl-level-attr.obj-code  = buf_place-imp.obj-code
            buf_pl-level-attr.pl-code   = buf_place-imp.pl-code
            buf_pl-level-attr.pl-level  = buf_pl-level.pl-level
            buf_pl-level-attr.attr-code = "deltaV"
          .
        end.
        assign buf_pl-level-attr.attr-value = string(buf_pl-level-imp.deltaV).
      end .
    end .
  end .
  find first buf_pl-level-mm-imp no-lock where buf_pl-level-mm-imp.obj-type = buf_place-imp.obj-type
                                           and buf_pl-level-mm-imp.obj-code = buf_place-imp.obj-code
                                           and buf_pl-level-mm-imp.pl-code  = buf_place-imp.pl-code
                                           and buf_pl-level-mm-imp.table-version = buf_place-imp.table-version
                                           no-error .
  if available buf_pl-level-mm-imp
  then do :
    for each buf_pl-level-mm exclusive-lock where buf_pl-level-mm.obj-type = buf_place.obj-type
                                              and buf_pl-level-mm.obj-code = buf_place.obj-code
                                              and buf_pl-level-mm.pl-code  = buf_place.pl-code
    :
      delete buf_pl-level-mm .
    end .
    for each buf_pl-level-mm-imp no-lock where buf_pl-level-mm-imp.obj-type = buf_place-imp.obj-type
                                           and buf_pl-level-mm-imp.obj-code = buf_place-imp.obj-code
                                           and buf_pl-level-mm-imp.pl-code  = buf_place-imp.pl-code
                                           and buf_pl-level-mm-imp.table-version = buf_place-imp.table-version
    :
      create buf_pl-level-mm .
      buffer-copy buf_pl-level-mm-imp to buf_pl-level-mm .
    end .
  end .
  run placelib_write-attr  (input "current-table-version"
      ,input buf_place.obj-code
      ,input buf_place.obj-type
      ,input buf_place.pl-code
      ,input string(buf_place-imp.table-version)
      ,output v-ok      )
  no-error.
  run placelib_write-attr  (input "message-table-version"
      ,input buf_place.obj-code
      ,input buf_place.obj-type
      ,input buf_place.pl-code
      ,input "applied"
      ,output v-ok      )
  no-error.
  run cur-time in this-procedure (
        output v-today
      , output v-time
  ).
  find current buf_place-imp exclusive-lock .
  assign
    buf_place-imp.status_ = 1
    buf_place-imp.corr-date = v-today
    buf_place-imp.corr-time = v-time
  .
  validate buf_place-imp .
  run str/prep1C-status-cal-tbl.p (input buf_place-imp.table-version,
                                   input buf_place-imp.pl-code,
                                   input buf_place-imp.corr-date,
                                   input buf_place-imp.corr-time,
                                   input buf_place-imp.status_)
                                   no-error .
end .
