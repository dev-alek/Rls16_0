block-level on error undo, throw.
{ cmp/trg-def.i  }
define input  parameter parparentproc as handle no-undo.
define input  parameter iparam        as character no-undo.
define output parameter oOk           as logical no-undo init yes.

function ChgV1 return logical
    ():
     
    define variable vOk as logical no-undo.    
    define buffer thbj-attr for ub.thbj-attr.         
    
    do trans:  
        vOk = yes.
        for each thbj-attr where thbj-attr.upper-prop-code eq {&attr-gisMT}
                             and thbj-attr.prop-code       eq {&attr-gisMT_AddTimeoutPIoT}  
                             and thbj-attr.prop-value-type eq "character"                         
        exclusive-lock:                              
           assign
              thbj-attr.property-value-character = ""
              thbj-attr.property-value-decimal = 1
              thbj-attr.prop-value-type = "decimal" 
              .            
        end.                
        for each thbj-attr where thbj-attr.upper-prop-code eq {&attr-gisMT}
                             and thbj-attr.prop-code       eq {&attr-gisMT_Resp_TH_required}       
                             and thbj-attr.prop-value-type = "logical"                    
        exclusive-lock:        
           assign
              thbj-attr.property-value-logical = no
              thbj-attr.property-value-integer = 1
              thbj-attr.prop-value-type = "integer" 
              .            
        end. 
    end.
    return vOk.
end.

/* меняем во свех секциях на ТБД */
if g#db-num = 0 
   then oOk = ChgV1().


  
