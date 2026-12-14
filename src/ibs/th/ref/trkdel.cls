 /*------------------------------------------------------------------------
    File        : trkdel
    Purpose     : 
    Syntax      : 
    Description : 
    Author(s)   : Daru
    Created     : Sun Nov 08 07:04:12 MSK 2026
    Notes       : 
  ----------------------------------------------------------------------*/
using Progress.Windows.Form.
  
block-level on error undo, throw.
class ibs.th.ref.trkdel inherits Form : 

   define private variable components as System.ComponentModel.IContainer no-undo.
    define private variable buttonOk as System.Windows.Forms.Button no-undo.
    define private variable buttonCancel as System.Windows.Forms.Button no-undo.
   define private variable dateEnd as System.Windows.Forms.DateTimePicker no-undo.
   define private variable dateStart as System.Windows.Forms.DateTimePicker no-undo.
   define private variable label1 as System.Windows.Forms.Label no-undo.
   define private variable label3 as System.Windows.Forms.Label no-undo.
   define private variable label2 as System.Windows.Forms.Label no-undo.
   define private variable pump as System.Windows.Forms.ComboBox no-undo.
   define private variable nozzle as System.Windows.Forms.ComboBox no-undo.
    
   constructor public trkdel( ):
   
      super().
      InitializeComponent ( ).
      catch e as Progress.Lang.Error:
         undo, throw e.
      end catch.      

   end constructor.

   destructor public trkdel( ):

      if valid-object(components) then do:
         cast(components, System.IDisposable):Dispose().
      end.

   end destructor.   

    method private void okButton_Click (sender as System.Object, e as System.EventArgs):
      this-object:DialogResult = System.Windows.Forms.DialogResult:Ok.
      this-object:Close ( ). 
   end method.

   method private void cancelButton_Click (sender as System.Object, e as System.EventArgs):
     run str/trkdel.p(if pump:text eq "все" then ? else int(pump:text), 
                      if pump:text eq "все" then ? else int(nozzle:text), 
                      if dateStart:checked then dateStart:value else ?, 
                      if dateEnd:checked   then dateEnd:value   else ?) no-error.
     if not error-status:error
     then
        message "Данные успешно удалены."
        view-as alert-box.
     else
        message return-value error-status:get-message (1)
        view-as alert-box.
   end method.
    
   method private void InitializeComponent ( ):

      /* NOTE: The following method is automatically generated.
         
         We strongly suggest that the contents of this method only be modified using the 
         Visual Designer to avoid any incompatible modifications.
         
         Modifying the contents of this method using a code editor will invalidate any support for this file. */
      
      this-object:buttonOk = new System.Windows.Forms.Button().
      this-object:buttonCancel = new System.Windows.Forms.Button().
      this-object:dateStart = new System.Windows.Forms.DateTimePicker().
      this-object:label1 = new System.Windows.Forms.Label().
      this-object:pump = new System.Windows.Forms.ComboBox().
      this-object:label2 = new System.Windows.Forms.Label().
      this-object:nozzle = new System.Windows.Forms.ComboBox().
      this-object:label3 = new System.Windows.Forms.Label().
      this-object:dateEnd = new System.Windows.Forms.DateTimePicker().
      this-object:SuspendLayout().
      /*  */
      /* buttonOk */
      /*  */
      this-object:buttonOk:Location = new System.Drawing.Point(12, 11).
      this-object:buttonOk:Name = "buttonOk".
      this-object:buttonOk:Size = new System.Drawing.Size(75, 23).
      this-object:buttonOk:TabIndex = 0.
      this-object:buttonOk:Text = "Выход".
      this-object:buttonOk:UseCompatibleTextRendering = true.
      this-object:buttonOk:Click:Subscribe(this-object:okButton_Click).
      /*  */
      /* buttonCancel */
      /*  */
      this-object:buttonCancel:DialogResult = System.Windows.Forms.DialogResult:Cancel.
      this-object:buttonCancel:Location = new System.Drawing.Point(93, 11).
      this-object:buttonCancel:Name = "buttonCancel".
      this-object:buttonCancel:Size = new System.Drawing.Size(75, 23).
      this-object:buttonCancel:TabIndex = 1.
      this-object:buttonCancel:Text = "Удалить".
      this-object:buttonCancel:UseCompatibleTextRendering = true.
      this-object:buttonCancel:Click:Subscribe(this-object:cancelButton_Click).
      /*  */
      /* dateStart */
      /*  */
      this-object:dateStart:Checked = false.
      this-object:dateStart:CustomFormat = "dd.MM.yyyy HH:mm:ss.sss".
      this-object:dateStart:Format = System.Windows.Forms.DateTimePickerFormat:Custom.
      this-object:dateStart:Location = new System.Drawing.Point(12, 81).
      this-object:dateStart:Name = "dateStart".
      this-object:dateStart:ShowCheckBox = true.
      this-object:dateStart:Size = new System.Drawing.Size(176, 20).
      this-object:dateStart:TabIndex = 2.
      /*  */
      /* label1 */
      /*  */
      this-object:label1:Location = new System.Drawing.Point(12, 41).
      this-object:label1:Name = "label1".
      this-object:label1:Size = new System.Drawing.Size(37, 23).
      this-object:label1:TabIndex = 3.
      this-object:label1:Text = "ТРК :".
      this-object:label1:TextAlign = System.Drawing.ContentAlignment:MiddleCenter.
      this-object:label1:UseCompatibleTextRendering = true.
      /*  */
      /* pump */
      /*  */
      this-object:pump:FormattingEnabled = true.
      @VisualDesigner.FormMember (NeedsInitialize="false", InitializeArray="true").
      define variable arrayvar0 as System.Object extent 21 no-undo.
      arrayvar0[1] = "Все".
      arrayvar0[2] = "1".
      arrayvar0[3] = "2".
      arrayvar0[4] = "3".
      arrayvar0[5] = "4".
      arrayvar0[6] = "5".
      arrayvar0[7] = "6".
      arrayvar0[8] = "7".
      arrayvar0[9] = "8".
      arrayvar0[10] = "9".
      arrayvar0[11] = "10".
      arrayvar0[12] = "11".
      arrayvar0[13] = "12".
      arrayvar0[14] = "13".
      arrayvar0[15] = "14".
      arrayvar0[16] = "15".
      arrayvar0[17] = "16".
      arrayvar0[18] = "17".
      arrayvar0[19] = "18".
      arrayvar0[20] = "19".
      arrayvar0[21] = "20".
      this-object:pump:Items:AddRange(arrayvar0).
      this-object:pump:Location = new System.Drawing.Point(47, 43).
      this-object:pump:Name = "pump".
      this-object:pump:Size = new System.Drawing.Size(121, 21).
      this-object:pump:TabIndex = 5.
      this-object:pump:Text = "Все".
      /*  */
      /* label2 */
      /*  */
      this-object:label2:Location = new System.Drawing.Point(174, 41).
      this-object:label2:Name = "label2".
      this-object:label2:Size = new System.Drawing.Size(60, 23).
      this-object:label2:TabIndex = 6.
      this-object:label2:Text = "Пистолет :".
      this-object:label2:TextAlign = System.Drawing.ContentAlignment:MiddleRight.
      this-object:label2:UseCompatibleTextRendering = true.
      /*  */
      /* nozzle */
      /*  */
      this-object:nozzle:FormattingEnabled = true.
      @VisualDesigner.FormMember (NeedsInitialize="false", InitializeArray="true").
      define variable arrayvar1 as System.Object extent 21 no-undo.
      arrayvar1[1] = "Все".
      arrayvar1[2] = "1".
      arrayvar1[3] = "2".
      arrayvar1[4] = "3".
      arrayvar1[5] = "4".
      arrayvar1[6] = "5".
      arrayvar1[7] = "6".
      arrayvar1[8] = "7".
      arrayvar1[9] = "8".
      arrayvar1[10] = "9".
      arrayvar1[11] = "10".
      arrayvar1[12] = "11".
      arrayvar1[13] = "12".
      arrayvar1[14] = "13".
      arrayvar1[15] = "14".
      arrayvar1[16] = "15".
      arrayvar1[17] = "16".
      arrayvar1[18] = "17".
      arrayvar1[19] = "18".
      arrayvar1[20] = "19".
      arrayvar1[21] = "20".
      this-object:nozzle:Items:AddRange(arrayvar1).
      this-object:nozzle:Location = new System.Drawing.Point(241, 42).
      this-object:nozzle:Name = "nozzle".
      this-object:nozzle:Size = new System.Drawing.Size(121, 21).
      this-object:nozzle:TabIndex = 7.
      this-object:nozzle:Text = "Все".
      /*  */
      /* label3 */
      /*  */
      this-object:label3:Location = new System.Drawing.Point(194, 81).
      this-object:label3:Name = "label3".
      this-object:label3:Size = new System.Drawing.Size(40, 23).
      this-object:label3:TabIndex = 8.
      this-object:label3:Text = "-".
      this-object:label3:TextAlign = System.Drawing.ContentAlignment:MiddleCenter.
      this-object:label3:UseCompatibleTextRendering = true.
      /*  */
      /* dateEnd */
      /*  */
      this-object:dateEnd:CustomFormat = "dd.MM.yyyy HH:mm:ss.sss".
      this-object:dateEnd:Format = System.Windows.Forms.DateTimePickerFormat:Custom.
      this-object:dateEnd:Location = new System.Drawing.Point(241, 81).
      this-object:dateEnd:Name = "dateEnd".
      this-object:dateEnd:ShowCheckBox = true.
      this-object:dateEnd:Size = new System.Drawing.Size(173, 20).
      this-object:dateEnd:TabIndex = 9.
      /*  */
      /* trkdel */
      /*  */
      this-object:AcceptButton = this-object:buttonOk.
      this-object:CancelButton = this-object:buttonCancel.
      this-object:ClientSize = new System.Drawing.Size(426, 118).
      this-object:Controls:Add(this-object:dateEnd).
      this-object:Controls:Add(this-object:label3).
      this-object:Controls:Add(this-object:nozzle).
      this-object:Controls:Add(this-object:label2).
      this-object:Controls:Add(this-object:pump).
      this-object:Controls:Add(this-object:label1).
      this-object:Controls:Add(this-object:dateStart).
      this-object:Controls:Add(this-object:buttonCancel).
      this-object:Controls:Add(this-object:buttonOk).
      this-object:FormBorderStyle = System.Windows.Forms.FormBorderStyle:FixedDialog.
      this-object:MaximizeBox = false.
      this-object:MinimizeBox = false.
      this-object:Name = "trkdel".
      this-object:ShowInTaskbar = false.
      this-object:StartPosition = System.Windows.Forms.FormStartPosition:CenterParent.
      this-object:Text = "Удаление счетчиков ТРК".
      this-object:ResumeLayout(false).
      catch e as Progress.Lang.Error:
         undo, throw e.
      end catch.
   end method. 
 
   method public void ShowModalDialog(  ):
      
      wait-for this-object:ShowDialog().

   end method.


 
end class.
