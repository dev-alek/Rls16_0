block-level on error undo, throw.

&scoped-define main-tbl shift-diff
TRIGGER PROCEDURE FOR WRITE OF ub.{&main-tbl}
  new buffer new-{&main-tbl}
  old buffer old-{&main-tbl}
.

define variable vss-revision    as character no-undo init "$Revision$":U .
define variable vss-author      as character no-undo init "$Author$":U .
define variable vss-date        as character no-undo init "$Date$":U .
define variable vss-workfile    as character no-undo init "$Workfile$":U .
define variable vss-archive     as character no-undo init "$Archive$":U .
define variable vss-description as character no-undo init "Триггер на изменение таблицы {&main-tbl}".

{ trg/trghistnws.i 
  &nws = yes 
  &nobufhist  = yes
}
