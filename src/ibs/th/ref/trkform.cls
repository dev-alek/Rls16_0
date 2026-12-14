 
 /*------------------------------------------------------------------------
    File        : trkform
    Purpose     : 
    Syntax      : 
    Description : 
    Author(s)   : Daru
    Created     : Wed Nov 04 18:17:06 MSK 2026
    Notes       : 
  ----------------------------------------------------------------------*/

using Progress.Lang.*.
using Progress.Windows.Form.

block-level on error undo, throw.

class ibs.th.ref.trkform inherits Form: 
   
   define private variable bindingtrk as Progress.Data.BindingSource no-undo.
   define private variable components as System.ComponentModel.IContainer no-undo.
   define private variable volumeDataGridViewTextBoxColumn as System.Windows.Forms.DataGridViewTextBoxColumn no-undo.
   define private variable trkview as System.Windows.Forms.DataGridView no-undo.
   define private variable referenceTimeDataGridViewTextBoxColumn as System.Windows.Forms.DataGridViewTextBoxColumn no-undo.
   define private variable pumpDataGridViewTextBoxColumn as System.Windows.Forms.DataGridViewTextBoxColumn no-undo.
   define private variable nozzleDataGridViewTextBoxColumn as System.Windows.Forms.DataGridViewTextBoxColumn no-undo.
   define private variable exit as System.Windows.Forms.Button no-undo.

      
   constructor public trkform (  ):
      
      
      super().
      InitializeComponent().
      this-object:ComponentsCollection:ADD(this-object:components).
      catch e as Progress.Lang.Error:
         undo, throw e.
      end catch.

   end constructor.
   
   constructor public trkform ( iQuery as handle ):
      super().
      InitializeComponent().
      this-object:ComponentsCollection:ADD(this-object:components).
      bindingtrk:handle =iQuery.
      bindingtrk:RefreshAll().
      catch e as Progress.Lang.Error:
         undo, throw e.
      end catch.

   end constructor.

	/*------------------------------------------------------------------------------
	 Purpose:
	 Notes:
	------------------------------------------------------------------------------*/
	@VisualDesigner.
	method private void exit_Click( input sender as System.Object, input e as System.EventArgs ):
		this-object:DialogResult = System.Windows.Forms.DialogResult:Ok.
      this-object:Close ( ).
		return.

	end method.

   method private void InitializeComponent(  ):
      
      /* NOTE: The following method is automatically generated.
      
      We strongly suggest that the contents of this method only be modified using the
      Visual Designer to avoid any incompatible modifications.
      
      Modifying the contents of this method using a code editor will invalidate any support for this file. */
      this-object:components = new System.ComponentModel.Container().
      @VisualDesigner.FormMember (NeedsInitialize="true").
      define variable tableDesc1 as Progress.Data.TableDesc no-undo.
      tableDesc1 = new Progress.Data.TableDesc("pump-atd").
      this-object:exit = new System.Windows.Forms.Button().
      this-object:trkview = new System.Windows.Forms.DataGridView().
      this-object:referenceTimeDataGridViewTextBoxColumn = new System.Windows.Forms.DataGridViewTextBoxColumn().
      this-object:pumpDataGridViewTextBoxColumn = new System.Windows.Forms.DataGridViewTextBoxColumn().
      this-object:nozzleDataGridViewTextBoxColumn = new System.Windows.Forms.DataGridViewTextBoxColumn().
      this-object:volumeDataGridViewTextBoxColumn = new System.Windows.Forms.DataGridViewTextBoxColumn().
      this-object:bindingtrk = new Progress.Data.BindingSource(this-object:components).
      cast(this-object:trkview, System.ComponentModel.ISupportInitialize):BeginInit().
      cast(this-object:bindingtrk, System.ComponentModel.ISupportInitialize):BeginInit().
      this-object:SuspendLayout().
      /*  */
      /* exit */
      /*  */
      this-object:exit:Location = new System.Drawing.Point(12, 12).
      this-object:exit:Name = "exit".
      this-object:exit:Size = new System.Drawing.Size(75, 23).
      this-object:exit:TabIndex = 0.
      this-object:exit:Text = "Выход".
      this-object:exit:UseCompatibleTextRendering = true.
      this-object:exit:UseVisualStyleBackColor = true.
      this-object:exit:Click:Subscribe(this-object:exit_Click).
      /*  */
      /* trkview */
      /*  */
      this-object:trkview:AllowUserToAddRows = false.
      this-object:trkview:AllowUserToDeleteRows = false.
      define variable nestedvar0 as System.Windows.Forms.AnchorStyles no-undo.
      nestedvar0 = cast(Progress.Util.EnumHelper:Or(cast(Progress.Util.EnumHelper:Or(System.Windows.Forms.AnchorStyles:Top, System.Windows.Forms.AnchorStyles:Bottom), System.Windows.Forms.AnchorStyles), System.Windows.Forms.AnchorStyles:Left), System.Windows.Forms.AnchorStyles).
      this-object:trkview:Anchor = cast(Progress.Util.EnumHelper:Or(nestedvar0, System.Windows.Forms.AnchorStyles:Right), System.Windows.Forms.AnchorStyles).
      this-object:trkview:AutoGenerateColumns = false.
      this-object:trkview:AutoSizeColumnsMode = System.Windows.Forms.DataGridViewAutoSizeColumnsMode:Fill.
      this-object:trkview:BorderStyle = System.Windows.Forms.BorderStyle:Fixed3D.
      this-object:trkview:ColumnHeadersHeightSizeMode = System.Windows.Forms.DataGridViewColumnHeadersHeightSizeMode:AutoSize.
      @VisualDesigner.FormMember (NeedsInitialize="false", InitializeArray="true").
      define variable arrayvar0 as System.Windows.Forms.DataGridViewColumn extent 4 no-undo.
      arrayvar0[1] = this-object:referenceTimeDataGridViewTextBoxColumn.
      arrayvar0[2] = this-object:pumpDataGridViewTextBoxColumn.
      arrayvar0[3] = this-object:nozzleDataGridViewTextBoxColumn.
      arrayvar0[4] = this-object:volumeDataGridViewTextBoxColumn.
      this-object:trkview:Columns:AddRange(arrayvar0).
      this-object:trkview:DataSource = this-object:bindingtrk.
      this-object:trkview:Location = new System.Drawing.Point(0, 42).
      this-object:trkview:Name = "trkview".
      this-object:trkview:ReadOnly = true.
      this-object:trkview:RowHeadersVisible = false.
      this-object:trkview:Size = new System.Drawing.Size(455, 265).
      this-object:trkview:StandardTab = true.
      this-object:trkview:TabIndex = 1.
      /*  */
      /* referenceTimeDataGridViewTextBoxColumn */
      /*  */
      this-object:referenceTimeDataGridViewTextBoxColumn:AutoSizeMode = System.Windows.Forms.DataGridViewAutoSizeColumnMode:Fill.
      this-object:referenceTimeDataGridViewTextBoxColumn:DataPropertyName = "ReferenceTime".
      this-object:referenceTimeDataGridViewTextBoxColumn:HeaderText = "Время события ".
      this-object:referenceTimeDataGridViewTextBoxColumn:Name = "referenceTimeDataGridViewTextBoxColumn".
      this-object:referenceTimeDataGridViewTextBoxColumn:ReadOnly = true.
      /*  */
      /* pumpDataGridViewTextBoxColumn */
      /*  */
      this-object:pumpDataGridViewTextBoxColumn:AutoSizeMode = System.Windows.Forms.DataGridViewAutoSizeColumnMode:AllCells.
      this-object:pumpDataGridViewTextBoxColumn:DataPropertyName = "Pump".
      this-object:pumpDataGridViewTextBoxColumn:HeaderText = "ТРК".
      this-object:pumpDataGridViewTextBoxColumn:Name = "pumpDataGridViewTextBoxColumn".
      this-object:pumpDataGridViewTextBoxColumn:ReadOnly = true.
      this-object:pumpDataGridViewTextBoxColumn:Width = 53.
      /*  */
      /* nozzleDataGridViewTextBoxColumn */
      /*  */
      this-object:nozzleDataGridViewTextBoxColumn:AutoSizeMode = System.Windows.Forms.DataGridViewAutoSizeColumnMode:DisplayedCells.
      this-object:nozzleDataGridViewTextBoxColumn:DataPropertyName = "Nozzle".
      this-object:nozzleDataGridViewTextBoxColumn:HeaderText = "Пистолет".
      this-object:nozzleDataGridViewTextBoxColumn:Name = "nozzleDataGridViewTextBoxColumn".
      this-object:nozzleDataGridViewTextBoxColumn:ReadOnly = true.
      this-object:nozzleDataGridViewTextBoxColumn:Width = 80.
      /*  */
      /* volumeDataGridViewTextBoxColumn */
      /*  */
      this-object:volumeDataGridViewTextBoxColumn:AutoSizeMode = System.Windows.Forms.DataGridViewAutoSizeColumnMode:Fill.
      this-object:volumeDataGridViewTextBoxColumn:DataPropertyName = "Volume".
      this-object:volumeDataGridViewTextBoxColumn:HeaderText = "Показание счетчика ТРК".
      this-object:volumeDataGridViewTextBoxColumn:Name = "volumeDataGridViewTextBoxColumn".
      this-object:volumeDataGridViewTextBoxColumn:ReadOnly = true.
      /*  */
      /* bindingtrk */
      /*  */
      this-object:bindingtrk:MaxDataGuess = 0.
      this-object:bindingtrk:NoLOBs = false.
      this-object:bindingtrk:Position = 0.
      @VisualDesigner.FormMember (NeedsInitialize="false", InitializeArray="true").
      define variable arrayvar1 as "Progress.Data.TableDesc[]" no-undo.
      arrayvar1 = new "Progress.Data.TableDesc[]"(0).
      tableDesc1:ChildTables = arrayvar1.
      @VisualDesigner.FormMember (NeedsInitialize="false", InitializeArray="true").
      define variable arrayvar2 as Progress.Data.ColumnPropDesc extent 4 no-undo.
      arrayvar2[1] = new Progress.Data.ColumnPropDesc("ReferenceTime", "Время события ", Progress.Data.DataType:DATETIME).
      arrayvar2[2] = new Progress.Data.ColumnPropDesc("Pump", "ТРК", Progress.Data.DataType:INTEGER).
      arrayvar2[3] = new Progress.Data.ColumnPropDesc("Nozzle", "Пистолет", Progress.Data.DataType:INTEGER).
      arrayvar2[4] = new Progress.Data.ColumnPropDesc("Volume", "Показание счетчика ТРК", Progress.Data.DataType:DECIMAL).
      tableDesc1:Columns = arrayvar2.
      this-object:bindingtrk:TableSchema = tableDesc1.
      /*  */
      /* trkform */
      /*  */
      this-object:ClientSize = new System.Drawing.Size(454, 306).
      this-object:Controls:Add(this-object:trkview).
      this-object:Controls:Add(this-object:exit).
      this-object:Name = "trkform".
      this-object:Text = "Счетчики ТРК".
      cast(this-object:trkview, System.ComponentModel.ISupportInitialize):EndInit().
      cast(this-object:bindingtrk, System.ComponentModel.ISupportInitialize):EndInit().
      this-object:ResumeLayout(false).
      catch e as Progress.Lang.Error:
         undo, throw e.
      end catch.
   end method.

   destructor public trkform ( ):

   end destructor.

end class.