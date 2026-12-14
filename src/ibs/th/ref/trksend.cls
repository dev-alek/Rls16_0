 
 /*------------------------------------------------------------------------
    File        : trksend
    Purpose     : 
    Syntax      : 
    Description : 
    Author(s)   : Daru
    Created     : Fri Nov 06 06:44:38 MSK 2026
    Notes       : 
  ----------------------------------------------------------------------*/

using Progress.Lang.*.
using Progress.Windows.Form.

block-level on error undo, throw.

class ibs.th.ref.trksend inherits Form: 
   
   define private variable bindingtrk as Progress.Data.BindingSource no-undo.
   define private variable bSend as System.Windows.Forms.Button no-undo.
   define private variable components as System.ComponentModel.IContainer no-undo.
   define private variable dateEnd as System.Windows.Forms.DateTimePicker no-undo.
   define private variable dateStart as System.Windows.Forms.DateTimePicker no-undo.
   define private variable dtrk as System.Windows.Forms.DataGridView no-undo.
   define private variable exit as System.Windows.Forms.Button no-undo.
   define private variable trkDataGridViewTextBoxColumn as System.Windows.Forms.DataGridViewTextBoxColumn no-undo.
   define private variable pumpDataGridViewTextBoxColumn as System.Windows.Forms.DataGridViewTextBoxColumn no-undo.
   define private variable lstart as System.Windows.Forms.Label no-undo.
   define private variable lend as System.Windows.Forms.Label no-undo.
   define variable hParParentProc as handle no-undo.
   {str/trkpump.i}
   constructor public trksend (parparent as handle ):
      
      this-object().
      hParParentProc = parparent.
      catch e as Progress.Lang.Error:
         undo, throw e.
      end catch.

   end constructor.
   
   define variable qh as handle no-undo.
   constructor public trksend ():
      
      super().
      InitializeComponent().
/*      bindingtrk:handle = temp-table tt-TrkPump:handle.*/
      create query qh. 
      qh:set-buffers(buffer tt-trkpump:HANDLE).
      qh:query-prepare("FOR EACH tt-trkpump by tt-trkpump.trk").
      qh:query-open ().
      bindingtrk:handle = qh.
      this-object:ComponentsCollection:ADD(this-object:components).
      catch e as Progress.Lang.Error:
         undo, throw e.
      end catch.

   end constructor.

	/*------------------------------------------------------------------------------
	 Purpose:
	 Notes:
	------------------------------------------------------------------------------*/
	@VisualDesigner.
	method private void bSend_Click( input sender as System.Object, input e as System.EventArgs ):
      bindingtrk:Assign().
      run str/send-pump.p(hParParentProc, 
                          if dateStart:checked then dateStart:value else ?, 
                          if dateEnd:checked   then dateEnd:value   else ?, 
                          table tt-TrkPump, 
                          false) no-error.
      if error-status:error
      then
         message "Произошла ошибка при загрузке данных" skip
                 return-value
                 error-status:get-message (1)
            view-as alert-box.
      bindingtrk:RefreshAll(). // нужно для продолжения редактирования записей
      return.
      define variable v-err-msg as character no-undo.
      catch exAppErrors as class Progress.Lang.AppError :
         v-err-msg = exAppErrors:ReturnValue .
         if v-err-msg > "" then . else do :
            v-err-msg = exAppErrors:GetMessage(1) .
            if v-err-msg > "" then . else v-err-msg = "AppError в модуле {&FILE-NAME}" .
         end .
         message "Произошла ошибка при загрузке данных" skip v-err-msg  view-as alert-box.
      end catch .
      catch exProErrors as class Progress.Lang.ProError :
         v-err-msg = exProErrors:GetMessage(1) . 
         if v-err-msg > "" then . else v-err-msg = "ProError в модуле {&FILE-NAME}" .
         message "Произошла ошибка при загрузке данных" skip "ProError" skip(1) v-err-msg /*skip exProErrors:CallStack*/ view-as alert-box.
      end catch .
      catch exAnyErrors as class Progress.Lang.Error:
         v-err-msg = "Unexpected error в модуле {&FILE-NAME} " + exAnyErrors:GetMessage(1).
         message "Произошла ошибка при загрузке данных" skip "LangError" skip(1) v-err-msg /*skip exAnyErrors:CallStack*/ view-as alert-box.
      end catch .
	end method.

	/*------------------------------------------------------------------------------
	 Purpose:
	 Notes:
	------------------------------------------------------------------------------*/
	@VisualDesigner.
	method private void exit_Click( input sender as System.Object, input e as System.EventArgs ):
      this-object:DialogResult = System.Windows.Forms.DialogResult:Ok.
      this-object:Close ( ).
	end method.

   method private void InitializeComponent(  ):
      
      /* NOTE: The following method is automatically generated.
      
      We strongly suggest that the contents of this method only be modified using the
      Visual Designer to avoid any incompatible modifications.
      
      Modifying the contents of this method using a code editor will invalidate any support for this file. */
      this-object:components = new System.ComponentModel.Container().
      @VisualDesigner.FormMember (NeedsInitialize="true").
      define variable tableDesc1 as Progress.Data.TableDesc no-undo.
      tableDesc1 = new Progress.Data.TableDesc("trkPump").
      this-object:exit = new System.Windows.Forms.Button().
      this-object:bSend = new System.Windows.Forms.Button().
      this-object:dateStart = new System.Windows.Forms.DateTimePicker().
      this-object:dateEnd = new System.Windows.Forms.DateTimePicker().
      this-object:lstart = new System.Windows.Forms.Label().
      this-object:lend = new System.Windows.Forms.Label().
      this-object:dtrk = new System.Windows.Forms.DataGridView().
      this-object:trkDataGridViewTextBoxColumn = new System.Windows.Forms.DataGridViewTextBoxColumn().
      this-object:pumpDataGridViewTextBoxColumn = new System.Windows.Forms.DataGridViewTextBoxColumn().
      this-object:bindingtrk = new Progress.Data.BindingSource(this-object:components).
      cast(this-object:dtrk, System.ComponentModel.ISupportInitialize):BeginInit().
      cast(this-object:bindingtrk, System.ComponentModel.ISupportInitialize):BeginInit().
      this-object:SuspendLayout().
      /*  */
      /* exit */
      /*  */
      this-object:exit:Location = new System.Drawing.Point(13, 13).
      this-object:exit:Name = "exit".
      this-object:exit:Size = new System.Drawing.Size(75, 23).
      this-object:exit:TabIndex = 0.
      this-object:exit:Text = "&Выход".
      this-object:exit:UseCompatibleTextRendering = true.
      this-object:exit:UseVisualStyleBackColor = true.
      this-object:exit:Click:Subscribe(this-object:exit_Click).
      /*  */
      /* bSend */
      /*  */
      this-object:bSend:Location = new System.Drawing.Point(95, 13).
      this-object:bSend:Name = "bSend".
      this-object:bSend:Size = new System.Drawing.Size(75, 23).
      this-object:bSend:TabIndex = 1.
      this-object:bSend:Text = "Запросить данные".
      this-object:bSend:UseCompatibleTextRendering = true.
      this-object:bSend:UseVisualStyleBackColor = true.
      this-object:bSend:Click:Subscribe(this-object:bSend_Click).
      /*  */
      /* dateStart */
      /*  */
      this-object:dateStart:CustomFormat = "dd.MM.yyyy HH:mm:ss.sss".
      this-object:dateStart:Format = System.Windows.Forms.DateTimePickerFormat:Custom.
      this-object:dateStart:Location = new System.Drawing.Point(38, 43).
      this-object:dateStart:Name = "dateStart".
      this-object:dateStart:ShowCheckBox = true.
      this-object:dateStart:Size = new System.Drawing.Size(200, 20).
      this-object:dateStart:TabIndex = 2.
      /*  */
      /* dateEnd */
      /*  */
      this-object:dateEnd:CustomFormat = "dd.MM.yyyy HH:mm:ss.sss".
      this-object:dateEnd:Format = System.Windows.Forms.DateTimePickerFormat:Custom.
      this-object:dateEnd:Location = new System.Drawing.Point(274, 43).
      this-object:dateEnd:Name = "dateEnd".
      this-object:dateEnd:ShowCheckBox = true.
      this-object:dateEnd:Size = new System.Drawing.Size(200, 20).
      this-object:dateEnd:TabIndex = 3.
      /*  */
      /* lstart */
      /*  */
      this-object:lstart:Location = new System.Drawing.Point(12, 43).
      this-object:lstart:Name = "lstart".
      this-object:lstart:Size = new System.Drawing.Size(20, 20).
      this-object:lstart:TabIndex = 4.
      this-object:lstart:Text = "C".
      this-object:lstart:TextAlign = System.Drawing.ContentAlignment:MiddleCenter.
      this-object:lstart:UseCompatibleTextRendering = true.
      /*  */
      /* lend */
      /*  */
      this-object:lend:Location = new System.Drawing.Point(248, 43).
      this-object:lend:Name = "lend".
      this-object:lend:Size = new System.Drawing.Size(20, 20).
      this-object:lend:TabIndex = 5.
      this-object:lend:Text = "по".
      this-object:lend:TextAlign = System.Drawing.ContentAlignment:MiddleRight.
      this-object:lend:UseCompatibleTextRendering = true.
      /*  */
      /* dtrk */
      /*  */
      define variable nestedvar0 as System.Windows.Forms.AnchorStyles no-undo.
      nestedvar0 = cast(Progress.Util.EnumHelper:Or(cast(Progress.Util.EnumHelper:Or(System.Windows.Forms.AnchorStyles:Top, System.Windows.Forms.AnchorStyles:Bottom), System.Windows.Forms.AnchorStyles), System.Windows.Forms.AnchorStyles:Left), System.Windows.Forms.AnchorStyles).
      this-object:dtrk:Anchor = cast(Progress.Util.EnumHelper:Or(nestedvar0, System.Windows.Forms.AnchorStyles:Right), System.Windows.Forms.AnchorStyles).
      this-object:dtrk:AutoGenerateColumns = false.
      this-object:dtrk:ColumnHeadersHeightSizeMode = System.Windows.Forms.DataGridViewColumnHeadersHeightSizeMode:AutoSize.
      @VisualDesigner.FormMember (NeedsInitialize="false", InitializeArray="true").
      define variable arrayvar0 as System.Windows.Forms.DataGridViewColumn extent 2 no-undo.
      arrayvar0[1] = this-object:trkDataGridViewTextBoxColumn.
      arrayvar0[2] = this-object:pumpDataGridViewTextBoxColumn.
      this-object:dtrk:Columns:AddRange(arrayvar0).
      this-object:dtrk:DataSource = this-object:bindingtrk.
      this-object:dtrk:Location = new System.Drawing.Point(12, 76).
      this-object:dtrk:Name = "dtrk".
      this-object:dtrk:Size = new System.Drawing.Size(462, 247).
      this-object:dtrk:TabIndex = 6.
      /*  */
      /* trkDataGridViewTextBoxColumn */
      /*  */
      this-object:trkDataGridViewTextBoxColumn:AutoSizeMode = System.Windows.Forms.DataGridViewAutoSizeColumnMode:ColumnHeader.
      this-object:trkDataGridViewTextBoxColumn:DataPropertyName = "trk".
      this-object:trkDataGridViewTextBoxColumn:HeaderText = "ТРК".
      this-object:trkDataGridViewTextBoxColumn:Name = "trkDataGridViewTextBoxColumn".
      this-object:trkDataGridViewTextBoxColumn:Width = 53.
      /*  */
      /* pumpDataGridViewTextBoxColumn */
      /*  */
      this-object:pumpDataGridViewTextBoxColumn:AutoSizeMode = System.Windows.Forms.DataGridViewAutoSizeColumnMode:Fill.
      this-object:pumpDataGridViewTextBoxColumn:DataPropertyName = "pump".
      this-object:pumpDataGridViewTextBoxColumn:HeaderText = "Пистолет".
      this-object:pumpDataGridViewTextBoxColumn:Name = "pumpDataGridViewTextBoxColumn".
      /*  */
      /* bindingtrk */
      /*  */
      this-object:bindingtrk:AutoUpdate = true.
      this-object:bindingtrk:MaxDataGuess = 0.
      this-object:bindingtrk:NoLOBs = false.
      this-object:bindingtrk:Position = 0.
      @VisualDesigner.FormMember (NeedsInitialize="false", InitializeArray="true").
      define variable arrayvar1 as "Progress.Data.TableDesc[]" no-undo.
      arrayvar1 = new "Progress.Data.TableDesc[]"(0).
      tableDesc1:ChildTables = arrayvar1.
      @VisualDesigner.FormMember (NeedsInitialize="false", InitializeArray="true").
      define variable arrayvar2 as Progress.Data.ColumnPropDesc extent 2 no-undo.
      arrayvar2[1] = new Progress.Data.ColumnPropDesc("trk", "ТРК", Progress.Data.DataType:INTEGER).
      arrayvar2[2] = new Progress.Data.ColumnPropDesc("pump", "Пистолет", Progress.Data.DataType:INTEGER).
      tableDesc1:Columns = arrayvar2.
      this-object:bindingtrk:TableSchema = tableDesc1.
      /*  */
      /* trksend */
      /*  */
      this-object:ClientSize = new System.Drawing.Size(486, 335).
      this-object:Controls:Add(this-object:dtrk).
      this-object:Controls:Add(this-object:lend).
      this-object:Controls:Add(this-object:lstart).
      this-object:Controls:Add(this-object:dateEnd).
      this-object:Controls:Add(this-object:dateStart).
      this-object:Controls:Add(this-object:bSend).
      this-object:Controls:Add(this-object:exit).
      this-object:Name = "trksend".
      this-object:Text = "Запрос счетчиков".
      cast(this-object:dtrk, System.ComponentModel.ISupportInitialize):EndInit().
      cast(this-object:bindingtrk, System.ComponentModel.ISupportInitialize):EndInit().
      this-object:ResumeLayout(false).
      catch e as Progress.Lang.Error:
         undo, throw e.
      end catch.
   end method.

	

   destructor public trksend ( ):
      if valid-handle(qh)
      then do: 
          qh:query-close().
          delete object qh.
      end.
   end destructor.

end class.