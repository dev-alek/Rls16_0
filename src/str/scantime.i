&if defined (varManual) eq 0
&then
&glob varManual v-manual
&endif
&if defined (varScan) eq 0
&then
&glob varScan v-scan-str
&endif

&if defined (procScan) eq 0
&then
&glob procScan proc-any-key
&endif

&if defined(def-scanmark) eq 0
&then
&glob def-scanmark yes
def var speedAll as int64 no-undo.
def var v-scan-str-all as char no-undo.
 
define variable {&varScan}           as character no-undo.
define variable {&varManual}         as logical   no-undo.
&endif

&if defined(scanEnd) ne 0
&then
    if  log-manager:logfile-name ne ?
    then do:
         def var speed as int64 no-undo.
         speed = etime.
      
         log-manager:write-message(substitute('Последовательность символов "&1" была просканирована за &2 мс',{&varScan}, speed), "ScanSpeed"). 
         speedAll = speedAll + speed.
         v-scan-str-all = v-scan-str-all + {&varScan} no-error.
         log-manager:write-message(substitute('Последовательность символов целиком "&1" сканировалась за &2 мс',v-scan-str-all, speedall), "ScanSpeed").
         speedAll = 0.
    end.
&endif

&if defined(defProcScan) ne 0
&then
&ANALYZE-SUSPEND _UIB-CODE-BLOCK _PROCEDURE proc-any-key Dialog-Frame 
procedure proc-any-key :
    if {&varScan} = ""
    then etime(yes).
      
      if  not {&varManual} and {&varScan} ne ""
      then do: 
         if etime > {&SCAN_TIMEOUT_MS}
            then 
         do:
            if  log-manager:logfile-name ne ?
            then do:
               def var speed as int64 no-undo.
               speed = etime.

               log-manager:write-message(substitute('Последовательность символов "&1" была сброшена после &2 мс',{&varScan}, speed), "ScanSpeed"). 
            end.
            v-scan-str-all = v-scan-str-all + {&varScan}  no-error.
            {&varScan} = "".
            speedAll = speedAll + speed.
            etime(yes).
         end.
     end.
   {&varScan} = {&varScan} + last-event:label.
end.

/* _UIB-CODE-BLOCK-END */
&ANALYZE-RESUME
&endif