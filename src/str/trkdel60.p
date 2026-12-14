run str/trkdel.p (?, ?, ?, add-interval (now, -62,"days")) no-error.
if error-status:error then
do:
  return error error-status:get-message(1).  
end.