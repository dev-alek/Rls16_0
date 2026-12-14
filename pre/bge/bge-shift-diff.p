block-level on error undo, throw.
using ibs.th.str.*.
define input parameter p-db-num as integer no-undo .
define variable vss-revision    as char no-undo init "$Revision$":U .
define variable vss-author      as char no-undo init "$Author$":U .
define variable vss-date        as char no-undo init "$Date$":U .
define variable vss-workfile    as char no-undo init "$Workfile$":U .
define variable vss-archive     as char no-undo init "$Archive$":U .
define variable vss-description as char no-undo init "Процедура определения наличия расхождений".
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
define variable vss-include-info0 as character format "x(65)" no-undo initial "@(#)$Workfile$ $Revision$".
  define variable v-cntxt-db-num        as integer   no-undo .
  define variable v-cntxt-userid        as character no-undo .
  define variable v-cntxt-level         as character no-undo .
  define variable v-cntxt-host-code-obj as integer   no-undo .
  define variable v-cntxt-obj-type      as character no-undo .
  define variable v-cntxt-obj-code      as integer   no-undo .
  define variable v-cntxt-db-num-obj    as integer   no-undo .
  define variable v-cntxt-is-admin      as logical   no-undo .
define variable vss-include-info1 as character format "x(65)" no-undo initial "@(#)$Workfile$ $Revision$".
define variable vss-include-info2 as character format "x(65)" no-undo initial "@(#)$Workfile$ $Revision$".
define temp-table thbjattr_thbj-attr no-undo like ub.thbj-attr.
define variable ptrlprop-denstclc      as character no-undo initial 'shft_rvs-inc':U .
define variable ptrlprop-inpptrl       as character no-undo initial 'weight':U .
define variable ptrlprop-expptrl       as character no-undo initial 'volume':U .
define variable ptrlprop-autopump      as logical   no-undo initial false .
define variable ptrlprop-avtinvpm      as logical   no-undo initial false .
define variable ptrlprop-rvsnmter      as logical   no-undo initial false .
define variable ptrlprop-olddens       as logical   no-undo initial false .
define variable ptrlprop-invclipt      as integer   no-undo initial ? .
define variable ptrlprop-algrvspt      as integer   no-undo initial 1 .
define variable ptrlprop-temp-for-pomi as integer   no-undo initial 1 .
define variable ptrlprop-algoincome as integer no-undo init 0.
define variable ptrlprop-mand-choice-autocar as logical no-undo init false.
define variable ptrlprop-Delta-mass-horiz      as character no-undo .
define variable ptrlprop-Delta-mass-vert       as character no-undo .
define variable ptrlprop-calc-free-vol as logical no-undo init false.
define variable ptrlprop-calc-free-vol-sug as logical no-undo init false.
define variable ptrlprop-trn-reas-sug as logical no-undo init true.
define variable ptrlprop-rvd-own-nb as logical no-undo init false.
define variable ptrlprop-qr-scan-time as integer no-undo init 5000 .
define variable ptrlprop-block-nozzle as logical no-undo init false.
define variable ptrlprop-timeout-block-nozzle as integer no-undo init 5 .
define variable ptrlprop-autopump-skip-time as integer no-undo init 0 .
procedure get-ptrl-prop :
  define input  parameter p-obj-type as character no-undo .
  define input  parameter p-obj-code as integer   no-undo .
  do
  on error  undo, return error substitute( "&1 (get-ptrl-prop). &2&3&4", vss-workfile, return-value, chr(10), error-status :get-message ( 1 ) )
  on stop   undo, return error substitute( "&1 (get-ptrl-prop). stop", vss-workfile )
  on endkey undo, return error substitute( "&1 (get-ptrl-prop). endkey", vss-workfile )
  :
    define variable par-type          as character no-undo.
    define variable v-value-character as character no-undo .
    define variable v-value-date      as date      no-undo .
    define variable v-value-decimal   as decimal   no-undo .
    define variable v-value-integer   as integer   no-undo .
    define variable v-value-logical   as logical   no-undo .
    for each thbjattr_thbj-attr
    :
      delete thbjattr_thbj-attr .
    end.
    run adm/shattri.p
      ( input "get":U
      , input p-obj-type
      , input p-obj-code
      , input 'petrol':U
      , input  ""
      , output v-value-character
      , output v-value-date
      , output v-value-decimal
      , output v-value-integer
      , output v-value-logical
      , output par-type
      , input-output table thbjattr_thbj-attr
      ) no-error .
    for each thbjattr_thbj-attr
    on error undo, return error return-value
    :
      case thbjattr_thbj-attr.prop-code :
        when 'denstclc':U then do:
          if thbjattr_thbj-attr.prop-value-type = 'character':U then do:
            assign
              ptrlprop-denstclc = thbjattr_thbj-attr.property-value-character
            .
          end.
        end.
        when 'expptrl':U then do:
          if lookup( thbjattr_thbj-attr.property-value-character, 'volume,weight,volume+,weight+':U ) > 0
            and thbjattr_thbj-attr.prop-value-type = 'character':U
          then do:
            assign
              ptrlprop-expptrl = thbjattr_thbj-attr.property-value-character
            .
          end.
        end.
        when 'inpptrl':U then do:
          if lookup( thbjattr_thbj-attr.property-value-character, 'volume,weight,volume+,weight+':U ) > 0
            and thbjattr_thbj-attr.prop-value-type = 'character':U
          then do:
            assign
              ptrlprop-inpptrl = thbjattr_thbj-attr.property-value-character
            .
          end.
        end.
        when 'autopump':U then do:
          if thbjattr_thbj-attr.prop-value-type = 'logical':U then do:
            assign
              ptrlprop-autopump = thbjattr_thbj-attr.property-value-logical
            .
          end.
        end.
        when 'rvsnmter':U then do:
          if thbjattr_thbj-attr.prop-value-type = 'logical':U then do:
            assign
              ptrlprop-rvsnmter = thbjattr_thbj-attr.property-value-logical
            .
          end.
        end.
        when 'avtinvpm':U then do:
          if thbjattr_thbj-attr.prop-value-type = 'logical':U then do:
            assign
              ptrlprop-avtinvpm = thbjattr_thbj-attr.property-value-logical
            .
          end.
        end.
        when 'invclipt':U then do:
          if thbjattr_thbj-attr.prop-value-type = 'integer':U then do:
            assign
              ptrlprop-invclipt = thbjattr_thbj-attr.property-value-integer
            .
          end.
        end.
        when 'olddens':U then do:
          if thbjattr_thbj-attr.prop-value-type = 'logical':U then do:
            assign
              ptrlprop-olddens = thbjattr_thbj-attr.property-value-logical
            .
          end.
        end.
        when 'algrvspt':U then do:
          if thbjattr_thbj-attr.prop-value-type = 'integer':U then do:
            assign
              ptrlprop-algrvspt = thbjattr_thbj-attr.property-value-integer
            .
          end.
        end.
        when 'temp-for-pomi':U then do:
          if thbjattr_thbj-attr.prop-value-type = 'integer':U then do:
            assign
              ptrlprop-temp-for-pomi = thbjattr_thbj-attr.property-value-integer
            .
          end.
        end.
        when 'algoincome':U then do:
          if thbjattr_thbj-attr.prop-value-type = 'integer':U then do:
            assign
              ptrlprop-algoincome = thbjattr_thbj-attr.property-value-integer
            .
          end.
        end.
        when 'mand-choice-autocar':U then do:
          if thbjattr_thbj-attr.prop-value-type = 'logical':U then do:
            assign
              ptrlprop-mand-choice-autocar = thbjattr_thbj-attr.property-value-logical
            .
          end.
        end.
        when 'block-nozzle':U then do:
          if thbjattr_thbj-attr.prop-value-type = 'logical':U then do:
            assign
              ptrlprop-block-nozzle = thbjattr_thbj-attr.property-value-logical
            .
          end.
        end.
        when 'timeout-block-nozzle':U then do:
          if thbjattr_thbj-attr.prop-value-type = 'integer':U then do:
            assign
              ptrlprop-timeout-block-nozzle = thbjattr_thbj-attr.property-value-integer
            .
          end.
        end.
        when 'Delta-mass-horiz':U then do:
          if thbjattr_thbj-attr.prop-value-type = 'character':U then do:
            assign
              ptrlprop-Delta-mass-horiz = thbjattr_thbj-attr.property-value-character
            .
          end.
        end.
        when 'Delta-mass-vert':U then do:
          if thbjattr_thbj-attr.prop-value-type = 'character':U then do:
            assign
              ptrlprop-Delta-mass-vert = thbjattr_thbj-attr.property-value-character
            .
          end.
        end.
        when 'calc-free-vol':U then do:
          if thbjattr_thbj-attr.prop-value-type = 'logical':U then do:
            assign
              ptrlprop-calc-free-vol = thbjattr_thbj-attr.property-value-logical
            .
          end.
        end.
        when 'calc-free-vol-sug':U then do:
          if thbjattr_thbj-attr.prop-value-type = 'logical':U then do:
            assign
              ptrlprop-calc-free-vol-sug = thbjattr_thbj-attr.property-value-logical
            .
          end.
        end.
        when 'trn-reas-sug':U then do:
          if thbjattr_thbj-attr.prop-value-type = 'logical':U then do:
            assign
              ptrlprop-trn-reas-sug = thbjattr_thbj-attr.property-value-logical
            .
          end.
        end.
              when 'rvd-own-nb':U then do:
          if thbjattr_thbj-attr.prop-value-type = 'logical':U then do:
            assign
              ptrlprop-rvd-own-nb = thbjattr_thbj-attr.property-value-logical
            .
          end.
        end.
        when 'qr-scan-time':U then do:
          if thbjattr_thbj-attr.prop-value-type = 'integer':U then do:
            assign
              ptrlprop-qr-scan-time = thbjattr_thbj-attr.property-value-integer
            .
          end.
        end.
        when 'autopump-skip-time':U then do:
          if thbjattr_thbj-attr.prop-value-type = 'integer':U then do:
            assign
              ptrlprop-autopump-skip-time = thbjattr_thbj-attr.property-value-integer
            .
          end.
        end.
      end case.
      delete thbjattr_thbj-attr .
    end.
  end.
  return .
end procedure.
def var vss-include-info3 as character format "x(65)" no-undo initial "@(#)$Workfile$ $Revision$".
procedure gen-key-rec :
  define input  parameter p-tbl-name    as character no-undo.
  define input  parameter p-bh_tbl-name as handle    no-undo.
  define output parameter p-key-rec     as character no-undo.
  do
  on error  undo, return error substitute( "&1 (gen-key-rec). &2&3&4", vss-workfile, return-value, chr(10), error-status :get-message ( error-status :num-messages ) )
  on stop   undo, return error substitute( "&1 (gen-key-rec). stop", vss-workfile )
  on endkey undo, return error substitute( "&1 (gen-key-rec). endkey", vss-workfile )
  :
    define variable fh               as handle    no-undo .
    define variable v-ok             as logical   no-undo .
    define variable v-inform         as character no-undo .
    define variable v-ind            as integer   no-undo .
    define variable v-idx-field-qnty as integer   no-undo .
    if p-tbl-name = ?
      or p-tbl-name = "":U
    then do:
      return error substitute( "&1 (gen-key-rec). Ошибка задания входных параметров. Не задано имя таблицы.", vss-include-info3 ).
    end.
    if not p-bh_tbl-name:available then do:
      return error substitute( "&1 (gen-key-rec). Ошибка задания входных параметров. Переданый буфер таблицы &2 не доступен", vss-include-info3, p-tbl-name ).
    end.
    assign
      p-key-rec = p-tbl-name
      v-inform  = p-bh_tbl-name:index-information(1)
      v-ind     = 2
    .
    do while v-inform <> ? and entry( 3, v-inform, ",":U ) <> "1":U
    on error undo, return error
    :
      assign
        v-inform = p-bh_tbl-name:index-information( v-ind )
        v-ind    = v-ind + 1
      .
    end.
    if v-inform = ?
      or LC( entry( 1, v-inform, ",":U ) ) = "default":U
      or entry( 3, v-inform, ",":U ) <> "1":U
    then do:
      return error substitute( "&1. Таблица &2 не имеет первичного ключа в БД", vss-include-info3, p-tbl-name ).
    end.
    else do:
      assign
        v-idx-field-qnty = num-entries( v-inform ) - 4
      .
      if v-idx-field-qnty < 2 then do:
        return error substitute( "&1. Определенный первичный индекс (&2) не содержит списка полей для таблицы &3", vss-include-info3, v-inform, p-tbl-name ).
      end.
      do v-ind = 1 to v-idx-field-qnty by 2
      on error undo, return error
      :
        assign
          fh = p-bh_tbl-name:buffer-field( entry( 4 + v-ind, v-inform, ",":U ) ).
          p-key-rec = p-key-rec + chr(3) + substitute("&1", replace(fh:buffer-value(),chr(3),chr(2) + chr(9) + chr (2)))
        .
      end.
    end.
    if p-key-rec = ? then do:
      assign
        p-key-rec = "":U
      .
      return error substitute( "&1. Поле(поля) первичного ключа таблицы &2 имеет(ют) неопределенное значение", vss-include-info3, p-tbl-name ).
    end.
  end.
  return.
end procedure.
procedure gen-where-keyr-tab :
  define input  parameter i-tableSerach as character no-undo.
  define input  parameter i-tablekey   as character  no-undo.
  define input  parameter p-key-rec    as character  no-undo.
  define input  parameter p-key-handle as handle     no-undo .
  define input  parameter p-db-name    as character  no-undo .
  define input  parameter p-tt-handle  as handle     no-undo .
  define output parameter o-Where      as character  no-undo.
  do
  on error  undo, return error substitute( "&1 (gen-row-keyr). &2&3&4", vss-workfile, return-value, chr(10), error-status :get-message ( error-status :num-messages ) )
  on stop   undo, return error substitute( "&1 (gen-row-keyr). stop", vss-workfile )
  on endkey undo, return error substitute( "&1 (gen-row-keyr). endkey", vss-workfile )
  :
    define variable v-full-tbl-name  as character no-undo .
    define variable bh_tbl-name      as handle    no-undo .
    define variable fh_key           as handle    no-undo .
    define variable fh_search        as handle    no-undo .
    define variable v-field-num      as integer   no-undo .
    define variable v-count-fld      as integer   no-undo .
    define variable v-inform         as character no-undo .
    define variable v-ind            as integer   no-undo .
    define variable v-idx-field-qnty as integer   no-undo .
    define variable v-field-name     as character no-undo .
    define variable v-field-val      as character no-undo .
    define variable v-word-link      as character no-undo .
    define variable vTable           as character no-undo.
    define variable bh_tbl-key       as handle    no-undo .
    assign
      p-key-rec = trim( p-key-rec )
    .
    if p-key-handle <> ? then do:
      if not valid-handle(p-key-handle)
         or p-key-handle:type <> "buffer"
      then do:
        return error substitute( "&1 (gen-row-keyr). Ошибка задания входных параметров. Задан невалидный буфер для поиска.", vss-include-info3 ).
      end.
      if num-entries( p-key-rec, chr(3) ) > 1
        or p-key-rec = ?
        or p-key-rec = "":U
      then do:
        return error substitute( "&1 (gen-row-keyr). Ошибка задания входных параметров. При поиске по буферу вместо ключа (&2) должено быть 'имя таблицы'.", vss-include-info3, p-key-rec ).
      end.
    end.
    else do:
      if p-key-rec = ?
        or p-key-rec = "":U
      then do:
        return error substitute( "&1 (gen-row-keyr). Ошибка задания входных параметров. Не задан уникальный ключ.", vss-include-info3 ).
      end.
    end.
    assign
      vTable = entry( 1 , p-key-rec, chr(3) )
    .
    if p-tt-handle <> ?
      and ( not valid-handle(p-tt-handle)
            or p-tt-handle:type <> "buffer"
          )
    then do:
      return error substitute( "&1 (gen-row-keyr). Ошибка задания входных параметров. &2&3Передан невалидный handle для поиска или handle не типа BUFFER", vss-include-info3, vTable, chr(10) ).
    end.
    if p-tt-handle = ? then do:
      assign
        v-full-tbl-name = substitute( "&1.&2":U, p-db-name, vTable )
      .
      create buffer bh_tbl-name for table v-full-tbl-name .
    end.
    else do:
      create buffer bh_tbl-name for table p-tt-handle:table-handle .
    end.
    assign
      v-inform = bh_tbl-name:index-information(1)
      v-ind    = 2
    .
    do while v-inform <> ? and entry( 3, v-inform, ",":U ) <> "1":U
    on error undo, return error
    :
      assign
        v-inform = bh_tbl-name:index-information( v-ind )
        v-ind    = v-ind + 1
      .
    end.
    if v-inform = ?
      or LC( entry( 1, v-inform, ",":U ) ) = "default":U
      or entry( 3, v-inform, ",":U ) <> "1":U
    then do:
      delete object bh_tbl-name no-error.
      return error substitute( "&1. Таблица &2 не имеет первичного ключа", vss-include-info3, vTable ).
    end.
    assign
      v-idx-field-qnty = num-entries( v-inform ) - 4
    .
    if v-idx-field-qnty < 2 then do:
      delete object bh_tbl-name no-error.
      return error substitute( "&1. Определенный первичный индекс (&2) не содержит списка полей для таблицы &3", vss-include-info3, v-inform, vTable ).
    end.
    assign
      o-where     = "where":U
      v-word-link = "":U
      v-field-num = num-entries( p-key-rec, chr(3) ) - 1
      v-count-fld = 0
    .
    if i-tablekey ne "" and i-tablekey ne ?
    then do:
      assign
        v-full-tbl-name = substitute( "&1.&2":U, p-db-name, i-tablekey )
      .
      create buffer bh_tbl-key for table v-full-tbl-name .
    end.
    if i-tableSerach ne "" and i-tableSerach ne ?
    then do:
      delete object bh_tbl-name no-error.
      assign
        v-full-tbl-name = substitute( "&1.&2":U, p-db-name, i-tableSerach )
      .
      create buffer bh_tbl-name for table v-full-tbl-name .
    end.
    block_where:
    do v-ind = 1 to v-idx-field-qnty by 2
    on error undo, return error
    :
      assign
        v-count-fld = v-count-fld + 1
      .
      if p-key-handle = ?
        and v-count-fld > v-field-num
      then do:
        leave block_where.
      end.
      define variable VfieldKeyTable as handle no-undo.
      assign
        v-field-name = entry( 4 + v-ind, v-inform, ",":U )
        fh_search    = bh_tbl-name:buffer-field( v-field-name )
      .
      if     bh_tbl-key ne ?
      then do:
         VfieldKeyTable = bh_tbl-key:buffer-field( v-field-name ) no-error.
         if VfieldKeyTable eq ?
         then next block_where.
      end.
      if v-full-tbl-name ne "" and v-full-tbl-name ne ?
      then
         o-where = substitute( "&1 &2 &3.&4 =", o-where, v-word-link,v-full-tbl-name, v-field-name ).
      else
         o-where = substitute( "&1 &2 &3 =", o-where, v-word-link, v-field-name ).
      if p-key-handle = ? then do:
        assign
          v-field-val = replace (entry( v-count-fld + 1 , p-key-rec, chr(3) ),chr(2) + chr(9) + chr (2),chr(3))
        .
      end.
      else do:
        assign
          fh_key = p-key-handle:buffer-field( v-field-name )
        .
        if fh_key = ?
          or not valid-handle( fh_key )
        then do:
          delete object bh_tbl-name.
          if     bh_tbl-key ne ?
          then
             delete object bh_tbl-key.
          return error substitute( "&1. Буфер &2 не содержит поля &3 необходимого для поиска.", vss-include-info3, p-key-handle:name, v-field-name ).
        end.
        assign
          v-field-val = fh_key:buffer-value
        .
      end.
      if fh_search:data-type ="character":U then do:
        assign
          v-field-val = replace( v-field-val, '~~':U, '~~~~':U )
          v-field-val = replace( v-field-val, '"':U, '~~"':U )
          v-field-val = replace( v-field-val, "'":U, "~~'":U )
          v-field-val = replace( v-field-val, '~{':U, '~~~{':U )
          v-field-val = replace( v-field-val, '~}':U, '~~~}':U )
          v-field-val = replace( v-field-val, '~\':U, '~~~\':U )
          v-field-val = replace( v-field-val, chr(10), '~~n':U )
          v-field-val = replace( v-field-val, chr(9), '~~t':U )
          v-field-val = replace( v-field-val, chr(13), '~~r':U )
          v-field-val = replace( v-field-val, chr(27), '~~E':U )
          v-field-val = replace( v-field-val, chr(8), '~~b':U )
          v-field-val = replace( v-field-val, chr(12), '~~f':U )
          v-field-val = substitute( '"&1"', v-field-val )
        .
      end.
      assign
        o-where = substitute( "&1 &2", o-where, v-field-val )
      .
      if v-word-link = "":U then do:
        assign
          v-word-link = "and":U
        .
      end.
    end.
    delete object bh_tbl-name.
    if     bh_tbl-key ne ?
    then
       delete object bh_tbl-key.
    if p-key-handle = ?
      and v-count-fld <> v-field-num
    then do:
      return error substitute( "&1. Не совпадает количество полей первичного ключа для таблицы &2", vss-include-info3, vTable ).
    end.
  end.
end procedure.
procedure gen-hn-keyr-tab :
  define input  parameter i-tableSerach as character no-undo.
  define input  parameter i-tablekey   as character no-undo.
  define input  parameter p-key-rec    as character no-undo.
  define input  parameter p-key-handle as handle    no-undo .
  define input  parameter p-db-name    as character no-undo .
  define input  parameter p-tt-handle  as handle    no-undo .
  define input  parameter p-stts-lock  as integer   no-undo .
  define output parameter o-hn         as handle    no-undo.
  define variable v-full-tbl-name as character no-undo.
  define variable v-where         as character no-undo.
  define variable bh_tbl-name     as handle    no-undo.
  define variable vTable          as character no-undo.
  do
  on error  undo, return error substitute( "&1 (gen-row-keyr). &2&3&4", vss-workfile, return-value, chr(10), error-status :get-message ( error-status :num-messages ) )
  on stop   undo, return error substitute( "&1 (gen-row-keyr). stop", vss-workfile )
  on endkey undo, return error substitute( "&1 (gen-row-keyr). endkey", vss-workfile ):
      run gen-where-keyr-tab(i-tableSerach,
                             i-tablekey,
                             p-key-rec,
                             p-key-handle,
                             p-db-name,
                             p-tt-handle,
                             output v-where).
      if i-tableSerach ne "" and i-tableSerach ne ?
      then do:
         v-full-tbl-name = substitute( "&1.&2":U, p-db-name, i-tableSerach ).
         create buffer bh_tbl-name for table v-full-tbl-name .
      end.
      else do:
         if p-tt-handle = ? then do:
            assign
               vTable = entry( 1 , p-key-rec, chr(3) )
            .
            v-full-tbl-name = substitute( "&1.&2":U, p-db-name, vTable ).
            create buffer bh_tbl-name for table v-full-tbl-name .
         end.
         else do:
            create buffer bh_tbl-name for table p-tt-handle:table-handle .
         end.
      end.
      if p-tt-handle = ? then do:
         bh_tbl-name:find-first( v-where, p-stts-lock ) no-error .
      end.
      else do:
         bh_tbl-name:find-first( v-where ) no-error .
      end.
      o-hn = bh_tbl-name.
   end.
end procedure.
procedure gen-hn-keyr :
  define input  parameter p-key-rec    as character no-undo.
  define input  parameter p-key-handle as handle    no-undo .
  define input  parameter p-db-name    as character no-undo .
  define input  parameter p-tt-handle  as handle    no-undo .
  define input  parameter p-stts-lock  as integer   no-undo .
  define output parameter o-hn         as handle    no-undo.
  run gen-hn-keyr-tab(?,?,p-key-rec,p-key-handle,p-db-name,p-tt-handle,p-stts-lock,output o-hn).
end.
procedure gen-row-keyr :
  define input  parameter p-key-rec    as character no-undo.
  define input  parameter p-key-handle as handle    no-undo .
  define input  parameter p-db-name    as character no-undo .
  define input  parameter p-tt-handle  as handle    no-undo .
  define input  parameter p-stts-lock  as integer   no-undo .
  define output parameter p-tbl-row    as rowid     no-undo.
  define output parameter p-tbl-name   as character no-undo.
  define variable vHn as handle no-undo.
    run gen-hn-keyr-tab(?,?,p-key-rec,p-key-handle,p-db-name,p-tt-handle,p-stts-lock,output vHn).
    p-tbl-row = if vHn:available then vHn:rowid else ?.
    p-tbl-name =  vHn:table.
    delete object vHn no-error.
  if p-tbl-row = ? then do:
    return substitute( "Не найдена запись таблицы &2 по ключу &3", vss-include-info3, p-tbl-name, p-key-rec ).
  end.
  else do:
    return.
  end.
end procedure.
procedure gen-key-fv :
  define input  parameter p-key-rec    as character no-undo .
  define output parameter p-field-list as character no-undo .
  define output parameter p-value-list as character no-undo.
  do
  on error  undo, return error substitute( "&1 (gen-key-fv). &2&3&4", vss-workfile, return-value, chr(10), error-status :get-message ( error-status :num-messages ) )
  on stop   undo, return error substitute( "&1 (gen-key-fv). stop", vss-workfile )
  on endkey undo, return error substitute( "&1 (gen-key-fv). endkey", vss-workfile )
  :
    define variable v-full-tbl-name  as character no-undo .
    define variable bh_tbl-name      as handle    no-undo .
    define variable v-tbl-name       as character no-undo .
    define variable v-field-num      as integer   no-undo .
    define variable v-count-fld      as integer   no-undo .
    define variable v-inform         as character no-undo .
    define variable v-ind            as integer   no-undo .
    define variable v-idx-field-qnty as integer   no-undo .
    define variable v-delim-key      as character no-undo .
    if p-key-rec = ?
      or p-key-rec = "":U
    then do:
      return error substitute( "&1 (gen-key-fv). Ошибка задания входных параметров. Не задан уникальный ключ.", vss-include-info3 ).
    end.
    assign
      v-tbl-name      = entry( 1 , p-key-rec, chr(3) )
      v-full-tbl-name = substitute( "ub.&1":U, v-tbl-name )
    .
    create buffer bh_tbl-name for table v-full-tbl-name no-error .
    if error-status:error then return error substitute( "&1 (gen-key-fv). Ошибка задания входных параметров. Неверный уникальный ключ.", vss-include-info3 ).
    assign
      v-inform = bh_tbl-name:index-information(1)
      v-ind    = 2
    .
    do while v-inform <> ? and entry( 3, v-inform, ",":U ) <> "1":U
    on error undo, return error
    :
      assign
        v-inform = bh_tbl-name:index-information( v-ind )
        v-ind    = v-ind + 1
      .
    end.
    if v-inform = ?
      or LC( entry( 1, v-inform, ",":U ) ) = "default":U
      or entry( 3, v-inform, ",":U ) <> "1":U
    then do:
      delete object bh_tbl-name no-error.
      return error substitute( "&1. Таблица &2 не имеет первичного ключа в БД", vss-include-info3, v-tbl-name ).
    end.
    assign
      v-idx-field-qnty = num-entries( v-inform ) - 4
    .
    if v-idx-field-qnty < 2 then do:
      delete object bh_tbl-name no-error.
      return error substitute( "&1. Определенный первичный индекс (&2) не содержит списка полей для таблицы &3", vss-include-info3, v-inform, v-tbl-name ).
    end.
    assign
      p-field-list = "":U
      p-value-list = "":U
      v-delim-key  = "":U
      v-field-num  = num-entries( p-key-rec, chr(3) ) - 1
      v-count-fld  = 0
    .
    block_where:
    do v-ind = 1 to v-idx-field-qnty by 2
    on error undo, return error
    :
      assign
        v-count-fld = v-count-fld + 1
      .
      if v-count-fld > v-field-num then do:
        leave block_where.
      end.
      assign
        p-field-list = p-field-list + v-delim-key + entry( 4 + v-ind, v-inform, ",":U )
        p-value-list = p-value-list + v-delim-key + entry( v-count-fld + 1 , p-key-rec, chr(3) )
      .
      if v-ind = 1 then do:
        assign
          v-delim-key = chr(3)
        .
      end.
    end.
    delete object bh_tbl-name.
    if v-count-fld <> v-field-num then do:
      return error substitute( "&1. Не совпадает количество полей первичного ключа для таблицы &2 в БД", vss-include-info3, v-tbl-name ).
    end.
  end.
end procedure.
procedure gen-key-field :
  define input  parameter p-table      as character no-undo .
  define output parameter p-field-list as character no-undo .
  do
  on error  undo, return error substitute( "&1 (gen-key-fv). &2&3&4", vss-workfile, return-value, chr(10), error-status :get-message ( error-status :num-messages ) )
  on stop   undo, return error substitute( "&1 (gen-key-fv). stop", vss-workfile )
  on endkey undo, return error substitute( "&1 (gen-key-fv). endkey", vss-workfile )
  :
    define variable v-full-tbl-name  as character no-undo .
    define variable bh_tbl-name      as handle    no-undo .
    define variable v-tbl-name       as character no-undo .
    define variable v-field-num      as integer   no-undo .
    define variable v-count-fld      as integer   no-undo .
    define variable v-inform         as character no-undo .
    define variable v-ind            as integer   no-undo .
    define variable v-idx-field-qnty as integer   no-undo .
    define variable v-delim-key      as character no-undo .
    if p-table = ?
      or p-table = "":U
    then do:
      return error substitute( "&1 (gen-key-fv). Ошибка задания входных параметров. Не задан таблица.", vss-include-info3 ).
    end.
    assign
      v-tbl-name      = p-table
      v-full-tbl-name = substitute( "ub.&1":U, v-tbl-name )
    .
    create buffer bh_tbl-name for table v-full-tbl-name no-error .
    if error-status:error then return error substitute( "&1 (gen-key-fv). Ошибка задания входных параметров. Неверная таблица.", vss-include-info3 ).
    assign
      v-inform = bh_tbl-name:index-information(1)
      v-ind    = 2
    .
    do while v-inform <> ? and entry( 3, v-inform, ",":U ) <> "1":U
    on error undo, return error
    :
      assign
        v-inform = bh_tbl-name:index-information( v-ind )
        v-ind    = v-ind + 1
      .
    end.
    if v-inform = ?
      or LC( entry( 1, v-inform, ",":U ) ) = "default":U
      or entry( 3, v-inform, ",":U ) <> "1":U
    then do:
      return error substitute( "&1. Таблица &2 не имеет первичного ключа в БД", vss-include-info3, v-tbl-name ).
    end.
    assign
      v-idx-field-qnty = num-entries( v-inform ) - 4
    .
    if v-idx-field-qnty < 2 then do:
      return error substitute( "&1. Определенный первичный индекс (&2) не содержит списка полей для таблицы &3", vss-include-info3, v-inform, v-tbl-name ).
    end.
    assign
      p-field-list = "":U
      v-delim-key  = "":U
      v-count-fld  = 0
    .
    block_where:
    do v-ind = 1 to v-idx-field-qnty by 2
    on error undo, return error
    :
      assign
        v-count-fld = v-count-fld + 1
      .
      p-field-list = p-field-list + v-delim-key + entry( 4 + v-ind, v-inform, ",":U ).
      if v-ind = 1 then do:
        assign
          v-delim-key = chr(3)
        .
      end.
    end.
    delete object bh_tbl-name.
  end.
end procedure.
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
  for first rvs-doc no-lock where
            rvs-doc.obj-type   = iObjType
        and rvs-doc.obj-code   = iObjCode
        and rvs-doc.shift-date = iShiftDate
        and rvs-doc.shift-num  = iShiftNum
        and rvs-doc.status_    = 'факт':U
        and rvs-doc.rvs-type   = 'смена':U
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
       and prev_shift-obj.status_    =  'зкр':U
  :
    assign
      oShiftDate = prev_shift-obj.shift-date
      oShiftNum  = prev_shift-obj.shift-num
    .
  end.
  return.
end procedure.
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
      when integer('1':U) or
      when integer('17':U) then
      do:
        vWasSaled = vWasSaled + buf_chk-gds.doc-qnty.
        put stream prt unformatted
          buf_chk-gds.doc-code " "
          (if buf_chk-doc.chk-type = integer('1':U) then "Продажа"
           else if buf_chk-doc.chk-type = integer('6':U) then "Возврат"
           else "Тех.пролив") format "X(10)" " "
          buf_chk-gds.doc-qnty skip
        .
      end.
      when integer('6':U) then
      do:
        vWasSaled = vWasSaled + buf_chk-gds.doc-qnty.
        put stream prt unformatted
          buf_chk-gds.doc-code " "
          (if buf_chk-doc.chk-type = integer('1':U) then "Продажа"
           else if buf_chk-doc.chk-type = integer('6':U) then "Возврат"
           else "Тех.пролив") format "X(10)" " "
          buf_chk-gds.doc-qnty skip
        .
      end.
    end case.
  end.
  oRes = (vTrkValueEnd - vTrkValueBeg) - vWasSaled.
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
       and prev_rvs-doc.status_    = 'факт':U
       and prev_rvs-doc.rvs-type   = 'контроль':U
  :
    for each clos_chk-doc no-lock where
             clos_chk-doc.obj-type   = iObjType
         and clos_chk-doc.obj-code   = iObjCode
         and clos_chk-doc.shift-date = iShiftDate
         and clos_chk-doc.shift-num  = iShiftNum
         and clos_chk-doc.chk-type   = 13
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
          when integer('1':U) or
          when integer('17':U) then
          do:
            vWasSaled = vWasSaled + buf_chk-gds.doc-qnty.
          end.
          when integer('6':U) then
          do:
            vWasSaled = vWasSaled - buf_chk-gds.doc-qnty.
          end.
        end case.
      end.
    end.
  end.
  oRes = vWasSaled.
end procedure.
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
       and icnt-doc.status_    = 'факт':U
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
        and rvs-doc.status_    = 'факт':U
        and rvs-doc.rvs-type   = 'смена':U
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
output stream prt to shift-diff.txt.
define variable vCalcDate as date no-undo.
vCalcDate = today.
FOR EACH buf_clients WHERE
         buf_clients.db-num   = p-db-num
     AND buf_clients.obj-type = 'маг':U
:
define variable vss-include-info4 as character format "x(65)" no-undo initial "@(#)$Workfile$ $Revision$".
run get-ptrl-prop in this-procedure
  ( input buf_clients.obj-type
  , input buf_clients.obj-code
  ) .
_SHIFT_OBJ:
for each shift-obj no-lock where
         shift-obj.obj-type   =  buf_clients.obj-type
     and shift-obj.obj-code   =  buf_clients.obj-code
     and shift-obj.shift-date <= vCalcDate
     and shift-obj.shift-date >= vCalcDate - 3
     and shift-obj.status_    =  'зкр':U
    by shift-obj.shift-date desc by shift-obj.shift-num desc
:
  for first shift-diff no-lock where
            shift-diff.obj-type   =  buf_clients.obj-type
        and shift-diff.obj-code   =  buf_clients.obj-code
        and shift-diff.shift-date =  shift-obj.shift-date
        and shift-diff.shift-num  =  shift-obj.shift-num
  :
    next _SHIFT_OBJ.
  end.
  _NOZZLE:
  for first rvs-doc no-lock where
            rvs-doc.obj-type   = buf_clients.obj-type
        and rvs-doc.obj-code   = buf_clients.obj-code
        and rvs-doc.status_    = 'факт':U
        and rvs-doc.shift-date = shift-obj.shift-date
        and rvs-doc.shift-num  = shift-obj.shift-num
        and rvs-doc.rvs-type   = 'смена':U,
      each  rvs-line-pump no-lock where
            rvs-line-pump.rvs-code = rvs-doc.rvs-code,
      first goods no-lock where
            goods.gds-code = rvs-line-pump.gds-code
      by rvs-line-pump.pump-code by rvs-line-pump.nozzle-code
  :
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
    for first next_shift-obj no-lock where
              next_shift-obj.obj-type = buf_clients.obj-type
          and next_shift-obj.obj-code = buf_clients.obj-code
          and ((next_shift-obj.shift-date = shift-obj.shift-date and
                next_shift-obj.shift-num > shift-obj.shift-num)
           or
              next_shift-obj.shift-date > shift-obj.shift-date)
          and next_shift-obj.status_    =  'зкр':U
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
    for first next_shift-obj no-lock where
              next_shift-obj.obj-type = buf_clients.obj-type
          and next_shift-obj.obj-code = buf_clients.obj-code
          and ((next_shift-obj.shift-date = shift-obj.shift-date and
                next_shift-obj.shift-num > shift-obj.shift-num)
           or
              next_shift-obj.shift-date > shift-obj.shift-date)
          and next_shift-obj.status_    =  'тек':U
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
  end.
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
