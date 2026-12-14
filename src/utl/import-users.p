block-level on error undo, throw.
define input parameter parparentproc as handle no-undo.

define variable vss-revision    as character no-undo init "$Revision$":U .
define variable vss-author      as character no-undo init "$Author$":U .
define variable vss-date        as character no-undo init "$Date$":U .
define variable vss-workfile    as character no-undo init "$Workfile: import-users.p $":U .
define variable vss-archive     as character no-undo init "$Archive$":U .
define variable vss-description as character no-undo init "Импорт пользователей ".

{ cmp/vssrevis.i }
{ cmp/str-glbl.i }
{ gbl/waitfram.i }
{ gbl/onewin.i }
{ gbl/getcntxt.i def }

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

/* Счетчики для итогового сообщения */
define variable v-ok-count        as integer   no-undo init 0.
define variable v-err-count       as integer   no-undo init 0.

{ gbl/getcntxt.i get }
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

/* выбор роли  */ 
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
    , input 2 /* одиночный выбор */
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

/*-------------------*/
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

/*if v-ext <> "xls" then do:                                                     */
/*    run waitfram-hide in this-procedure.                                       */
/*    message "Выбранный файл не является форматом .xls" view-as alert-box error.*/
/*    return.                                                                    */
/*end.                                                                           */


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

    /* Ищем магазин в clients, чтобы узнать его db-num и host-code */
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

    /* Передаем db-num и host-code из справочника clients */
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
    
    v-base = v-words[1] + v-words[2] + v-words[3] /* + TRIM(p-azs) */ .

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
/*        IF LENGTH(v-suffix) = 1 THEN v-suffix = "0" + v-suffix.*/
        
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
          and buf-user-login.status_ = {&bef-user-status-normal}
   no-lock no-error.
         
   if not available buf-user-login 
   then do:
      o-login-name = generate-login(p-fio, p-azk).
   end.
   else do:
      o-login-name = buf-user-login.user-login.
      
      find first buf-user-login where buf-user-login.user-id ne p-user-id
                            and buf-user-login.status_       eq {&bef-user-status-normal}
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
      buf-user-login.status_    = {&bef-user-status-normal}.
   
   end.
   define variable v-encode-value as character no-undo.
        /* даже если уже существует, принудительно прописываем */
   run adm/pswd-enc.p ( input  encode( p-password )
                      , output v-encode-value
                        ) .
   assign
      buf-user-login.status_    = {&bef-user-status-normal} 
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

    /* Формируем пути во временной папке */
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