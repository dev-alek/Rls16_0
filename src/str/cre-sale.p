block-level on error undo, throw.

define input parameter parparentproc   as widget-handle no-undo .
define input parameter i-curr-obj-type like ub.clients.obj-type no-undo .
define input parameter i-curr-obj-code like ub.clients.obj-code no-undo .
define input parameter i-mode          as character no-undo .
define input parameter i-silent        as character no-undo .
define input parameter i-shift-mode    as character no-undo .
define input-output parameter p-inkas-code    like ub.inkas.inkas-code no-undo .
define input parameter i-create-status like ub.trn-doc.status_ no-undo .

run str/cre-sale-pump.p(parparentproc,
                        i-curr-obj-type,
                        i-curr-obj-code,
                        i-mode,
                        i-silent,
                        i-shift-mode,
                        true,
                        input-output p-inkas-code,
                        i-create-status).                   

