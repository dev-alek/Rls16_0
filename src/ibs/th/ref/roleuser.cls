 /*------------------------------------------------------------------------
    File        : roleuser
    Purpose     : 
    Syntax      : 
    Description : 
    Author(s)   : Daru
    Created     : Fri Nov 20 01:34:26 MSK 2026
    Notes       : 
  ----------------------------------------------------------------------*/
using Progress.Windows.Form.
  
block-level on error undo, throw.
class ibs.th.ref.roleuser inherits Form : 
   {cmp/str-glbl.i class}
   define private variable bindingUser as Progress.Data.BindingSource no-undo.
   define private variable components as System.ComponentModel.IContainer no-undo.
    define private variable buttonOk as System.Windows.Forms.Button no-undo.
   define private variable dbnumDataGridViewTextBoxColumn as System.Windows.Forms.DataGridViewTextBoxColumn no-undo.
   define private variable gridUser as System.Windows.Forms.DataGridView no-undo.
   define private variable nikNameDataGridViewTextBoxColumn as System.Windows.Forms.DataGridViewTextBoxColumn no-undo.
   define private variable idDataGridViewTextBoxColumn as System.Windows.Forms.DataGridViewTextBoxColumn no-undo.
   define variable v-role-code as integer no-undo.
    constructor public roleuser( irole as integer ):
      this-object().
      v-role-code = irole.
      createUser().
   end constructor.
   constructor public roleuser( ):
   
      super().
      InitializeComponent ( ).
      catch e as Progress.Lang.Error:
         undo, throw e.
      end catch.      

   end constructor.

   destructor public roleuser( ):

      if valid-object(components) then do:
         cast(components, System.IDisposable):Dispose().
      end.

   end destructor.   

    method private void okButton_Click (sender as System.Object, e as System.EventArgs):
      this-object:DialogResult = System.Windows.Forms.DialogResult:Ok.
      this-object:Close ( ). 
   end method.

   method private void cancelButton_Click (sender as System.Object, e as System.EventArgs):
      this-object:DialogResult = System.Windows.Forms.DialogResult:Cancel.
      this-object:Close ( ).
   end method.
    
   method private void InitializeComponent ( ):

      /* NOTE: The following method is automatically generated.
         
         We strongly suggest that the contents of this method only be modified using the 
         Visual Designer to avoid any incompatible modifications.
         
         Modifying the contents of this method using a code editor will invalidate any support for this file. */
      
      this-object:components = new System.ComponentModel.Container().
      @VisualDesigner.FormMember (NeedsInitialize="true").
      define variable tableDesc2 as Progress.Data.TableDesc no-undo.
      tableDesc2 = new Progress.Data.TableDesc("user-acount").
      this-object:buttonOk = new System.Windows.Forms.Button().
      this-object:gridUser = new System.Windows.Forms.DataGridView().
      this-object:bindingUser = new Progress.Data.BindingSource(this-object:components).
      this-object:idDataGridViewTextBoxColumn = new System.Windows.Forms.DataGridViewTextBoxColumn().
      this-object:nikNameDataGridViewTextBoxColumn = new System.Windows.Forms.DataGridViewTextBoxColumn().
      this-object:dbnumDataGridViewTextBoxColumn = new System.Windows.Forms.DataGridViewTextBoxColumn().
      cast(this-object:gridUser, System.ComponentModel.ISupportInitialize):BeginInit().
      cast(this-object:bindingUser, System.ComponentModel.ISupportInitialize):BeginInit().
      this-object:SuspendLayout().
      /*  */
      /* buttonOk */
      /*  */
      this-object:buttonOk:Location = new System.Drawing.Point(12, 12).
      this-object:buttonOk:Name = "buttonOk".
      this-object:buttonOk:Size = new System.Drawing.Size(75, 23).
      this-object:buttonOk:TabIndex = 0.
      this-object:buttonOk:Text = "OK".
      this-object:buttonOk:UseCompatibleTextRendering = true.
      this-object:buttonOk:Click:Subscribe(this-object:okButton_Click).
      /*  */
      /* gridUser */
      /*  */
      this-object:gridUser:AllowUserToAddRows = false.
      this-object:gridUser:AllowUserToDeleteRows = false.
      define variable nestedvar0 as System.Windows.Forms.AnchorStyles no-undo.
      nestedvar0 = cast(Progress.Util.EnumHelper:Or(cast(Progress.Util.EnumHelper:Or(System.Windows.Forms.AnchorStyles:Top, System.Windows.Forms.AnchorStyles:Bottom), System.Windows.Forms.AnchorStyles), System.Windows.Forms.AnchorStyles:Left), System.Windows.Forms.AnchorStyles).
      this-object:gridUser:Anchor = cast(Progress.Util.EnumHelper:Or(nestedvar0, System.Windows.Forms.AnchorStyles:Right), System.Windows.Forms.AnchorStyles).
      this-object:gridUser:AutoGenerateColumns = false.
      this-object:gridUser:ColumnHeadersHeightSizeMode = System.Windows.Forms.DataGridViewColumnHeadersHeightSizeMode:AutoSize.
      @VisualDesigner.FormMember (NeedsInitialize="false", InitializeArray="true").
      define variable arrayvar0 as System.Windows.Forms.DataGridViewColumn extent 3 no-undo.
      arrayvar0[1] = this-object:idDataGridViewTextBoxColumn.
      arrayvar0[2] = this-object:nikNameDataGridViewTextBoxColumn.
      arrayvar0[3] = this-object:dbnumDataGridViewTextBoxColumn.
      this-object:gridUser:Columns:AddRange(arrayvar0).
      this-object:gridUser:DataSource = this-object:bindingUser.
      this-object:gridUser:Location = new System.Drawing.Point(13, 42).
      this-object:gridUser:Name = "gridUser".
      this-object:gridUser:ReadOnly = true.
      this-object:gridUser:Size = new System.Drawing.Size(673, 221).
      this-object:gridUser:TabIndex = 2.
      /*  */
      /* bindingUser */
      /*  */
      this-object:bindingUser:MaxDataGuess = 0.
      this-object:bindingUser:NoLOBs = false.
      this-object:bindingUser:Position = 0.
      @VisualDesigner.FormMember (NeedsInitialize="false", InitializeArray="true").
      define variable arrayvar1 as "Progress.Data.TableDesc[]" no-undo.
      arrayvar1 = new "Progress.Data.TableDesc[]"(0).
      tableDesc2:ChildTables = arrayvar1.
      @VisualDesigner.FormMember (NeedsInitialize="false", InitializeArray="true").
      define variable arrayvar2 as Progress.Data.ColumnPropDesc extent 3 no-undo.
      arrayvar2[1] = new Progress.Data.ColumnPropDesc("id", "id", Progress.Data.DataType:CHARACTER).
      arrayvar2[2] = new Progress.Data.ColumnPropDesc("db-num", "БД", Progress.Data.DataType:CHARACTER).
      arrayvar2[3] = new Progress.Data.ColumnPropDesc("NikName", "Псевданим", Progress.Data.DataType:CHARACTER).
      tableDesc2:Columns = arrayvar2.
      this-object:bindingUser:TableSchema = tableDesc2.
      /*  */
      /* idDataGridViewTextBoxColumn */
      /*  */
      this-object:idDataGridViewTextBoxColumn:DataPropertyName = "id".
      this-object:idDataGridViewTextBoxColumn:HeaderText = "id".
      this-object:idDataGridViewTextBoxColumn:MaxInputLength = 100.
      this-object:idDataGridViewTextBoxColumn:Name = "idDataGridViewTextBoxColumn".
      this-object:idDataGridViewTextBoxColumn:ReadOnly = true.
      /*  */
      /* nikNameDataGridViewTextBoxColumn */
      /*  */
      this-object:nikNameDataGridViewTextBoxColumn:AutoSizeMode = System.Windows.Forms.DataGridViewAutoSizeColumnMode:Fill.
      this-object:nikNameDataGridViewTextBoxColumn:DataPropertyName = "NikName".
      this-object:nikNameDataGridViewTextBoxColumn:HeaderText = "Псевданим".
      this-object:nikNameDataGridViewTextBoxColumn:Name = "nikNameDataGridViewTextBoxColumn".
      this-object:nikNameDataGridViewTextBoxColumn:ReadOnly = true.
      /*  */
      /* dbnumDataGridViewTextBoxColumn */
      /*  */
      this-object:dbnumDataGridViewTextBoxColumn:AutoSizeMode = System.Windows.Forms.DataGridViewAutoSizeColumnMode:AllCells.
      this-object:dbnumDataGridViewTextBoxColumn:DataPropertyName = "db-num".
      this-object:dbnumDataGridViewTextBoxColumn:HeaderText = "БД".
      this-object:dbnumDataGridViewTextBoxColumn:MaxInputLength = 850.
      this-object:dbnumDataGridViewTextBoxColumn:Name = "dbnumDataGridViewTextBoxColumn".
      this-object:dbnumDataGridViewTextBoxColumn:ReadOnly = true.
      this-object:dbnumDataGridViewTextBoxColumn:Width = 48.
      /*  */
      /* roleuser */
      /*  */
      this-object:AcceptButton = this-object:buttonOk.
      this-object:ClientSize = new System.Drawing.Size(698, 275).
      this-object:Controls:Add(this-object:gridUser).
      this-object:Controls:Add(this-object:buttonOk).
      this-object:FormBorderStyle = System.Windows.Forms.FormBorderStyle:FixedDialog.
      this-object:MaximizeBox = false.
      this-object:MinimizeBox = false.
      this-object:Name = "roleuser".
      this-object:ShowInTaskbar = false.
      this-object:StartPosition = System.Windows.Forms.FormStartPosition:CenterParent.
      this-object:Text = "Пользователи роли".
      cast(this-object:gridUser, System.ComponentModel.ISupportInitialize):EndInit().
      cast(this-object:bindingUser, System.ComponentModel.ISupportInitialize):EndInit().
      this-object:ResumeLayout(false).
      catch e as Progress.Lang.Error:
         undo, throw e.
      end catch.
   end method. 
 
   method public void ShowModalDialog(  ):
      
      wait-for this-object:ShowDialog().

   end method.
   define temp-table tt-user no-undo
      field id      as char
      field NikName as char
      field db-num  as char
      index nikName nikName.
      
   define variable qh as handle no-undo.
   
   method private void createUser ():
      empty temp-table tt-user.
      find first action-post no-lock where action-post.action-post-code = v-role-code no-error.
      for each action-post-user-login
        where action-post-user-login.db-num           = 0
          and action-post-user-login.action-head-code = 0
          and action-post-user-login.action-post-code = action-post.action-post-code
      no-lock:
         find first tt-user where tt-user.id eq action-post-user-login.user-id
         no-error.
         if not available tt-user
         then do:
            find first user-account where user-account.user-id eq action-post-user-login.user-id
            no-error.
            if available user-account
            then do:
               create tt-user.
               assign
                  tt-user.id      = action-post-user-login.user-id
                  tt-user.NikName = user-account.nik
                  
               .
               for each user-login where user-login.user-id eq user-account.user-id
                                     and user-login.status_ eq {&bef-user-status-normal}
               no-lock by user-login.db-num :
                  tt-user.db-num = tt-user.db-num + (if tt-user.db-num eq "" then "" else ",") + string(user-login.db-num).
               end.
            end.
         end.
      end.
      delete object qh no-error.
      create query qh. 
      qh:set-buffers(buffer tt-user:HANDLE).
      qh:query-prepare("FOR EACH tt-user by tt-user.nikname").
      qh:query-open ().
      bindingUser:handle = qh.
      bindingUser:RefreshAll().
      
    
   end.
 
end class.
