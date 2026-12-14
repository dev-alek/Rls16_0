block-level on error undo, throw.
/*
$Revision:$
$Author:$
$Date:$
$Workfile:$
$Archive:$

Автор: Рубан Дмитрий Андреевич 
Дата создания: 29 янв. 2023 г.
Author:  Ruban Dmitriy Andreevich
Creation date: 29 янв. 2023 г.

*/
define variable vss-revision    as character no-undo init "$Revision:$":U .
define variable vss-author      as character no-undo init "$Author:$":U .
define variable vss-date        as character no-undo init "$Date:$":U .
define variable vss-workfile    as character no-undo init "$Workfile:$":U .
define variable vss-archive     as character no-undo init "$Archive:$":U .
define variable vss-description as character no-undo init "".
{ cmp/vssrevis.i }

{ cmp/str-glbl.i }
{ str/loadpump.i}
define variable mdb-num   as integer   no-undo.
define variable mObjType  as character no-undo.
define variable mObjCode  as integer   no-undo.
define variable mPostType as character no-undo.
define variable mCashNum  as integer   no-undo.
define variable Types      as ibs.th.str.cash.CashDevice no-undo.
define variable mRequestDateTime    as datetime no-undo.
define variable mRequestDateTimeEnd as datetime no-undo.
define variable parparentproc as handle no-undo.
define variable mLogHandle    as handle no-undo.
define variable mLogFile      as character no-undo.

Types = new ibs.th.str.cash.CashDevice().

{ gbl/cd-attr.i}
/* define variable Mfirst as logical no-undo.
*/
function getDevice returns integer ():
   define variable v-attr-value as character no-undo .
   define variable v-attr-type  as character no-undo .
   define variable v-device-kind as integer no-undo.
   define variable v-date as date no-undo.
   define variable v-decimal as decimal no-undo.
   define variable v-logical as logical no-undo.
   define variable v-dop as character no-undo.
   run cd-attr-value in this-procedure
      ( input mdb-num
         ,input mObjCode
         ,input mPostType
         ,input mCashNum
         ,input  (if mPostType = {&cd-type-ibm-xml}
                                                           then {&cda-IBM-XML_operative}
                                                           else {&cda-AUTOTANK_operative})
         ,input  (if mPostType = {&cd-type-ibm-xml}
                                                           then {&cda-IBM-XML_operative_device-kind}
                                                           else {&cda-AUTOTANK_operative_device-kind})
         ,output v-attr-value
         ,output v-date
         ,output v-decimal
         ,output v-device-kind
         ,output v-logical
         ,output v-dop
         ) no-error.
   if v-device-kind = ?
   then v-device-kind = 0.
   
   return v-device-kind.
end.

procedure get-port-custom:
   define output parameter vport as character no-undo init "8008".
end.

procedure get-request-type:
   define output parameter vtype as character no-undo init "text/json".
end.

procedure get-next-cycle:
   define output parameter oNext as logical no-undo.
   oNext = mRequestDateTime ne ?.
end.

      
procedure putc :
   define input parameter i-action   as character  no-undo .
   define input parameter i-value    as character  no-undo .
   define output parameter oResult   as longchar   no-undo.
   define output parameter oSend     as logical    no-undo.
   
   define buffer code-group for ub.code.
   define buffer code-param for ub.code.
   
   define variable mDevice as integer no-undo.
   
   define variable vNumCashAll as integer   no-undo.
   define variable vValue      as character no-undo.
   vValue = replace(i-value,",","=").
   if mRequestDateTime eq ?
   then do:
      vNumCashAll = lookup("dateStart",vValue,"="). 
      if vNumCashAll > 0 then do: 
          mRequestDateTime = datetime(entry(vNumCashAll + 1,vValue,"=")) no-error.
          if error-status:error
          then do:
             return error substitute ("Не удалось выделить Дату начала из &1", entry(vNumCashAll + 1, vValue, "=")).
          end.
      end.
      vNumCashAll = lookup("dateEnd",vValue,"="). 
      if vNumCashAll > 0 then do: 
          mRequestDateTimeEnd = datetime(entry(vNumCashAll + 1,vValue,"=")) no-error.
          if error-status:error
          then do:
             return error substitute ("Не удалось выделить Дату начала из &1", entry(vNumCashAll + 1, vValue, "=")).
          end.
      end.
      
      run write-log-and-file in mLogHandle (
             input 1
           , input mLogFile
           , input 1
           , input substitute ("Задан период с &1 по &2", mRequestDateTime, mRequestDateTimeEnd)
         ).
/*      mRequestDateTime = datetime(entry(1,i-value,{&comma-char})) no-error.                                                             */
/*      mRequestDateTimeEnd = datetime(entry(2,i-value,{&comma-char})) no-error.                                                          */
/*      if error-status:error                                                                                                             */
/*      then                                                                                                                              */
/*         return error substitute ("Не удалось распрасить входной параметр '&1' как datetime: &2", i-value,  error-statu:get-message(1)).*/
   end.
      
   mDevice = getDevice().
   
   if mDevice ne Types:Standard:KeyInt
   then
      return.
   oResult = substitute ('~{"LastDate":"&1","Number":&2~}',iso-date(mRequestDateTime), 10000).
   run write-log-and-file in mLogHandle (
             input 1
           , input mLogFile
           , input 1
           , input oResult
       ).
   oSend = true.
end procedure.

procedure get-cash-types:
   define output parameter otypes as character no-undo init "{&bef-cd-type-autotank},{&bef-cd-type-IBM-XML}".
end.

/*procedure get-root-teg:
   define output parameter otypes as character no-undo init "config".
end.
*/

procedure set-context:
   define input         parameter iparparentproc as handle      no-undo.
   define input         parameter i-log-handle   as handle      no-undo.
   define input         parameter iLogFile       as character   no-undo.
   define output        parameter oProcIndo      as character   no-undo init "Данных по ТРК".
   assign
      parparentproc = iparparentproc
      mLogHandle    = i-log-handle
      mLogFile      = iLogFile
      
   .
end.

procedure set-cash-info:
   define input         parameter iDB-num        as integer     no-undo.
   define input         parameter iObjType       as character   no-undo.
   define input         parameter iObjCode       as integer     no-undo.
   define input         parameter iPostType      as character   no-undo.
   define input         parameter iCashNum       as integer     no-undo.
   assign
      mDB-num       = iDB-num
      mObjType      = iObjType
      mObjCode      = iObjCode
      mPostType     = iPostType
      mCashNum      = iCashNum
      mRequestDateTime = ?
   .
end.

define variable mOk      as logical   no-undo init ?.
procedure parse-result:
   define input         parameter iWebRespMptr  as memptr      no-undo.
   define input-output  parameter pViewLog      as logical     no-undo.   
   
   mOk = false.
   loadtt(iWebRespMptr) no-error.
   if error-status:error 
   then do:
      if error-status:num-messages > 0 then
          /* unable to begin the parse */
         return error error-status:get-message(1).
      else
         /* error detected in a callback */
         return error return-value.
   end.
   define variable mDateTimeUnicStart as datetime no-undo.
   define variable mDateTimeUnicEnd as datetime no-undo.
   
   define variable mDateTimeEnd  as datetime no-undo.
   mDateTimeEnd   = add-interval (now, -5,'minutes').
   define variable vi as integer no-undo.
   define variable vj as integer no-undo.
   define variable ocheckTrk as logical no-undo.
   block-pumpCash:
   for each pumpCash where pumpCash.EVENT_TYPE eq "1004":
      vi= vi + 1.
      mDateTimeUnicStart = add-interval (pumpCash.ReferenceTime, -3,'days').
      mDateTimeUnicEnd = add-interval (pumpCash.ReferenceTime, 3,'days').
      pumpCash.Volume = round(pumpCash.Volume,2).
      if      mRequestDateTimeEnd ne ?
         and mRequestDateTimeEnd < pumpCash.ReferenceTime
      then
         next block-pumpCash.
      ocheckTrk = ?.
      publish "checkTrk" (pumpCash.Pump, pumpCash.Nozzle,output ocheckTrk).
      if ocheckTrk eq false
      then
         next block-pumpCash.
      find first pump-atd where pump-atd.pump   eq pumpCash.Pump
                            and pump-atd.Nozzle eq pumpCash.Nozzle
                            and pump-atd.Volume eq pumpCash.Volume
                            and pump-atd.ReferenceTime ge mDateTimeUnicStart
                            and pump-atd.ReferenceTime le mDateTimeUnicEnd
      no-lock no-error.
      if not available pump-atd
      then do:
         create pump-atd.
         assign
            pump-atd.pump       = pumpCash.Pump
            pump-atd.Nozzle     = pumpCash.Nozzle
            pump-atd.Volume     = pumpCash.Volume
            pump-atd.ReferenceTime = pumpCash.ReferenceTime
            pump-atd.MESSAGE_id = pumpCash.MESSAGE_
         .
         vj= vj + 1.
         validate pump-atd no-error.
         if pump-atd.Volume ne pumpCash.Volume
         then
            message pump-atd.Volume skip pumpCash.Volume
            view-as alert-box.
      end.
   end.
   
   run write-log-and-file in mLogHandle (
             input 1
           , input mLogFile
           , input 1
           , input substitute( "Обработано записей &1. Создано новых записей :&2"
                                 ,vi
                                 ,vj
                                 
                             )
                                             ).
   find first pumpCash where pumpCash.ReferenceTime > mRequestDateTimeEnd 
   no-lock no-error.
   if     mRequestDateTimeEnd ne ? 
      and available pumpCash
   then
      mRequestDateTime = ?.
   else do:
      find last pumpCash where pumpCash.ReferenceTime ne ? 
                           and pumpCash.ReferenceTime < mDateTimeEnd 
      no-lock no-error.
      if available pumpCash
      then do:
         find last pumpCash where pumpCash.ReferenceTime ne ? no-lock.
         mRequestDateTime = pumpCash.ReferenceTime.
      end.
      else
         mRequestDateTime = ?.
   end.
       
   mOk = true.
   finally:
      if not mOk
      then
         pViewLog = yes.
   end.
end.

