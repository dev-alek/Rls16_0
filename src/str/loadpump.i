  define temp-table pumpCash no-undo
     field Status_ as integer serialize-name "Status"
     field StatusMsg as character
     field EVENT_TYPE as character serialize-name "EVENT_TYPE"
     field Grade as character  serialize-name "Grade"
     field ReferenceTime as datetime serialize-name "ReferenceTime"
     field Nozzle as integer  serialize-name "Nozzle"
     field SYSLOG_IDENTIFIER as character  serialize-name "SYSLOG_IDENTIFIER"
     field Volume as decimal serialize-name "Volume"
     field Value_ as decimal serialize-name "Value"
     field RecordID as  int64 serialize-name "RecordID"
     field Pump as int serialize-name "Pump"
     field Type as character serialize-name "Type"
     field MESSAGE_ as char serialize-name "MESSAGE_ID"
  index ReferenceTime ReferenceTime
  index EVENT_TYPE EVENT_TYPE ReferenceTime.
  
  { def/funcmet.i loadtt handle }
     (idump as memptr):
     define variable hTT as handle no-undo.
     hTT = temp-table pumpCash:handle.
     hTT:read-json("memptr",idump, "EMPTY").
     return   hTT.
  end.