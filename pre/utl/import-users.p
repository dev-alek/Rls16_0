block-level on error undo, throw.
define input parameter parparentproc as handle no-undo.
define variable vss-revision    as character no-undo init "$Revision$":U .
define variable vss-author      as character no-undo init "$Author$":U .
define variable vss-date        as character no-undo init "$Date$":U .
define variable vss-workfile    as character no-undo init "$Workfile: import-users.p $":U .
define variable vss-archive     as character no-undo init "$Archive$":U .
define variable vss-description as character no-undo init "Импорт пользователей ".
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
define variable vss-include-info0 as character format "x(65)" no-undo initial "@(#)$Workfile$ $Revision$".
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
define variable vss-include-info1 as character format "X(65)" no-undo
initial "@(#)$Workfile$ $Revision$".
define temp-table temp_onewin_items no-undo
    field itm-key       as integer
    field itmExtKey     as character
    field itmName       as character
    field itmDesc       as character
    field itmSelected   as logical
    index pi is primary unique
        itm-key
    index ie
        itmExtKey
.
define temp-table temp_onewin_itemsSelected no-undo
    field its-key   as integer
    field itm-key   as integer
    field itmExtKey as character
    index pi is primary unique
        its-key
    index im
        itm-key
.
define variable v-onewin1-itm-key    as integer      no-undo.
procedure onewin_clear :
    define buffer buf_temp_onewin_items        for temp_onewin_items.
do
for buf_temp_onewin_items
on error undo, return error
:
    empty temp-table buf_temp_onewin_items.
end.
end procedure.
procedure onewin_add-item :
define input parameter p-ext-key   as character        no-undo.
define input parameter p-item-name as character        no-undo.
define input parameter p-item-desc as character        no-undo.
define input parameter p-selected  as logical          no-undo.
    define buffer buf_temp_onewin_items        for temp_onewin_items.
do
for buf_temp_onewin_items
on error undo, return error
:
    find last buf_temp_onewin_items no-error.
    if available buf_temp_onewin_items then do:
      v-onewin1-itm-key = buf_temp_onewin_items.itm-key.
    end.
    else do:
      v-onewin1-itm-key = 0.
    end.
    assign
        v-onewin1-itm-key = v-onewin1-itm-key + 1
    .
    create buf_temp_onewin_items.
    assign
    buf_temp_onewin_items.itm-key      = v-onewin1-itm-key
    buf_temp_onewin_items.itmExtKey    = p-ext-key
    buf_temp_onewin_items.itmName      = p-item-name
    buf_temp_onewin_items.itmDesc      = p-item-desc
    buf_temp_onewin_items.itmSelected  = p-selected
    .
end.
end procedure.
procedure onewin_create-selection :
define input parameter p-itm-key as integer no-undo .
define input parameter p-itmextkey as character no-undo .
define variable v-counter as integer no-undo .
define buffer buf_temp_onewin_itemsSelected for temp_onewin_itemsSelected .
do
on error undo, return error
:
  find last buf_temp_onewin_itemsSelected use-index pi no-error.
  if available buf_temp_onewin_itemsSelected then do:
    v-counter = buf_temp_onewin_itemsSelected.its-key.
  end.
  find first buf_temp_onewin_itemsSelected where
       buf_temp_onewin_itemsSelected.itm-key = p-itm-key no-error.
  if not available buf_temp_onewin_itemsSelected then do:
    create buf_temp_onewin_itemsSelected.
    assign
    buf_temp_onewin_itemsSelected.its-key   = v-counter + 1
    v-counter = v-counter + 1
    buf_temp_onewin_itemsSelected.itm-key   = p-itm-key
    buf_temp_onewin_itemsSelected.itmExtKey = p-itmExtKey
    .
  end.
end.
end procedure.
procedure onewin_check-item :
define input parameter p-ext-key   as character        no-undo.
define output parameter p-exists as logical no-undo .
define buffer buf_temp_onewin_items for temp_onewin_items.
find first buf_temp_onewin_items where
buf_temp_onewin_items.itmExtKey    = p-ext-key no-error.
if available buf_temp_onewin_items then do:
  p-exists = yes.
end.
end procedure.
define variable vss-include-info2 as character format "x(65)" no-undo initial "@(#)$Workfile$ $Revision$".
  define variable v-cntxt-db-num        as integer   no-undo .
  define variable v-cntxt-userid        as character no-undo .
  define variable v-cntxt-level         as character no-undo .
  define variable v-cntxt-host-code-obj as integer   no-undo .
  define variable v-cntxt-obj-type      as character no-undo .
  define variable v-cntxt-obj-code      as integer   no-undo .
  define variable v-cntxt-db-num-obj    as integer   no-undo .
  define variable v-cntxt-is-admin      as logical   no-undo .
def temp-table tt-user no-undo
    field line-num as int
    field fio      as char
    field azs      as char
    field password as char
    field login    as char
    field comment  as char
    .
define variable file-name         as character no-undo.
define variable glog              as logical   no-undo.
define variable i1                as integer   no-undo.
define variable s                 as character no-undo.
define variable v-ext             as character no-undo.
define variable v-count           as integer   no-undo.
define variable r-azs             as character no-undo.
define variable r-fio             as character no-undo.
define variable r-password        as character no-undo.
define variable mExcelApplication as component-handle no-undo.
define variable mWorkBook         as component-handle no-undo.
define variable mWorkSheet        as component-handle no-undo.
define variable mMaxNoLine        as integer   no-undo init 10.
define variable vLine             as integer   no-undo.
define variable vChLine           as character no-undo.
define variable v-azs             as character no-undo.
define variable v-fio             as character no-undo.
define variable v-password        as character no-undo.
define variable vNoLine           as integer   no-undo.
define variable v-role-code       as integer   no-undo.
define variable v-role-name       as character no-undo.
define variable v-cur-ext-key     as character no-undo.
define variable v-accepted        as logical   no-undo.
define variable v-login-res       as character no-undo.
define variable v-ok-count        as integer   no-undo init 0.
define variable v-err-count       as integer   no-undo init 0.
define variable vss-include-info3 as character format "x(65)" no-undo initial "@(#)$Workfile$ $Revision$".
  run mainmenu_getcntxt in parparentproc
    (output v-cntxt-db-num
    ,output v-cntxt-userid
    ,output v-cntxt-level
    ,output v-cntxt-host-code-obj
    ,output v-cntxt-obj-type
    ,output v-cntxt-obj-code
    ,output v-cntxt-db-num-obj
    ,output v-cntxt-is-admin
    ) .
if v-cntxt-db-num <> 0 then do:
  message "Данная утилита может работать только в TБД." view-as alert-box error.
  return.
end.
glog = no.
message
"Импорт пользователей из файла" skip
"Продолжить?"
view-as alert-box question buttons yes-no update glog.
if glog <> true then return.
run onewin_clear in this-procedure.
for each action-post no-lock:
    run onewin_add-item in this-procedure (
        input string(action-post.action-post-code),
        input action-post.action-post-name,
        input "",
        input no
    ).
end.
run gbl/onewin.w (
      input parparentproc
    , input 2
    , input "Выбор Роли"
    , input "":U
    , input "":U
    , input table temp_onewin_items
    , output table temp_onewin_itemsSelected
    , output v-cur-ext-key
    , output v-accepted
).
if v-accepted = no then do:
    return.
end.
if v-cur-ext-key <> "" then do:
    v-role-code = integer(v-cur-ext-key).
    find first action-post no-lock where action-post.action-post-code = v-role-code no-error.
    if available action-post then v-role-name = action-post.action-post-name.
    message "Выбрана роль: " + v-role-name + " (Код: " + string(v-role-code) + ")" view-as alert-box.
end.
if v-accepted = no then do:
    return.
end.
run waitfram-show in this-procedure ("Чтение файла...").
define variable mFileName as character no-undo init "cash-param.xslx".
define variable varlog as logical no-undo.
system-dialog get-file mFileName title "Выберите файл для загрузки эталонных параметров кассы"
    filters "MS Excel (*.xls,*.xlsx)" "*.xls,*.xlsx",
            "Все файлы" "*.*"
    initial-filter 1
    must-exist
    update varlog.
if not varlog then return error "Отказ от импорта" .
assign
   file-info:file-name = mFileName
   file-name           = file-info:full-pathname
.
if length(file-name) > 0 then .
else return error substitute("Не найден файл &1", mFileName).
if glog = false then do:
    run waitfram-hide in this-procedure.
    return.
end.
v-ext = entry(num-entries(file-name, "."), file-name, ".").
create "Excel.Application":U mExcelApplication no-error.
if error-status:error then do:
    run waitfram-hide in this-procedure.
    message "Ошибка при запуске Excel" skip error-status:get-message(1) view-as alert-box error.
    return.
end.
mExcelApplication:DisplayAlerts = no.
mWorkBook = mExcelApplication:WorkBooks:Open(file-name).
mWorkSheet = mWorkBook:Sheets:Item(1).
loopbl:
do vLine = 1 to 1000000:
    vChLine = string(vLine).
    v-azs = ''.
    v-fio = ''.
    v-password = ''.
    v-azs = mWorkSheet:Range("B" + vChLine):FORMULA no-error.
    if v-azs = ? then v-azs = mWorkSheet:Range("B" + vChLine):VALUE no-error.
    v-fio = mWorkSheet:Range("E" + vChLine):FORMULA no-error.
    if v-fio = ? then v-fio = mWorkSheet:Range("E" + vChLine):VALUE no-error.
    v-password = mWorkSheet:Range("H" + vChLine):FORMULA no-error.
    if v-password = ? then v-password = mWorkSheet:Range("H" + vChLine):VALUE no-error.
    if length(v-azs) > 0
    or length(v-fio) > 0
    or length(v-password) > 0 then do:
        vNoLine = 0.
    end.
    else do:
        vNoLine = vNoLine + 1.
        if vNoLine > mMaxNoLine then leave loopbl.
        else next loopbl.
    end.
    if vLine = 1 then next loopbl.
    create tt-user.
    tt-user.line-num = vLine - 1.
    tt-user.azs      = v-azs.
    tt-user.fio      = v-fio.
    tt-user.password = v-password.
    release tt-user.
end.
mExcelApplication:QUIT().
release object mWorkSheet.
release object mWorkBook.
release object mExcelApplication.
run waitfram-hide in this-procedure.
for each tt-user:
    v-login-res = "".
    if trim(tt-user.fio) = "" then do:
        tt-user.comment = "Ошибка: Пустое ФИО".
        v-err-count = v-err-count + 1.
        next.
    end.
    find first clients where clients.obj-type = "маг"
                         and clients.obj-code = integer(tt-user.azs) no-lock no-error.
    if not available clients then do:
        tt-user.comment = "Ошибка: АЗК " + tt-user.azs + " не найден в справочнике".
        v-err-count = v-err-count + 1.
        next.
    end.
    if clients.db-num = ? then do:
        tt-user.comment = "Ошибка: у АЗК " + tt-user.azs + " не задан db-num в clients".
        v-err-count = v-err-count + 1.
        next.
    end.
    run process-user-row (tt-user.fio, tt-user.azs, tt-user.password, v-role-code,
                          clients.db-num, clients.host-code, output v-login-res) no-error.
    tt-user.login = v-login-res.
    if error-status:error or return-value <> "" then do:
        if error-status:error then
            tt-user.comment = error-status:get-message(1).
        else
            tt-user.comment = return-value.
        v-err-count = v-err-count + 1.
    end.
    else do:
        v-ok-count = v-ok-count + 1.
    end.
end.
run export-results in this-procedure.
FUNCTION generate-login RETURNS CHARACTER (
    INPUT p-fio AS CHARACTER,
    INPUT p-azs AS CHARACTER
):
    DEFINE VARIABLE v-base   AS CHARACTER NO-UNDO.
    DEFINE VARIABLE v-words  AS CHARACTER EXTENT 3 NO-UNDO.
    DEFINE VARIABLE v-char   AS CHARACTER NO-UNDO.
    DEFINE VARIABLE v-clean  AS CHARACTER NO-UNDO.
    DEFINE VARIABLE v-login  AS CHARACTER NO-UNDO.
    DEFINE VARIABLE v-cnt    AS INTEGER   NO-UNDO.
    DEFINE VARIABLE v-suffix AS CHARACTER NO-UNDO.
    DEFINE VARIABLE i        AS INTEGER   NO-UNDO.
    DEFINE VARIABLE v-fio    AS CHARACTER NO-UNDO.
    v-fio = TRIM(p-fio).
    DO WHILE INDEX(v-fio, "  ") > 0:
        v-fio = REPLACE(v-fio, "  ", " ").
    END.
    i = 1.
    DO WHILE i <= 3 AND i <= NUM-ENTRIES(v-fio, " "):
        v-words[i] = SUBSTRING(ENTRY(i, v-fio, " "), 1, 1).
        i = i + 1.
    END.
    v-base = v-words[1] + v-words[2] + v-words[3]  .
    v-base = LC(v-base).
    DO i = 1 TO LENGTH(v-base):
        v-char = SUBSTRING(v-base, i, 1).
        IF (v-char >= "а" AND v-char <= "я")
        OR v-char = "ё"
        OR (v-char >= "0" AND v-char <= "9") THEN
            v-clean = v-clean + v-char.
    END.
    v-base = v-clean.
    IF LENGTH(v-base) > 62 THEN
        v-base = SUBSTRING(v-base, 1, 62).
    v-login = v-base.
    v-cnt = 1.
    DO WHILE CAN-FIND(FIRST user-login WHERE user-login.user-login = v-login):
        v-suffix = STRING(v-cnt).
        IF LENGTH(v-base + v-suffix) > 64 THEN
            v-login = SUBSTRING(v-base, 1, 64 - LENGTH(v-suffix)) + v-suffix.
        ELSE
            v-login = v-base + v-suffix.
        v-cnt = v-cnt + 1.
    END.
    RETURN v-login.
END FUNCTION.
PROCEDURE process-user-row :
    define input parameter p-fio       as character no-undo.
    define input parameter p-azk       as character no-undo.
    define input parameter p-password  as character no-undo.
    define input parameter p-role-code as integer   no-undo.
    define input parameter p-db-num    as integer   no-undo.
    define input parameter p-host-code as integer   no-undo.
    define output parameter o-login    as character no-undo.
    define buffer buf-user-account for user-account.
    define buffer buf-user-obj for user-obj.
    define buffer buf-action-post-user-login for action-post-user-login.
    define variable v-last      as character no-undo.
    define variable v-first     as character no-undo.
    define variable v-middle    as character no-undo.
    define variable v-cnt       as integer   no-undo.
    define variable v-find-id   as character no-undo.
    define variable v-obj-type  as character no-undo init "маг".
    v-last   = entry(1, p-fio, " ").
    v-first  = if num-entries(p-fio, " ") >= 2 then entry(2, p-fio, " ") else "".
    v-middle = if num-entries(p-fio, " ") >= 3 then entry(3, p-fio, " ") else "".
    find buf-user-account
        where buf-user-account.last-name   = v-last
          and buf-user-account.first-name  = v-first
          and buf-user-account.second-name = v-middle
          and buf-user-account.status_     = 0
    no-lock no-error.
    if not available  buf-user-account
    then do:
       if ambiguous buf-user-account
       then do:
          block-role:
          for each buf-user-account
             where buf-user-account.last-name   = v-last
               and buf-user-account.first-name  = v-first
               and buf-user-account.second-name = v-middle
               and buf-user-account.status_     = 0
          no-lock:
             find first action-post-user-login no-lock
                  where action-post-user-login.db-num           = 0
                    and action-post-user-login.action-head-code = 0
                    and action-post-user-login.user-id          = buf-user-account.user-id
                    and action-post-user-login.action-post-code = p-role-code no-error.
             if available action-post-user-login
             then
                leave block-role.
          end.
       end.
       if not available buf-user-account
       then
          run create-new-user-account (v-last, v-first, v-middle, output v-find-id).
       else
          v-find-id = buf-user-account.user-id.
    end.
    else
       v-find-id = buf-user-account.user-id.
    run add-obj  (p-db-num, v-find-id, "маг", p-azk).
    run add-host (p-db-num, v-find-id, p-host-code).
    run update-or-create-login (v-find-id, p-fio, p-azk, p-password, p-db-num, output o-login).
    run assign-role-to-user (v-find-id, p-role-code, 0, 0).
end procedure.
procedure create-new-user-account :
    define input parameter p-last      as character no-undo.
    define input parameter p-first     as character no-undo.
    define input parameter p-middle    as character no-undo.
    define output parameter p-new-id   as character no-undo.
    define variable v-new-id   as character no-undo.
    v-new-id = substitute("&1-&2", v-cntxt-db-num, next-value(s-user-id)).
    create user-account.
    assign
       user-account.user-id     = v-new-id
       user-account.status_     = 0
       user-account.nik         = p-last + " " + p-first + " " + p-middle
       user-account.last-name   = p-last
       user-account.first-name  = p-first
       user-account.second-name = p-middle
    .
    assign p-new-id = v-new-id.
end.
procedure add-obj:
   define input parameter i-db-num    as integer   no-undo.
   define input parameter i-user-id   as character no-undo.
   define input parameter i-obj-type  as character no-undo.
   define input parameter i-obj-code  as character no-undo.
   define variable v-obj-type as character no-undo init "маг".
   define buffer user-obj for ub.user-obj.
   find first user-obj where user-obj.db-num   = i-db-num
                         and user-obj.user-id  = i-user-id
                         and user-obj.obj-type = i-obj-type
                         and user-obj.obj-code = integer(i-obj-code)
   no-lock no-error.
   if not available user-obj
   then do:
        create user-obj.
        assign
            user-obj.db-num   = i-db-num
            user-obj.user-id  = i-user-id
            user-obj.obj-type = i-obj-type
            user-obj.obj-code = integer(i-obj-code)
            .
   end.
end.
procedure add-host:
   define input parameter i-db-num    as integer   no-undo.
   define input parameter i-user-id   as character no-undo.
   define input parameter i-host-code as integer   no-undo.
   define buffer user-host for ub.user-host.
   find first user-host where user-host.db-num    = i-db-num
                          and user-host.user-id   = i-user-id
                          and user-host.host-code = i-host-code
   no-lock no-error.
   if not  available user-host
   then do:
      create user-host.
      assign
         user-host.db-num    = i-db-num
         user-host.user-id   = i-user-id
         user-host.host-code = i-host-code
      .
   end.
end procedure.
procedure update-or-create-login :
   define input  parameter p-user-id    as character no-undo.
   define input  parameter p-fio        as character no-undo.
   define input  parameter p-azk        as character no-undo.
   define input  parameter p-password   as character no-undo.
   define input  parameter p-db-num     as integer   no-undo.
   define output parameter o-login-name as character no-undo.
   define buffer buf-user-login      for user-login.
   define buffer buf-user-login-attr for user-login-attr.
   find first buf-user-login
        where buf-user-login.user-id = p-user-id
          and buf-user-login.status_ = 0
   no-lock no-error.
   if not available buf-user-login
   then do:
      o-login-name = generate-login(p-fio, p-azk).
   end.
   else do:
      o-login-name = buf-user-login.user-login.
      find first buf-user-login where buf-user-login.user-id ne p-user-id
                            and buf-user-login.status_       eq 0
                            and buf-user-login.user-login    eq o-login-name
                            and buf-user-login.db-num        eq p-db-num
      no-lock no-error.
      if available buf-user-login
      then
         o-login-name = generate-login(p-fio, p-azk).
   end.
   find first buf-user-login where buf-user-login.db-num     = p-db-num
                               and buf-user-login.user-id    = p-user-id
   no-lock no-error.
   if not available buf-user-login
   then do:
      create buf-user-login.
      assign
         buf-user-login.db-num     = p-db-num
         buf-user-login.user-id    = p-user-id
         buf-user-login.user-login = o-login-name
      .
   end.
   else do:
      find first buf-user-login where buf-user-login.db-num     = p-db-num
                                  and buf-user-login.user-id    = p-user-id
      exclusive-lock.
      buf-user-login.status_    = 0.
   end.
   define variable v-encode-value as character no-undo.
   run adm/pswd-enc.p ( input  encode( p-password )
                      , output v-encode-value
                        ) .
   assign
      buf-user-login.status_    = 0
      buf-user-login.user-password-encoded = encode( v-encode-value )
   .
   find first buf-user-login-attr exclusive-lock
        where buf-user-login-attr.db-num  = p-db-num
          and buf-user-login-attr.user-id = p-user-id
          and buf-user-login-attr.attr-code = "ChangPwdNextConect" no-error.
   if available buf-user-login-attr
   then do:
      assign buf-user-login-attr.attr-value = "0".
   end.
   else do:
      create buf-user-login-attr.
      assign
         buf-user-login-attr.db-num    = p-db-num
         buf-user-login-attr.user-id   = p-user-id
         buf-user-login-attr.attr-code = "ChangPwdNextConect"
         buf-user-login-attr.attr-value = "0"
      .
   end.
end procedure.
PROCEDURE assign-role-to-user :
    define input parameter p-user-id         as character no-undo.
    define input parameter p-role-code       as integer   no-undo.
    define input parameter p-db-num          as integer   no-undo.
    define input parameter p-action-head-code as integer   no-undo.
    find first action-post-user-login exclusive-lock
        where action-post-user-login.db-num           = p-db-num
          and action-post-user-login.action-head-code = p-action-head-code
          and action-post-user-login.user-id          = p-user-id
          and action-post-user-login.action-post-code = p-role-code no-error.
    if not available action-post-user-login then do:
        create action-post-user-login.
        assign
            action-post-user-login.db-num           = p-db-num
            action-post-user-login.action-head-code = p-action-head-code
            action-post-user-login.user-id          = p-user-id
            action-post-user-login.action-post-code = p-role-code
            .
    end.
END PROCEDURE.
PROCEDURE export-results :
    define variable v-xml  as character no-undo.
    define variable v-xsl  as character no-undo.
    define variable o-rep  as Ibs.Th.Gbl.rep-out no-undo.
    v-xml = session:temp-directory + "users_import.xml".
    v-xsl = session:temp-directory + "users_import.xsl".
    output to value(v-xml) convert target "UTF-8".
    put unformatted '<?xml version="1.0" encoding="UTF-8"?>' skip.
    put unformatted "<tt-users>" skip.
    for each tt-user no-lock:
        put unformatted "<tt-user>" skip.
        put unformatted "<line-num>" string(tt-user.line-num) "</line-num>" skip.
        put unformatted "<azs>" tt-user.azs "</azs>" skip.
        put unformatted "<fio>" tt-user.fio "</fio>" skip.
        put unformatted "<password>" tt-user.password "</password>" skip.
        put unformatted "<login>" tt-user.login "</login>" skip.
        put unformatted "<comment>" tt-user.comment "</comment>" skip.
        put unformatted "</tt-user>" skip.
    end.
    put unformatted "</tt-users>" skip.
    output close.
    output to value(v-xsl) convert target "UTF-8".
    put unformatted '<?xml version="1.0" encoding="UTF-8"?>' skip.
    put unformatted '<xsl:stylesheet version="1.0" xmlns:xsl="http://www.w3.org/1999/XSL/Transform">' skip.
    put unformatted '<xsl:template match="/">' skip.
    put unformatted '<html><body><table border="1">' skip.
    put unformatted '<tr>' skip.
    put unformatted '<th>Строка</th><th>АЗК</th><th>ФИО</th><th>Пароль</th><th>Логин</th><th>Комментарий</th>' skip.
    put unformatted '</tr>' skip.
    put unformatted '<xsl:for-each select="tt-users/tt-user">' skip.
    put unformatted '<tr>' skip.
    put unformatted '<td><xsl:value-of select="line-num"/></td>' skip.
    put unformatted '<td><xsl:value-of select="azs"/></td>' skip.
    put unformatted '<td><xsl:value-of select="fio"/></td>' skip.
    put unformatted '<td><xsl:value-of select="password"/></td>' skip.
    put unformatted '<td><xsl:value-of select="login"/></td>' skip.
    put unformatted '<td><xsl:value-of select="comment"/></td>' skip.
    put unformatted '</tr>' skip.
    put unformatted '</xsl:for-each>' skip.
    put unformatted '</table></body></html>' skip.
    put unformatted '</xsl:template>' skip.
    put unformatted '</xsl:stylesheet>' skip.
    output close.
    o-rep = NEW Ibs.Th.Gbl.rep-out().
    o-rep:office(v-xml, v-xsl).
    os-delete value(v-xsl) no-error.
    message "Загрузка завершена." skip
            "Успешно загружено: " + string(v-ok-count) skip
            "Ошибок: " + string(v-err-count) skip
            "Файл с результатами: " + REPLACE(v-xml, ".xml", ".xls")
            view-as alert-box information.
END PROCEDURE.
