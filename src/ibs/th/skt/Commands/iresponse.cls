/*

$Revision$
$Author$
$Date$
$Workfile$
$Archive$



Автор: Морозов Александр Сергеевич
Дата создания: 01/30/15
Author: Alexandr Morozov
Creation date: 01/30/15

*/

using ibs.th.gbl.collection.paramCol.
using ibs.th.skt.Commands.ICommandStatus.
block-level on error undo, throw.
class ibs.th.skt.Commands.IResponse abstract: 


   &scop CRLF chr(13) + chr(10)
   &scop HdEnd chr(13) + chr(10) + chr(13) + chr(10)
   /*------------------------------------------------------------------------------
    Purpose:
    Notes:
   ------------------------------------------------------------------------------*/
   define public variable STSlist as class ICommandStatus no-undo.   
   define public property ParamWait as class paramCol no-undo 
   get.
   set.
   
   constructor public IResponse (  ):
      super ().
      STSlist   = new ICommandStatus(). 
      ParamWait = new paramCol().
   end constructor.
 
  
   define public property condition as char no-undo 
   get.
   set(arg as char):
      if STSlist:GetProp(arg) ne STSlist:Unknow
      then
         condition = arg.
   end.
   
   
   define public property Content-Type as character  no-undo init "text/html; charset=UTF-8" 
   get.
   set.
   
   define public property content-disposition as character  no-undo 
   get.
   set.
  define public property content-Md5 as character  no-undo 
  get.
  set.
  
   define public property saveFile as character  no-undo 
   set (arg as char):
      content-disposition = substitute ('attachment; filename="&1"',arg).
   end.
   
   
   define public property ContentLongChar as longchar no-undo 
   get.
   private set .
   
   define public property ConvertPage as character  no-undo 
   get.
   set(arg as char):
      ConvertPage = arg.
      if arg begins "windows-"
      then
         arg = substring (arg,9).
      FIX-CODEPAGE(ContentLongChar) = arg. 
   end.
   define public property Content as memptr no-undo 
   get.
   set(arg as memptr):
      Content = arg.
   end.
   define public property ContentLength as int64 no-undo 
   get : return get-size(Content) 
   . 
   end.
   
   method public void setContent(arg as longchar ):
      setContent(arg, false).
   end.
   method public void setContent(arg as longchar, saveOrigin as logical ):
      set-size(Content) = 0.
      ContentLongChar = arg.
      set-size(Content) = 1.
      if ConvertPage eq ""
      then
         copy-lob
         from object arg
         to object Content.
      else do:
         define variable pagecode as character no-undo.
         if ConvertPage begins "windows-"
         then
            pagecode = substring (ConvertPage,9).
         else
            pagecode = ConvertPage.
         copy-lob
         from object ContentLongChar
         to object Content 
         convert target codepage pagecode.
      end.
      content-Md5 = caps(string(hex-encode(md5-digest(Content)))).
   end.
   
   method public void setContent(arg as char ):
      setContent(arg, false).
   end.
  
   method public void setFile(arg as char ):
      setFile(arg,"").
   end.
   method public void setFile(arg as char,iparam as char ):
      define variable vtype    as character no-undo.
      define variable vConType as character no-undo.
      define variable vRas     as character no-undo.
      file-information:file-name =  arg.
      vtype = file-information:file-type.
      if    file-information:file-name eq "" 
         or vtype eq ?
         or index( vtype, "F") = 0
      then do:
         file-information:file-name = "cmp/" + arg.
         vtype = file-information:file-type.
         if    file-information:file-name eq "" 
            or vtype eq ?
            or index( vtype, "F") = 0
         then do:
            setNotFound404().
            return.
         end.
      end.
      vRas = entry(num-entries(file-information:file-name,"."),file-information:file-name,".").
      case vRas:
         when "icon" then vConType = "image/vnd.microsoft.icon". 
         when "jpg"  then vConType = "image/jpeg".
         when "jpeg" then vConType = "image/jpeg".
         when "png"  then vConType = "image/png". 
         when "txt" 
      or when "xml"  then vConType = "text/xml".
         when "json" then vConType = "application/json".
         when "html" then vConType = "text/html".
         when "csv"  then vConType = "text/csv".
         otherwise vConType = "raw".
      end.
      set-size(Content) = 0.
      set-size(Content) = file-information:file-size + 1.    
      copy-lob from file file-information:full-pathname to Content.
      Content-Type = vConType.
      /* Получаем MD5-хеш */
      content-Md5 = caps(string(hex-encode(md5-digest(Content)))).

      if iparam = "savefile"
      then do:
         
         define variable vSaveFile  as character no-undo.
         define variable vpos       as integer no-undo.
         vSaveFile = replace (file-information:file-name,"\","/").
         vpos = index(vSaveFile,"/").
         vSaveFile = substring (vSaveFile,vpos + 1).
         vSaveFile = replace (vSaveFile,"/","_").
         saveFile = vSaveFile.
      end.
   end.
   
   define public property HTTPOK as longchar 
   get():
      return  substitute("HTTP/1.1 200 OK&1Server: 4GL&1Content-Type: &3&5&6&1Content-Length: &4&2",
                         chr(13) + chr(10),
                         chr(13) + chr(10) + chr(13) + chr(10) , "&1","&2","&3","&4").
   end.
   
   define public property httpHead as longchar init ?
   
   get():
      if length (httpHead) > 0
      then
         return httpHead.
      setOK200().
      return httpHead.
      
   end.
   set.
   
   
   method void setBadRequest400():
      httpHead = substitute("HTTP/1.0 400 Bad Request&1Server: 4GL&2",{&CRLF},{&HdEnd}).
   end.
   
   method void setOK200():
      httpHead = substitute (HTTPOK,Content-Type,
                         string(ContentLength),
                         if content-disposition ne "" then chr(13) + chr(10) + "content-disposition:" + content-disposition else "",
                         if Content-MD5 ne "" then chr(13) + chr(10) + "Content-MD5: " + Content-MD5 else "").
   end.
   method void setNotFound404():
      httpHead = substitute("HTTP/1.0 404 Not Found&1Server: 4GL&2",{&CRLF},{&HdEnd}).
   end.
	/*------------------------------------------------------------------------------
	 Purpose:
	 Notes:
	------------------------------------------------------------------------------*/
	destructor public IResponse ( ):
	   define variable vFiles as character no-undo.
	   define variable vi     as integer no-undo.
	   vFiles = paramWait:getParamValue("DeleteFile").
	   if vFiles ne ?
	   then do vi = 1 to num-entries(vFiles):
	      os-delete value(entry(vi,vFiles)) recursive.
	   end.
	   delete object ParamWait.
	   set-size(Content) = 0.
           delete object STSlist.
	end destructor.
 
    
end class.
