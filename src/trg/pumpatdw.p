block-level on error undo, throw.
TRIGGER PROCEDURE FOR WRITE OF ub.pump-atd OLD old-pump-atd.
{ cmp/trg-def.i}
pump-atd.id = next-value (s-pump-atd-id, {&db-name_schema}).
