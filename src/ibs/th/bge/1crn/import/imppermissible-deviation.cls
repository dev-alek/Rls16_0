/*

$Revision: 03fdc2c69603, 3168, rls $
$Author: SSlivenko $
$Date: 2022/12/27 12:54:23 $
$Workfile: permissible-deviation.cls $
$Archive: ibs/th/bge/1crn/import/permissible-deviation.cls $

Класс импорта данных permissible-deviation из 1С

Автор: Шкляр Елена
Дата создания: 26/09/17
Author: Shklyar Elena
Creation date: 26/09/17

*/

using Progress.Lang.*.
using ibs.th.bge.1crn.subjects.*.
using ibs.th.gbl.*.
block-level on error undo, throw.

class ibs.th.bge.1crn.import.imppermissible-deviation implements ibs.th.bge.1crn.import.iimpsubject: 
  
  { cmp/str-glbl.i class }

  define buffer buf_shift-param for ub.shift-param .

  define property Msg as character no-undo
    get. 
    set.

  /*------------------------------------------------------------------------------
   Purpose:
   Notes:
  ------------------------------------------------------------------------------*/

  method public logical Excute( subjectObj as class ibs.th.bge.1crn.subjects.isubject ):

    define variable ri           as recid no-undo .
    define variable permissible as class permissible-deviations no-undo.
    define buffer buf_clients for ub.clients .
    
    find first ub.sys-ctrl no-lock.
    find first buf_clients where buf_clients.db-num = ub.sys-ctrl.db-num.
    permissible = cast (subjectObj, permissible-deviations).
    
    if permissible:code_ = 0 or permissible:code_ = ? then 
    do:
      Msg = "Код интеграции допустимого отклонения не задано".
      return error Msg .
    end.
    if permissible:name_ = "" or permissible:name_ = ? then 
    do:
      Msg = "Наименование допустимого отклонения с кодом " + string(permissible:code_) + ". Не задано название" .
      return error Msg .
    end.  

      find first buf_shift-param exclusive-lock where 
      buf_shift-param.obj-code = 0 and 
      buf_shift-param.obj-type = "" and
      buf_shift-param.shift-date = 01.01.1900  no-error .
      if not available (buf_shift-param) then do:
        create buf_shift-param .
        assign
        buf_shift-param.obj-code = 0
        buf_shift-param.obj-type = ""
        buf_shift-param.shift-date = 01.01.1900
        .
      end.
      case permissible:code_:
       when 1 then buf_shift-param.prc-dev-mass = decimal(permissible:value_) .
       when 2 then buf_shift-param.dev-paid-trans = decimal(permissible:value_) .    
      end.
      
  end method.
end class.