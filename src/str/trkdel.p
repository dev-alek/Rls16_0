   block-level on error undo, throw.
  
  
   define input  parameter ipump       as integer  no-undo.
   define input  parameter iNozzle      as integer  no-undo.
   define input  parameter idateStart as datetime no-undo.
   define input  parameter idateEnd   as datetime no-undo.
   
   define variable mBufTargetTable as handle    no-undo.
   define variable mBufSourseTable as handle    no-undo.
   define variable mQuery          as handle    no-undo.
   define variable mWhere          as character no-undo.
   
   
   create buffer mBufSourseTable for table "pump-atd".
   create query mQuery.
   if ipump ne ?
   then do:
      if mWhere ne "" then mWhere = mWhere + " and ".
      mWhere =  mWhere + substitute ("&1.&2 eq &3",mBufSourseTable:name, "pump", ipump).
   end.
   if iNozzle ne ?
   then do:
      if mWhere ne "" then mWhere = mWhere + " and ".
      mWhere =  mWhere + substitute ("&1.&2 eq &3",mBufSourseTable:name, "Nozzle", iNozzle).
   end.
   
   if idateStart ne ?
   then do:
      if mWhere ne "" then mWhere = mWhere + " and ".
      mWhere =  mWhere + substitute ("&1.&2 ge '&3'",mBufSourseTable:name, "ReferenceTime", idateStart).
   end.
   if idateEnd ne ?
   then do:
      if mWhere ne "" then mWhere = mWhere + " and ".
      mWhere =  mWhere + substitute ("&1.&2 le '&3'",mBufSourseTable:name, "ReferenceTime", idateEnd).
   end.
/*   message mWhere    */
/*   view-as alert-box.*/
   do transaction:
   mQuery:set-buffers(mBufSourseTable).
   mQuery:query-prepare("preselect EACH " + mBufSourseTable:name + " where " + mWhere + " exclusive-lock").
   mQuery:query-open().
   mQuery:get-first().
   
   do while mBufSourseTable:available:
      
      mBufSourseTable:buffer-delete ().  
      mQuery:get-next().
   end.
   mQuery:query-close().
   delete object mQuery.
   delete object mBufSourseTable.
   end.