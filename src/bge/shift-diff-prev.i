/* показание счётчика ТРК на конец смены  */
procedure getValueTrk:
  define input  parameter iObjType      as   character           no-undo .
  define input  parameter iObjCode      as   integer             no-undo .
  define input  parameter iShiftDate    as   date                no-undo .
  define input  parameter iShiftNum     as   integer             no-undo .
  define input  parameter iPumpCode     as   integer             no-undo .
  define input  parameter iNozzleCode   as   integer             no-undo .
  define output parameter oCountValue   as   decimal             no-undo .
  define output parameter oRvsCode      as   character           no-undo .

  define buffer rvs-doc       for ub.rvs-doc.
  define buffer rvs-line-pump for ub.rvs-line-pump.


  /* ищем предыдущую сверку и берем там значение на конец смены */
  for first rvs-doc no-lock where
            rvs-doc.obj-type   = iObjType
        and rvs-doc.obj-code   = iObjCode
        and rvs-doc.shift-date = iShiftDate
        and rvs-doc.shift-num  = iShiftNum
        and rvs-doc.status_    = {&fact}
        and rvs-doc.rvs-type   = {&rvs-shift}
  :
    for first rvs-line-pump no-lock where
              rvs-line-pump.rvs-code    = rvs-doc.rvs-code
          and rvs-line-pump.pump-code   = iPumpCode
          and rvs-line-pump.nozzle-code = iNozzleCode
    : 
      assign
        oCountValue = rvs-line-pump.state-el-cnt
        oRvsCode    = rvs-doc.rvs-code
      .
    end.
  end.

  return.
end procedure.

/* поиск предыдущей смены */
procedure getPrevShift:
  define input  parameter iObjType      as   character           no-undo .
  define input  parameter iObjCode      as   integer             no-undo .
  define input  parameter iShiftDate    as   date                no-undo .
  define input  parameter iShiftNum     as   integer             no-undo .
  define output parameter oShiftDate    as   date                no-undo .
  define output parameter oShiftNum     as   integer             no-undo .

  define buffer prev_shift-obj     for ub.shift-obj.

  for last prev_shift-obj no-lock where 
           prev_shift-obj.obj-type = iObjType
       and prev_shift-obj.obj-code = iObjCode
       and ((prev_shift-obj.shift-date = iShiftDate and
             prev_shift-obj.shift-num < iShiftNum)
           or
             prev_shift-obj.shift-date < iShiftDate)
       and prev_shift-obj.status_    =  {&sht-closed}
  :  
    assign
      oShiftDate = prev_shift-obj.shift-date
      oShiftNum  = prev_shift-obj.shift-num
    .
  end.
  return.
end procedure.
