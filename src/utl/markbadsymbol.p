
/*------------------------------------------------------------------------
    File        : markBadSymbol.p
    Purpose     : 

    Syntax      :

    Description : Проверка на допустимые символы в марках

    Author(s)   : SSlivenko
    Created     : Thu Oct 01 12:40:25 MSK 2026
    Notes       :
  ----------------------------------------------------------------------*/

/* ***************************  Definitions  ************************** */

block-level on error undo, throw.

define input parameter p-mark as character no-undo .
define output parameter p-ok as logical no-undo .

/* ********************  Preprocessor Definitions  ******************** */


/* ***************************  Main Block  *************************** */

define variable ii as integer no-undo .
define variable cChar as character no-undo .
define variable cAllowed as character no-undo .

cAllowed = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789!"%&()*+,-./_:;=<>?' .
cAllowed = cAllowed + "'".

do ii = 1 to length(p-mark):
  cChar = substring(p-mark, ii, 1).

  if index(cAllowed, cChar) = 0
  then do :
    assign p-ok = false .
    return .
  end .
end .

assign p-ok = true .
return .
