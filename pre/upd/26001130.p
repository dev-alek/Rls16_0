block-level on error undo, throw.
define new global shared variable g#language as character no-undo .
if g#language <> '' and g#language <> 'rus':U then do:
  undo, return error substitute( '&1. incorrect language&2str-glbl: rus&2db: &3':U, this-procedure :file-name, chr(10), g#language  ).
end.
define new global shared variable g#library  as handle no-undo .
define new global shared variable g#library2 as handle no-undo .
define   shared variable g#auto as logical no-undo.
define   shared variable g#news as logical no-undo.
define   shared variable g#oxml as logical no-undo.
define   shared variable g#esys as logical no-undo.
define   shared variable g#news-source-db as integer no-undo.
define   shared variable g#esys-source-esys as integer no-undo.
define   shared variable g#db-num as integer   no-undo .
define   shared variable g#userid as character no-undo .
define   shared variable g#passwd as character no-undo .
define input  parameter parparentproc as handle no-undo.
define input  parameter iparam        as character no-undo.
define output parameter oOk           as logical no-undo init yes.
function ChgV1 return logical
    ():
    define variable vOk as logical no-undo.
    define buffer thbj-attr for ub.thbj-attr.
    do trans:
        vOk = yes.
        for each thbj-attr where thbj-attr.upper-prop-code eq 'gisMT':U
                             and thbj-attr.prop-code       eq 'AddTimeoutPIoT':U
                             and thbj-attr.prop-value-type eq "character"
        exclusive-lock:
           assign
              thbj-attr.property-value-character = ""
              thbj-attr.property-value-decimal = 1
              thbj-attr.prop-value-type = "decimal"
              .
        end.
        for each thbj-attr where thbj-attr.upper-prop-code eq 'gisMT':U
                             and thbj-attr.prop-code       eq 'Resp_TH_required':U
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
if g#db-num = 0
   then oOk = ChgV1().
