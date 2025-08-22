unit SalesManagement_u;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ExtCtrls, Vcl.StdCtrls, Vcl.ComCtrls,
  Vcl.Imaging.jpeg;

type
  TfrmSales = class(TForm)
    Panel1: TPanel;
    redOverview: TRichEdit;
    Label1: TLabel;
    cmbProductName: TComboBox;
    edtQuantity: TEdit;
    cmbProductID: TComboBox;
    Label2: TLabel;
    Label3: TLabel;
    Label4: TLabel;
    Label6: TLabel;
    btnAddItem: TButton;
    btnFinish: TButton;
    btnCreateNewOrder: TButton;
    edtCustomerName: TEdit;
    edtCustomerLastName: TEdit;
    Label5: TLabel;
    Image2: TImage;
    Bevel1: TBevel;
    Label9: TLabel;
    Bevel2: TBevel;
    Label10: TLabel;
    Label11: TLabel;
    Panel3: TPanel;
    Label12: TLabel;
    lblStatus: TLabel;
    btnLogOut: TButton;
    btnHelp: TButton;
    btnCancel: TButton;
    dtpDate: TDateTimePicker;
    btnUndo: TButton;
    Label14: TLabel;
    edtRunningTotal: TEdit;
    Label15: TLabel;
    lblPrice: TLabel;
    btnSalesOverView: TButton;
    btnProductManagement: TButton;
    Label13: TLabel;
    btnSupplierManagement: TButton;
    procedure btnLogOutClick(Sender: TObject);
    procedure btnCreateNewOrderClick(Sender: TObject);
    procedure btnUndoClick(Sender: TObject);
    procedure btnAddItemClick(Sender: TObject);
    procedure btnFinishClick(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure cmbProductIDChange(Sender: TObject);
    procedure btnCancelClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure btnHelpClick(Sender: TObject);
    procedure btnProductManagementClick(Sender: TObject);
    procedure btnSalesOverViewClick(Sender: TObject);
    procedure btnSupplierManagementClick(Sender: TObject);
    procedure cmbProductNameChange(Sender: TObject);
    procedure edtQuantityChange(Sender: TObject);
  private
    { Private declarations }
    procedure UpdateRunningTotal(rPrice : Real);
  public
    { Public declarations }
    function ExtractField(var sLine: String):String;

  end;

var
  frmSales: TfrmSales;

implementation
uses
 LogIn_u, dmConnection_u, ProductManagement_u, SalesOverview_u, Suppliers_u;
{$R *.dfm}

procedure TfrmSales.btnLogOutClick(Sender: TObject);
begin
frmSales.Hide;                            //return user to log in form
frmLogIn.Show;
end;

procedure TfrmSales.btnProductManagementClick(Sender: TObject);
begin
//restrict Access to staff
If frmlogIn.arrUserDetails[5] = 'Management' then
begin
frmProductManagement.Show;
frmSales.Hide;
end
else ShowMessage('You do not have authorised access to Product Management');     //infor user of denied access
end;

procedure TfrmSales.btnSalesOverViewClick(Sender: TObject);
begin
//restrict Access to staff
If frmlogIn.arrUserDetails[5] = 'Management' then
begin
frmSalesOverview.Show;
frmSales.Hide;
end
else ShowMessage('You do not have authorised access to Sales Management');
end;

procedure TfrmSales.btnSupplierManagementClick(Sender: TObject);
begin
//restrict Access to staff
If frmlogIn.arrUserDetails[5] = 'Management' then
  begin
  frmSales.Hide;
  frmSuppliers.Show;
  end
  else ShowMessage('You do not have authorised access to Product Management');
end;

procedure TfrmSales.btnUndoClick(Sender: TObject);
var
sLine, sProductId, sProductName, sQuantity, sUnitPrice, sCombinedPrice : String;
begin
//remove last transaction line saved in the RichEdit
if MessageDlg('Are you sure you want to remove the last item from the order?', mtConfirmation, [mbYes, mbCancel], 0) = mrYes then
  begin
  //extract price
  sLine := redOverview.Lines[redOverview.Lines.Count - 1];

    sProductID := ExtractField(sLine);
    sProductName := ExtractField(sLine);
    sQuantity := ExtractField(sLine);
    sUnitPrice := ExtractField(sLine);
    sCombinedPrice := ExtractField(sLine);
  //subtract from running total
     edtRunningTotal.Text := 'R' + FloatToStr(StrToFloat(StringReplace(edtRunningTotal.Text, 'R', '', [rfReplaceAll])) - StrToFloat(StringReplace(sCombinedPrice, 'R', '', [rfReplaceAll])));
  //delete line
    redOverview.Lines.Delete(redOverview.Lines.Count - 1);
  end;

end;

procedure TfrmSales.btnHelpClick(Sender: TObject);
begin
ShowMessage(frmProductManagement.GetHelpText('SalesManagement', 'Help.txt')); //use function to displau help text
end;

procedure TfrmSales.cmbProductIDChange(Sender: TObject);
var
iIndex : Integer;
begin
  // Get the index from the combobox
  iIndex := cmbProductID.ItemIndex;
  if iIndex <> -1 then
  begin
    // Sync other comboboxes
    cmbProductName.ItemIndex := iIndex;

    // Update price label
    with dmConnection do
    begin
    tblProducts.First;
      while not(tblProducts.Eof) do
        begin
          if Uppercase(tblProducts['ProductName']) = Uppercase(cmbProductName.Items[iIndex]) then
          begin
            lblPrice.Caption := 'R' + tblProducts.FieldByName('Price').AsString;
          end;
          tblProducts.Next;
        end;
     end;
  end;
end;


procedure TfrmSales.cmbProductNameChange(Sender: TObject);
var
iIndex : Integer;
begin
// Get the index from the combobox
  iIndex := cmbProductName.ItemIndex;
  if iIndex <> -1 then
  begin
    // Sync other comboboxes
    cmbProductID.ItemIndex := iIndex;

    // Update price label
    with dmConnection do
    begin
    tblProducts.First;
      while not tblProducts.Eof do
        begin
          if Uppercase(tblProducts['ProductName']) = Uppercase(cmbProductName.Items[iIndex]) then
          begin
            lblPrice.Caption := 'R' + tblProducts.FieldByName('Price').AsString;
          end;
          tblProducts.Next;
        end;
     end;
  end;
end;

procedure TfrmSales.edtQuantityChange(Sender: TObject);
var
iQuantity, iProductID : Integer;
begin
//warn user if theres not enough stock for transaction
if (edtQuantity.text <> '') then
begin
iProductID := StrToInt(cmbProductID.Items[cmbProductID.ItemIndex]);
iQuantity := StrToInt(edtQuantity.Text);
with dmConnection do
  begin
  tblProducts.First;
    while NOT(tblProducts.eof) do         //loop through products table to find selected product
    begin
      if tblProducts['ProductID'] = iProductID then
      begin
         if tblProducts['StockQuantity'] < iQuantity then
         begin
         MessageDlg('There is unsufficient stock for this quantity. There is only '+ IntToStr(tblProducts['StockQuantity']) + ' items left' , mtWarning, [mbOk], 0);
         edtQuantity.Text := IntToStr(tblProducts['StockQuantity']);
         exit;
         end;
      end;
      tblProducts.Next;
    end;
  end;
end;

end;

function TfrmSales.ExtractField(var sLine: String): String;        //function to extract text
var
    iTabPos: Integer;
begin
    iTabPos := Pos(#9, sLine);            //determines position of the tab
    if iTabPos > 0 then                              //if it exists
    begin
      Result := Copy(sLine, 1, iTabPos - 1);               //copy from the beginning to the tab position - 1
      Delete(sLine, 1, iTabPos);                          //delete the content
    end
    else
    begin
      Result := sLine;                                   //if no tab(i.e. at the end of the line) return string as is
      sLine := '';                                      //reset variable
    end;
end;


procedure TfrmSales.btnFinishClick(Sender: TObject);
var
iTransactionLine, i : Integer;
sLine, sProductID, sProductName, sQuantity, sUnitPrice, sCombinedPrice : String;
begin
//ensure no fields are empty
if (edtCustomerName.text <> '') AND (edtCustomerLastName.text <> '') then
  begin
  //write transaction to database
  if MessageDlg('Are you ready to proceed to transaction?', mtConfirmation, [mbYes, mbNo], 0) = mrYes then
    begin
      iTransactionLine := 0;

      dmConnection.tblTransactions.Open;

      for i := 2 to redOverview.Lines.Count - 1 do               //loop through RichEdit and extract transaction details
      begin
        sLine := redOverview.Lines[i];

        sProductID := ExtractField(sLine);
        sProductName := ExtractField(sLine);
        sQuantity := ExtractField(sLine);
        sUnitPrice := ExtractField(sLine);
        sCombinedPrice := ExtractField(sLine);
        with dmConnection do
        begin
          tblTransactions.Append;
          try
            if iTransactionLine = 0 then
            begin
              // For the first line I write the record without the TransactionID, then get the autogenerated RecordID to recrod afterwards
              tblTransactions.FieldByName('ProductSold').AsString := sProductName;
              tblTransactions.FieldByName('ProductID').AsInteger := StrToIntDef(sProductID, 0);
              tblTransactions.FieldByName('Quantity').AsInteger := StrToIntDef(sQuantity, 0);
              tblTransactions.FieldByName('SubPrice').AsFloat := StrToFloatDef(StringReplace(sCombinedPrice, 'R', '', [rfReplaceAll]), 0);
              tblTransactions.FieldByName('CustomerName').AsString := edtCustomerName.Text;
              tblTransactions.FieldByName('CustomerSurname').AsString := edtCustomerLastName.Text;
              tblTransactions.FieldByName('TransactionDate').AsDateTime := Date();
              tblTransactions.Post;


              // Retrieve the RecordID from the first record of the transaction
              tblTransactions.Refresh;
              tblTransactions.Last; // Move to last record (the one just appended)
              iTransactionLine := dmConnection.tblTransactions.FieldByName('RecordID').AsInteger;

              // Update the first record with its own TransactionID
              tblTransactions.Edit;
              tblTransactions.FieldByName('TransactionLine').AsInteger := iTransactionLine;
              tblTransactions.Post;

              //update the quantity of the product in the products table (reduce by quantity)

                   // Locate the product in tblProducts
                  if tblProducts.Locate('ProductID', sProductID, []) then
                    begin
                      tblProducts.Edit;
                      tblProducts['StockQuantity'] := tblProducts['StockQuantity'] - StrToInt(sQuantity);
                      tblProducts.Post;
                    end;
            end
            else
            begin
              // Subsequent lines: set TransactionID to link all lines to the same transaction
              tblTransactions.FieldByName('TransactionLine').AsInteger := iTransactionLine;
              tblTransactions.FieldByName('ProductSold').AsString := sProductName;
              tblTransactions.FieldByName('ProductID').AsInteger := StrToIntDef(sProductID, 0);
              tblTransactions.FieldByName('Quantity').AsInteger := StrToIntDef(sQuantity, 0);
              tblTransactions.FieldByName('SubPrice').AsFloat := StrToFloatDef(StringReplace(sCombinedPrice, 'R', '', [rfReplaceAll]), 0);
              tblTransactions.FieldByName('CustomerName').AsString := edtCustomerName.Text;
              tblTransactions.FieldByName('CustomerSurname').AsString := edtCustomerLastName.Text;
              tblTransactions.FieldByName('TransactionDate').AsDateTime := Date();
              tblTransactions.Post;

                //update the quantity of the product in the products table (reduce by quantity)

                // Locate the product in tblProducts
                if tblProducts.Locate('ProductID', sProductID, []) then
                  begin
                    tblProducts.Edit;
                    tblProducts['StockQuantity'] := tblProducts['StockQuantity'] - StrToInt(sQuantity);
                    tblProducts.Post;
                  end;
            end;
          except
            tblTransactions.Cancel;
            raise;
          end;
        end;

      end;
      redOverview.Lines.Clear;
      ShowMessage('Transaction saved successfully.');      //inform user of success

      //disable all fields for data security
      edtCustomerName.Enabled := False;
      edtRunningTotal.Enabled := False;
      edtCustomerLastName.Enabled := False;
      cmbProductID.Enabled := False;
      cmbProductName.Enabled := False;
      edtQuantity.Enabled := False;
      btnAddItem.Enabled := False;
      btnUndo.Enabled := False;
      btnCancel.Enabled := False;
      btnFinish.Enabled := False;

      //clear fields
      edtCustomerName.Clear;
      edtCustomerLastName.Clear;
      edtRunningTotal.Clear;
      lblPrice.Caption := '';
      cmbProductID.ItemIndex := -1;
      cmbProductName.ItemIndex := -1;
      edtQuantity.Clear;
      redOverview.Clear;
      redOverview.Paragraph.TabCount := 4;
      redOverview.Paragraph.Tab[0] :=  100;
      redOverview.Paragraph.Tab[1] :=  250;
      redOverview.Paragraph.Tab[2] :=  200;
      redOverview.Paragraph.Tab[3] :=  150;
      redOverview.SelAttributes.Style := [fsBold];
      redOverview.Lines.Add('Product ID' + #9 + 'Product Name' + #9 + 'Quantity' + #9 + 'Unit Price' + #9 + 'Combined Price');
      redOverview.SelAttributes.Style := [];
      redOverview.Lines.Add('');
      redOverview.Enabled := False;
    end;
  end
  else ShowMessage('Please Input Customer Details.');       //inform user of empty fields
end;


procedure TfrmSales.FormClose(Sender: TObject; var Action: TCloseAction);
begin
Application.Terminate;                   //terminate program if user closes this form
end;


procedure TfrmSales.FormShow(Sender: TObject);
begin
  //center form
frmSales.Left := Monitor.Left + (Monitor.Width - frmSales.Width) div 2;
frmSales.Top := Monitor.Top + (Monitor.Height - frmSales.Height) div 2;

  dmConnection.dbConnection.Connected := True;
  dmConnection.tblProducts.Open;
  dmConnection.tblSuppliers.Open;
  dmConnection.tblTransactions.Open;
//Populate comboboxes with appropriate data
cmbProductID.Items.Clear;
cmbProductName.Items.Clear;
with dmConnection do
  begin
  tblProducts.First;
    while NOT(tblProducts.EOF) do
    begin
    cmbProductID.Items.Add(tblProducts['ProductID']);
    cmbProductName.Items.Add(tblProducts['ProductName']);
    tblProducts.Next;
    end;
  end;
dtpDate.Date := Now();
//populate login status label
lblStatus.Caption := 'Logged in as: ' + frmLogIn.arrUserDetails[1] + ' ' + frmLogIn.arrUserDetails[2];

//disable all fields for data security
      edtCustomerName.Enabled := False;
      edtRunningTotal.Enabled := False;
      edtCustomerLastName.Enabled := False;
      cmbProductID.Enabled := False;
      cmbProductName.Enabled := False;
      edtQuantity.Enabled := False;
      btnAddItem.Enabled := False;
      btnUndo.Enabled := False;
      btnCancel.Enabled := False;
      btnFinish.Enabled := False;

//clear fields
      edtCustomerName.Clear;
      edtCustomerLastName.Clear;
      edtRunningTotal.Clear;
      lblPrice.Caption := '';
      cmbProductID.ItemIndex := -1;
      cmbProductName.ItemIndex := -1;
      edtQuantity.Clear;
      redOverview.Clear;
      redOverview.Paragraph.TabCount := 4;
      redOverview.Paragraph.Tab[0] :=  100;
      redOverview.Paragraph.Tab[1] :=  250;
      redOverview.Paragraph.Tab[2] :=  200;
      redOverview.Paragraph.Tab[3] :=  150;
      redOverview.SelAttributes.Style := [fsBold];
      redOverview.Lines.Add('Product ID' + #9 + 'Product Name' + #9 + 'Quantity' + #9 + 'Unit Price' + #9 + 'Combined Price');
      redOverview.SelAttributes.Style := [];
      redOverview.Lines.Add('');
      redOverview.Enabled := False;
end;


procedure TfrmSales.UpdateRunningTotal(rPrice: Real);
var
rCurrent, rTotal : Real;
begin
rCurrent := StrToFloat(StringReplace(edtRunningTotal.Text, 'R', '', [rfReplaceAll]));     //extracts and converts present value safely
rTotal := rCurrent +  rPrice  ;      //add product price values
edtRunningTotal.text := 'R' + FloatToStr(rTotal);      //format back and display in TEdit
end;

procedure TfrmSales.btnAddItemClick(Sender: TObject);
var
sProductName, sProductID, sQuantity : String;
rCombinedPrice, rUnitPrice : Real;
begin
//ensure all fields arent empty
if (edtQuantity.text <> '') AND (edtQuantity.text <> '0') AND (cmbProductID.ItemIndex <> -1) then
  begin
  //extract data from input fields
  sProductID := cmbProductID.Items[cmbProductId.ItemIndex];
  sProductName := cmbProductName.Items[cmbProductName.ItemIndex];
  sQuantity :=  edtQuantity.text;
  rUnitPrice := StrToFloat(StringReplace(lblPrice.Caption, 'R', '', [rfReplaceAll]));;
  rCombinedPrice := rUnitPrice * strToInt(sQuantity);

  //populate the RichEdit and Running Total with data
  UpdateRunningTotal(rCombinedPrice);
  redOverview.Lines.Add(sProductID + #9 + sProductName + #9 + sQuantity + #9 + lblPrice.Caption + #9 + ('R' + FloatToStr(rCombinedPrice))) ;
  end
  else ShowMessage('Please ensure the item and its quantity is selected before proceeding.');
end;

procedure TfrmSales.btnCancelClick(Sender: TObject);
begin
//confirm users actiosn and if confirmed clear all input fields
if MessageDlg('Are you sure you want to cancel this order?', mtWarning, [mbYes, mbNo], 0) = mrYes then
begin
//clear all fields
     edtCustomerName.Clear;
      edtCustomerLastName.Clear;
      edtRunningTotal.Clear;
      lblPrice.Caption := '';
      cmbProductID.ItemIndex := -1;
      cmbProductName.ItemIndex := -1;
      edtQuantity.Clear;
      redOverview.Clear;
      redOverview.Paragraph.TabCount := 4;
      redOverview.Paragraph.Tab[0] :=  100;
      redOverview.Paragraph.Tab[1] :=  250;
      redOverview.Paragraph.Tab[2] :=  200;
      redOverview.Paragraph.Tab[3] :=  150;
      redOverview.SelAttributes.Style := [fsBold];
      redOverview.Lines.Add('Product ID' + #9 + 'Product Name' + #9 + 'Quantity' + #9 + 'Unit Price' + #9 + 'Combined Price');
      redOverview.SelAttributes.Style := [];
      redOverview.Lines.Add('');
      redOverview.Enabled := False;

//disable all fields for data security
      edtCustomerName.Enabled := False;
      edtRunningTotal.Enabled := False;
      edtCustomerLastName.Enabled := False;
      cmbProductID.Enabled := False;
      cmbProductName.Enabled := False;
      edtQuantity.Enabled := False;
      btnAddItem.Enabled := False;
      btnUndo.Enabled := False;
      btnCancel.Enabled := False;
      btnFinish.Enabled := False;
end;
end;

procedure TfrmSales.btnCreateNewOrderClick(Sender: TObject);
begin
//clear all fields
      edtCustomerName.Clear;
      edtCustomerLastName.Clear;
      edtRunningTotal.text := '0';

      cmbProductID.ItemIndex := -1;
      cmbProductName.ItemIndex := -1;
      edtQuantity.Clear;
      redOverview.Clear;
      redOverview.Paragraph.TabCount := 4;
      redOverview.Paragraph.Tab[0] :=  100;
      redOverview.Paragraph.Tab[1] :=  250;
      redOverview.Paragraph.Tab[2] :=  200;
      redOverview.Paragraph.Tab[3] :=  150;
      redOverview.SelAttributes.Style := [fsBold];
      redOverview.Lines.Add('Product ID' + #9 + 'Product Name' + #9 + 'Quantity' + #9 + 'Unit Price' + #9 + 'Combined Price');
      redOverview.SelAttributes.Style := [];
      redOverview.Lines.Add('');

//enable all fields again for recording to begin
      edtCustomerName.Enabled := True;
      edtCustomerLastName.Enabled := True;
      cmbProductID.Enabled := True;
      cmbProductName.Enabled := True;
      edtQuantity.Enabled := True;
      btnAddItem.Enabled := True;
      btnUndo.Enabled := True;
      btnCancel.Enabled := True;
      btnFinish.Enabled := True;
      redOverview.Enabled := True;
      edtRunningTotal.Enabled := True;

//set focus on first input field
      edtCustomerName.SetFocus;

end;

end.
