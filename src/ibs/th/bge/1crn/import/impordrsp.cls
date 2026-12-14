/*

$Revision$
$Author$
$Date$
$Workfile$
$Archive$

Импорт ответа с заказами из 1С ERPRN order

Автор: Ростовцев Александр Михайлович
Дата создания: 08/04/25
Author: Rostovtsev Aleksandr
Creation date: 08/04/25

*/

using Progress.Lang.*.
using ibs.th.bge.1crn.subjects.*.
using ibs.th.bge.1crn.import.*.

block-level on error undo, throw.

class ibs.th.bge.1crn.import.impordrsp implements ibs.th.bge.1crn.import.iimpsubject: 
  
  { cmp/str-glbl.i class }
  { gbl/attr-lib.i class }
  
  define buffer buf_db for ub.db.
  define buffer buf_clients for ub.clients.
  
  define private variable parparentproc   as handle no-undo .
  define private variable p-parent-handle as handle no-undo .
  define private variable p-log-handle    as handle no-undo .
  
  define variable orderStatus  as class ibs.th.str.order.sts.order no-undo .
    
  define property Msg as character no-undo
    get. 
    set.
  
  method public void setParent (
  input parparentproc   as handle
, input p-parent-handle as handle
, input p-log-handle    as handle
  ) :
    assign
      this-object:parparentproc   = parparentproc
      this-object:p-parent-handle = p-parent-handle
      this-object:p-log-handle    = p-log-handle
    .        
  end method . 
  /*------------------------------------------------------------------------------
   Purpose:
   Notes:
  ------------------------------------------------------------------------------*/

  method public logical Excute( subjectObj as class ibs.th.bge.1crn.subjects.isubject ):
		
    define variable vResult    as logical   no-undo.
    define variable vCount     as integer   no-undo.
/*    define variable vIsChange  as logical   no-undo init false.*/
    define variable vOrdrsp    as class ordrsp no-undo.
    define variable vOrderGood as class order-good no-undo.
    
    define variable vOrderGoods as class subjects no-undo.
 
    define buffer sys-ctrl       for ub.sys-ctrl .
    define buffer buf_order-doc  for ub.order-doc .
    define buffer buf_order-line for ub.order-line .
    define buffer buf_goods      for ub.goods .

    orderStatus =  new ibs.th.str.order.sts.order().
    vOrdrsp     = cast (subjectObj, ordrsp).
    vOrderGoods = vOrdrsp:order-good. 

    find first sys-ctrl no-lock .   

    find first buf_order-doc exclusive-lock where 
               buf_order-doc.db-num   = sys-ctrl.db-num
           and buf_order-doc.doc-code = int(vOrdrsp:order-item) no-error no-wait.
    if locked(buf_order-doc) then 
    do:
      Msg = substitute("Заказ &1 занят другим пользователем.", vOrdrsp:order-item).
      return error Msg.    
    end.
    else if not avail buf_order-doc then
    do:  
         Msg = substitute("Изменения по заказу &1 не применены, так как заказ отсутствует в БД ТН.", vOrdrsp:order-item).
         run write-log in p-log-handle (
          input 2
        , input Msg).    
        ibs.th.bge.1crn.import.impmsgs:writeMsg("Пропущена загрузка ordrsp",Msg).     
    end.   
    else do: 
        do vCount = 1 to vOrderGoods:Get(vCount):
            vOrderGood = cast(vOrderGoods:SubjectObjCurr, order-good) .
            
            find first buf_order-line exclusive-lock where
                       buf_order-line.db-num   = buf_order-doc.db-num
                   and buf_order-line.doc-code = buf_order-doc.doc-code
                   and buf_order-line.gds-code = vOrderGood:gd-code no-error.
            if not avail buf_order-line then
            do:
              find first buf_goods where
                         buf_goods.gds-code = vOrderGood:gd-code no-lock no-error.
              if not avail buf_goods then
              do:
                Msg = substitute("Товар &1 не может быть добавлен в заказ. Товар с таким кодом не найден.", 
                                 vOrderGood:gd-code).
                return error Msg.
              end. 
                
              create buf_order-line.
              assign
                buf_order-line.db-num    = buf_order-doc.db-num
                buf_order-line.doc-code  = buf_order-doc.doc-code
                buf_order-line.gds-code  = vOrderGood:gd-code
                buf_order-line.artic     = buf_goods.artic
                buf_order-line.prod-type = buf_goods.prod-type
                buf_order-line.prod-code = buf_goods.prod-code
              .
            end.
            assign
    /*          vIsChange                = vIsChange or (buf_order-line.fact-qnty <> vOrderGood:amount)*/
              buf_order-line.fact-qnty = vOrderGood:amount        
            .
        end. 
    
        assign
          buf_order-doc.order-date = vOrdrsp:order-date
    /*      buf_order-doc.sts        = if not vIsChange                   */
    /*                                 then orderStatus:Shipment:KeyIntDB */
    /*                                 else orderStatus:Corrected:KeyIntDB*/
        . 
    end.
    
    vResult = true.
    
    catch exAppErrors as class Progress.Lang.AppError :
      Msg = Msg + "; " + exAppErrors:ReturnValue .
      if Msg = "" then Msg = exAppErrors:GetMessage(1) .
      vResult = false.
    end catch .
    catch exProErrors as class Progress.Lang.ProError :
      Msg = exProErrors:GetMessage(1) .
      vResult = false. 
    end catch .
    catch exAnyErrors as class Progress.Lang.Error:
      Msg = "Unexpected error occurred..." .
      vResult = false.
    end catch .
    finally:
      return vResult.
    end.
    
  end method.
  
	

end class.
