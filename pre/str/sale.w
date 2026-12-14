define input        parameter PARPARENTPROC as handle no-undo .
define input        parameter i-mode        as character no-undo .
define input-output parameter p-doc-rec     as recid no-undo .
define input-output parameter p-call-prog   as handle no-undo .
define input-output parameter p-next-prev   as character no-undo .
define parameter buffer ink-doc for ub.inkas.
run str/sale-pump.w(PARPARENTPROC,
                    i-mode,
                    true,
                    input-output p-doc-rec,
                    input-output p-call-prog,
                    input-output p-next-prev,
                    buffer ink-doc).
