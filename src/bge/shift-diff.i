{ bge\shift-diff-prev.i }

/* Расчет расхождения объема по кассовым чекам и счетчикам ТРК. */
procedure chkDiffByCheckAndTrk:
  define input  parameter iObjType      as   character           no-undo .
  define input  parameter iObjCode      as   integer             no-undo .
  define input  parameter iShiftDate    as   date                no-undo .
  define input  parameter iShiftNum     as   integer             no-undo .
  define input  parameter iPumpCode     as   integer             no-undo .
  define input  parameter iNozzleCode   as   integer             no-undo .
  define output parameter oRes          as   decimal             no-undo .
    
  define buffer buf_chk-doc        for ub.chk-doc.
  define buffer buf_chk-gds        for ub.chk-gds.
  define buffer buf_inkas          for ub.inkas.
  
  define variable vTrkValueBeg    as decimal   no-undo. 
  define variable vTrkValueEnd    as decimal   no-undo. 
  define variable vWasSaled       as decimal   no-undo. 
  define variable vPrevShiftDate  as date      no-undo. 
  define variable vPrevShiftNum   as integer   no-undo. 
  define variable vRvsCode        as character no-undo. 
  
  /* ищем предыдущую смену */
  run getPrevShift in this-procedure (
     input iObjType
    ,input iObjCode
    ,input iShiftDate
    ,input iShiftNum 
    ,output vPrevShiftDate
    ,output vPrevShiftNum
  ).
  
  if vPrevShiftDate <> ? then
  do:
    /* Получаем значение ТРК на начало смены */
    run getValueTrk in this-procedure (
       input iObjType
      ,input iObjCode
      ,input vPrevShiftDate
      ,input vPrevShiftNum
      ,input iPumpCode
      ,input iNozzleCode
      ,output vTrkValueBeg
      ,output vRvsCode
    ).
  end.
  
  /* Получаем значение ТРК на конец смены */
  run getValueTrk in this-procedure (
     input iObjType
    ,input iObjCode
    ,input iShiftDate
    ,input iShiftNum
    ,input iPumpCode
    ,input iNozzleCode
    ,output vTrkValueEnd
    ,output vRvsCode
  ).
  
/*run gbl/inidebug.p.*/
  for each buf_chk-doc no-lock where
           buf_chk-doc.obj-type   = iObjType
       and buf_chk-doc.obj-code   = iObjCode
       and buf_chk-doc.shift-date = iShiftDate
       and buf_chk-doc.shift-num  = iShiftNum
    ,first buf_inkas no-lock where
           buf_inkas.inkas-code = buf_chk-doc.out-code
     ,each buf_chk-gds no-lock where 
           buf_chk-gds.doc-code    = buf_chk-doc.doc-code
       and buf_chk-gds.pump        = iPumpCode 
       and buf_chk-gds.nozzle-code = iNozzleCode 
  :
    case buf_chk-doc.chk-type:
      when integer({&rcpt-sale}) or 
      when integer({&rcpt-tech-refuell}) then
      do:
        vWasSaled = vWasSaled + buf_chk-gds.doc-qnty.
        put stream prt unformatted
          buf_chk-gds.doc-code " " 
          (if buf_chk-doc.chk-type = integer({&rcpt-sale}) then "Продажа"
           else if buf_chk-doc.chk-type = integer({&rcpt-return}) then "Возврат"
           else "Тех.пролив") format "X(10)" " "
          buf_chk-gds.doc-qnty skip
        .
      end.
      when integer({&rcpt-return}) then
      do:
        vWasSaled = vWasSaled + buf_chk-gds.doc-qnty.
        put stream prt unformatted
          buf_chk-gds.doc-code " " 
          (if buf_chk-doc.chk-type = integer({&rcpt-sale}) then "Продажа"
           else if buf_chk-doc.chk-type = integer({&rcpt-return}) then "Возврат"
           else "Тех.пролив") format "X(10)" " "
          buf_chk-gds.doc-qnty skip
        .
      end.
    end case.
  end.
  
  oRes = (vTrkValueEnd - vTrkValueBeg) - vWasSaled.

/*  if iPumpCode = 1 and iNozzleCode = 1 then*/
  put stream prt unformatted
    iShiftDate format "99/99/9999" "/" iShiftNum format "9" " "
    iPumpCode format ">>9"
    iNozzleCode format ">>9"
    vTrkValueBeg format ">>>>>>>>>>>9.99"
    vTrkValueEnd format ">>>>>>>>>>>9.99"
    vWasSaled format "->>>>>>>>>>>9.99"
    oRes format "->>>>>>>>>>>9.99"
    skip
  .
  return.
end procedure.

/* 3.1.3.4  Проверка обнуления счетчиков ТРК */
procedure chkResetTrk:
  define input  parameter iObjType      as   character           no-undo .
  define input  parameter iObjCode      as   integer             no-undo .
  define input  parameter iShiftDate    as   date                no-undo .
  define input  parameter iShiftNum     as   integer             no-undo .
  define input  parameter iPumpCode     as   integer             no-undo .
  define input  parameter iNozzleCode   as   integer             no-undo .
  define output parameter oRes          as   decimal             no-undo .

  define variable vTrkValueBeg    as decimal   no-undo. 
  define variable vTrkValueEnd    as decimal   no-undo. 
  define variable vPrevShiftDate  as date      no-undo. 
  define variable vPrevShiftNum   as integer   no-undo. 
  define variable vRvsCode        as character no-undo. 
  
  /* ищем предыдущую смену */
  run getPrevShift in this-procedure (
     input iObjType
    ,input iObjCode
    ,input iShiftDate
    ,input iShiftNum 
    ,output vPrevShiftDate
    ,output vPrevShiftNum
  ).
  
  if vPrevShiftDate <> ? then
  do:
    /* Получаем значение ТРК на начало смены */
    run getValueTrk in this-procedure (
       input iObjType
      ,input iObjCode
      ,input vPrevShiftDate
      ,input vPrevShiftNum
      ,input iPumpCode
      ,input iNozzleCode
      ,output vTrkValueBeg
      ,output vRvsCode
    ).
  end.
  
  /* Получаем значение ТРК на конец смены */
  run getValueTrk in this-procedure (
     input iObjType
    ,input iObjCode
    ,input iShiftDate
    ,input iShiftNum
    ,input iPumpCode
    ,input iNozzleCode
    ,output vTrkValueEnd
    ,output vRvsCode
  ).

  oRes = vTrkValueEnd - vTrkValueBeg.

end procedure.

/* 2.   Определение потенциального-компенсирующего расхождения со следующей сменой */
procedure checkDiffNextShift:
  define input  parameter iObjType      as   character           no-undo .
  define input  parameter iObjCode      as   integer             no-undo .
  define input  parameter iShiftDate    as   date                no-undo .
  define input  parameter iShiftNum     as   integer             no-undo .
  define input  parameter iPumpCode     as   integer             no-undo .
  define input  parameter iNozzleCode   as   integer             no-undo .
  define output parameter oRes          as   decimal             no-undo .
  
  define buffer prev_rvs-doc       for ub.rvs-doc.
  define buffer prev_rvs-line-pump for ub.rvs-line-pump.
  define buffer clos_chk-doc        for ub.chk-doc.
  define buffer buf_chk-doc        for ub.chk-doc.
  define buffer buf_chk-gds        for ub.chk-gds.

  define variable vWasSaled       as decimal no-undo. 

  for last prev_rvs-doc no-lock where
           prev_rvs-doc.obj-type   = iObjType
       and prev_rvs-doc.obj-code   = iObjCode
       and prev_rvs-doc.shift-date = iShiftDate
       and prev_rvs-doc.shift-num  = iShiftNum
       and prev_rvs-doc.status_    = {&fact}
       and prev_rvs-doc.rvs-type   = {&rvs-control}
  :
    for each clos_chk-doc no-lock where
             clos_chk-doc.obj-type   = iObjType
         and clos_chk-doc.obj-code   = iObjCode
         and clos_chk-doc.shift-date = iShiftDate
         and clos_chk-doc.shift-num  = iShiftNum
         and clos_chk-doc.chk-type   = {&bef-rcpt-shft-close}
    :
      for each buf_chk-doc no-lock where
               buf_chk-doc.obj-type   =  iObjType
           and buf_chk-doc.obj-code   =  iObjCode
           and buf_chk-doc.chk-date   =  clos_chk-doc.chk-date
           and buf_chk-doc.chk-time   >= prev_rvs-doc.fact-time
           and buf_chk-doc.chk-time   <= clos_chk-doc.chk-time
           and buf_chk-doc.pay-desk   =  clos_chk-doc.pay-desk
         ,each buf_chk-gds no-lock where 
               buf_chk-gds.doc-code    = buf_chk-doc.doc-code
           and buf_chk-gds.pump        = iPumpCode 
           and buf_chk-gds.nozzle-code = iNozzleCode 
      :
            
        case buf_chk-doc.chk-type:
          when integer({&rcpt-sale}) or 
          when integer({&rcpt-tech-refuell}) then
          do:
            vWasSaled = vWasSaled + buf_chk-gds.doc-qnty.
          end.
          when integer({&rcpt-return}) then
          do:
            vWasSaled = vWasSaled - buf_chk-gds.doc-qnty.
          end.
        end case.
      end.
      
    end.
  end. /* for last prev_shift-obj */
  oRes = vWasSaled.  
end procedure.

/* 3.1.3.5  Анализ расхождения счетчиков в документе инвентаризации счетчиков ТРК */
procedure checkIcntDoc:
  define input  parameter iObjType      as   character           no-undo .
  define input  parameter iObjCode      as   integer             no-undo .
  define input  parameter iShiftDate    as   date                no-undo .
  define input  parameter iShiftNum     as   integer             no-undo .
  define input  parameter iPumpCode     as   integer             no-undo .
  define input  parameter iNozzleCode   as   integer             no-undo .
  define input  parameter iShiftDiff    as   decimal             no-undo .
  define output parameter oRes          as   logical             no-undo .
  
  
  define buffer icnt-doc      for ub.icnt-doc.
  define buffer icnt-line     for ub.icnt-line.  
  define buffer rvs-doc       for ub.rvs-doc.
  define buffer rvs-line-pump for ub.rvs-line-pump.
  
  define variable vDiffIcnt       as decimal no-undo. 
  define variable vDiffRvs        as decimal no-undo. 


  for last icnt-doc no-lock where
           icnt-doc.obj-type   = iObjType
       and icnt-doc.obj-code   = iObjCode
       and icnt-doc.shift-date = iShiftDate
       and icnt-doc.shift-num  = iShiftNum
       and icnt-doc.status_    = {&fact}
     ,first icnt-line no-lock where
            icnt-line.doc-code    = icnt-doc.doc-cod
        and icnt-line.pump-code   = iPumpCode 
        and icnt-line.nozzle-code = iNozzleCode
  :
    vDiffIcnt = icnt-doc.state-el-cnt - icnt-doc.state-mh-cnt.
  end.
  for first rvs-doc no-lock where
            rvs-doc.obj-type   = iObjType
        and rvs-doc.obj-code   = iObjCode
        and rvs-doc.shift-date = iShiftDate
        and rvs-doc.shift-num  = iShiftNum
        and rvs-doc.status_    = {&fact}
        and rvs-doc.rvs-type   = {&rvs-shift}
     ,first rvs-line-pump no-lock where
            rvs-line-pump.rvs-code    = rvs-doc.rvs-code
        and rvs-line-pump.pump-code   = iPumpCode
        and rvs-line-pump.nozzle-code = iNozzleCode
  :               
    vDiffRvs = rvs-line-pump.state-el-cnt - rvs-line-pump.state-mh-cnt.
  end. 
  
  oRes = abs(iShiftDiff) = abs(vDiffIcnt) and
         abs(vDiffIcnt) <> abs(vDiffRvs). 
  
end procedure.