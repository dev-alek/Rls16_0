block-level on error undo, throw.
/*

$Revision$
$Author$
$Date$
$Workfile$
$Archive$

Процедура определения наличия асхождений

Автор: Ростовцев Александр
Дата создания: 05/11/2026
Author: Aleksandr Rostovtsev
Creation date: 05/11/2026


*/
using ibs.th.str.*.
define input parameter p-db-num as integer no-undo .

define variable vss-revision    as char no-undo init "$Revision$":U .
define variable vss-author      as char no-undo init "$Author$":U .
define variable vss-date        as char no-undo init "$Date$":U .
define variable vss-workfile    as char no-undo init "$Workfile$":U .
define variable vss-archive     as char no-undo init "$Archive$":U .
define variable vss-description as char no-undo init "Процедура определения наличия расхождений".

{ cmp/trg-def.i }
{ cmp/library.i }
{ gbl/getcntxt.i def }
{ gbl/ptrlprop.i def}
{ gbl/key-rec.i }

define temp-table tt-shift-diff like ub.shift-diff
  field trkVal  as decimal
  field diff1   as decimal
  field diff2   as decimal
  field diff3   as decimal
  field isIcnt  as logical
.
define variable vPrevShiftDate  as date    no-undo. 
define variable vPrevShiftNum   as integer no-undo. 

define buffer buf_clients    for ub.clients.
define buffer shift-obj      for ub.shift-obj.
define buffer shift-diff     for ub.shift-diff.
define buffer rvs-doc        for ub.rvs-doc.
define buffer rvs-line-pump  for ub.rvs-line-pump.
define buffer goods          for ub.goods.
define buffer next_shift-obj for ub.shift-obj.

define stream prt.
{ bge/shift-diff.i }

output stream prt to shift-diff.txt.

define variable vCalcDate as date no-undo.
vCalcDate = today.
/* для отладки */
/*vCalcDate = 11/12/2026.*/

FOR EACH buf_clients WHERE
         buf_clients.db-num   = p-db-num
     AND buf_clients.obj-type = {&shop}
:
/* определим включена ли функция автоматического создания документа        */
/* инвентаризации счетчиков ТРК при переходе значения счетчиков через ноль */
{ gbl/ptrlprop.i run buf_clients.obj-type buf_clients.obj-code}
_SHIFT_OBJ:
for each shift-obj no-lock where
         shift-obj.obj-type   =  buf_clients.obj-type
     and shift-obj.obj-code   =  buf_clients.obj-code
     and shift-obj.shift-date <= vCalcDate
     and shift-obj.shift-date >= vCalcDate - 3
     and shift-obj.status_    =  {&sht-closed}
    by shift-obj.shift-date desc by shift-obj.shift-num desc 
:  /* идем по сменам за 3 предыдущих дня */
  for first shift-diff no-lock where
            shift-diff.obj-type   =  buf_clients.obj-type
        and shift-diff.obj-code   =  buf_clients.obj-code
        and shift-diff.shift-date =  shift-obj.shift-date
        and shift-diff.shift-num  =  shift-obj.shift-num
  :
    /*  если уже находили расхождений по смены, то пропускаем */
    next _SHIFT_OBJ.  
  end.

  _NOZZLE:
  for first rvs-doc no-lock where
            rvs-doc.obj-type   = buf_clients.obj-type
        and rvs-doc.obj-code   = buf_clients.obj-code
        and rvs-doc.status_    = {&fact}
        and rvs-doc.shift-date = shift-obj.shift-date
        and rvs-doc.shift-num  = shift-obj.shift-num
        and rvs-doc.rvs-type   = {&rvs-shift},
      each  rvs-line-pump no-lock where
            rvs-line-pump.rvs-code = rvs-doc.rvs-code,
      first goods no-lock where
            goods.gds-code = rvs-line-pump.gds-code
      by rvs-line-pump.pump-code by rvs-line-pump.nozzle-code
  :  /* идем по в сем ТРК и пистолетам сверок текущей смены */
    
    create tt-shift-diff.
    assign
      tt-shift-diff.obj-type    = buf_clients.obj-type
      tt-shift-diff.obj-code    = buf_clients.obj-code
      tt-shift-diff.shift-date  = shift-obj.shift-date
      tt-shift-diff.shift-num   = shift-obj.shift-num
      tt-shift-diff.pump-code   = rvs-line-pump.pump-code
      tt-shift-diff.nozzle-code = rvs-line-pump.nozzle-code
      tt-shift-diff.gds-code    = goods.gds-code
      tt-shift-diff.gds-name    = goods.gds-name
      tt-shift-diff.trkVal      = rvs-line-pump.state-el-cnt
    .
    
    /* 3.1.3.4 Проверка обнуления счетчиков ТРК */
    if not ptrlprop-avtinvpm then
    do:
      run chkResetTrk in this-procedure (
         input buf_clients.obj-type 
        ,input buf_clients.obj-code
        ,input shift-obj.shift-date
        ,input shift-obj.shift-num
        ,input rvs-line-pump.pump-code
        ,input rvs-line-pump.nozzle-code
        ,output tt-shift-diff.diff
      ).
      if tt-shift-diff.diff < 0 then 
      do:
        tt-shift-diff.description = "Расхождение возникло из-за обнуления счетчика".
        next _NOZZLE.
      end.
      tt-shift-diff.diff = 0.
    end.

    /* 3.1.3.2 */  
    run chkDiffByCheckAndTrk in this-procedure (
       input buf_clients.obj-type 
      ,input buf_clients.obj-code
      ,input shift-obj.shift-date 
      ,input shift-obj.shift-num 
      ,input rvs-line-pump.pump-code 
      ,input rvs-line-pump.nozzle-code 
      ,output tt-shift-diff.diff
    ).
    if tt-shift-diff.diff = 0 then next _NOZZLE.
    
    /* 3.1.3.3  пп.1  Анализ компенсирующих расхождений c предыдущей сменой */
    /* ищем предыдущую смену */
    run getPrevShift in this-procedure (
       input buf_clients.obj-type
      ,input buf_clients.obj-code
      ,input shift-obj.shift-date
      ,input shift-obj.shift-num
      ,output vPrevShiftDate
      ,output vPrevShiftNum
    ).
  
    if vPrevShiftDate <> ? then
    do:
      run chkDiffByCheckAndTrk in this-procedure (
         input buf_clients.obj-type 
        ,input buf_clients.obj-code
        ,input vPrevShiftDate
        ,input vPrevShiftNum
        ,input rvs-line-pump.pump-code
        ,input rvs-line-pump.nozzle-code
        ,output tt-shift-diff.diff1
      ).
      if tt-shift-diff.diff + tt-shift-diff.diff1 = 0 then
      do:
        tt-shift-diff.description = substitute(
          "Расхождение компенсируется со сменой № &1 от &2",
          vPrevShiftNum,
          string(vPrevShiftDate,"99.99.9999")
        ).     
        next _NOZZLE.
      end.
    end.

    /* 3.1.3.3  пп.2 Определение компенсирующего расхождения с следующей сменой. */
    for first next_shift-obj no-lock where 
              next_shift-obj.obj-type = buf_clients.obj-type
          and next_shift-obj.obj-code = buf_clients.obj-code
          and ((next_shift-obj.shift-date = shift-obj.shift-date and
                next_shift-obj.shift-num > shift-obj.shift-num)
           or
              next_shift-obj.shift-date > shift-obj.shift-date)
          and next_shift-obj.status_    =  {&sht-closed}
    : 
      run chkDiffByCheckAndTrk in this-procedure (
         input buf_clients.obj-type 
        ,input buf_clients.obj-code
        ,input next_shift-obj.shift-date
        ,input next_shift-obj.shift-num 
        ,input rvs-line-pump.pump-code 
        ,input rvs-line-pump.nozzle-code 
        ,output tt-shift-diff.diff1
      ).
      if tt-shift-diff.diff + tt-shift-diff.diff1 = 0 then
      do:
        tt-shift-diff.description = substitute(
          "Расхождение компенсируется со сменой № &1 от &2",
          next_shift-obj.shift-num,
          string(next_shift-obj.shift-date,"99.99.9999")
        ).     
        next _NOZZLE.
      end.
    end.

    
    /* 3.1.3.3  пп.3 Определение потенциального-компенсирующего расхождения со следующей сменой */
    for first next_shift-obj no-lock where 
              next_shift-obj.obj-type = buf_clients.obj-type
          and next_shift-obj.obj-code = buf_clients.obj-code
          and ((next_shift-obj.shift-date = shift-obj.shift-date and
                next_shift-obj.shift-num > shift-obj.shift-num)
           or
              next_shift-obj.shift-date > shift-obj.shift-date)
          and next_shift-obj.status_    =  {&sht-current}
    : 
      run checkDiffNextShift in this-procedure (
         input buf_clients.obj-type 
        ,input buf_clients.obj-code
        ,input shift-obj.shift-date 
        ,input shift-obj.shift-num 
        ,input rvs-line-pump.pump-code 
        ,input rvs-line-pump.nozzle-code 
        ,output tt-shift-diff.diff3
      ).
      if abs(tt-shift-diff.diff) = abs(tt-shift-diff.diff3) then
      do:
        tt-shift-diff.description = "Расхождение потенциально компенсируется со следующей сменой".
        next _NOZZLE.
      end.
    end.
    
    /* 3.1.3.5  Анализ расхождения счетчиков в документе инвентаризации счетчиков ТРК */
    run checkIcntDoc in this-procedure (
       input buf_clients.obj-type 
      ,input buf_clients.obj-code
      ,input shift-obj.shift-date 
      ,input shift-obj.shift-num 
      ,input rvs-line-pump.pump-code 
      ,input rvs-line-pump.nozzle-code 
      ,input tt-shift-diff.diff
      ,output tt-shift-diff.isIcnt
    ).
    if tt-shift-diff.isIcnt then
    do:
      tt-shift-diff.description = "Расхождение возникло из-за инвентаризации счетчиков ТРК".
      next _NOZZLE.
    end.
    
    if abs(tt-shift-diff.diff) < 1 then
    do:
      tt-shift-diff.description = "Объем расхождения не превышает 1 л".
      next _NOZZLE.
    end.

  end.  /* for first rvs-doc */
  
end.
END.

put stream prt unformatted
  " " skip(1).
for each tt-shift-diff no-lock
    break by tt-shift-diff.shift-date desc by tt-shift-diff.shift-num desc
    by tt-shift-diff.pump-code by tt-shift-diff.nozzle-code:
  if last-of(tt-shift-diff.shift-num) then
    put stream prt unformatted fill("-",70) skip.
  put stream prt unformatted
    tt-shift-diff.shift-date format "99.99.9999" "/"
    tt-shift-diff.shift-num format "9"
    tt-shift-diff.pump-code format ">>9"
    tt-shift-diff.nozzle-code format ">>9" " "
    tt-shift-diff.gds-name format "X(20)" " "
    tt-shift-diff.diff format "->>>>>>>>>>>9.99"
    tt-shift-diff.trkVal format ">>>>>>>>>>>9.99" " "
    tt-shift-diff.description format "X(60)"
    skip
  .
end.
output stream prt close.

for each tt-shift-diff no-lock where
         tt-shift-diff.diff <> 0
on error undo, return error:
  create shift-diff.
  buffer-copy tt-shift-diff to shift-diff no-error.
  if error-status:error then
  do:
    undo, return error "Ошибка записи в БД: " + error-status:get-message(1).
  end.
end.

return.