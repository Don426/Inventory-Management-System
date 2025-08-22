unit ProductManagement_u;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Data.DB, Vcl.Grids, Vcl.DBGrids,
  Vcl.StdCtrls, Vcl.Samples.Spin, Vcl.ExtCtrls, Vcl.ComCtrls, Vcl.Imaging.jpeg, SalesManagement_u,
  Vcl.Menus;

type
  TfrmProductManagement = class(TForm)
    dbgProducts: TDBGrid;
    btnNewProduct: TButton;
    btnDelete: TButton;
    btnHelp: TButton;
    Label1: TLabel;
    Label2: TLabel;
    Label3: TLabel;
    Label4: TLabel;
    Label5: TLabel;
    edtID: TEdit;
    edtName: TEdit;
    edtPrice: TEdit;
    sedStock: TSpinEdit;
    cmbCategory: TComboBox;
    redLowStock: TRichEdit;
    Label7: TLabel;
    pclProducts: TPageControl;
    btnSave: TButton;
    tbsProductDetails: TTabSheet;
    tbsSearchAndFilter: TTabSheet;
    cmbCategorySearch: TComboBox;
    Label8: TLabel;
    Label9: TLabel;
    Label10: TLabel;
    Image2: TImage;
    Panel1: TPanel;
    btnPrevious: TButton;
    btnNext: TButton;
    btnFirst: TButton;
    btnLast: TButton;
    Panel2: TPanel;
    cmbSupplierSearch: TComboBox;
    edtIDSearch: TEdit;
    Panel3: TPanel;
    Label11: TLabel;
    btnLogOut: TButton;
    btnShowAll: TButton;
    edtNameSearch: TEdit;
    Label13: TLabel;
    btnNameSearch: TButton;
    btnIDSearch: TButton;
    lblStatus: TLabel;
    btnSupplierManagement: TButton;
    btnSalesOverview: TButton;
    Label14: TLabel;
    Label15: TLabel;
    cmbSuppliers: TComboBox;
    lblSaved: TLabel;
    tmrFade: TTimer;
    btnSales: TButton;
    procedure btnPreviousClick(Sender: TObject);
    procedure btnNextClick(Sender: TObject);
    procedure btnFirstClick(Sender: TObject);
    procedure btnLastClick(Sender: TObject);
    procedure btnDeleteClick(Sender: TObject);
    procedure btnLogOutClick(Sender: TObject);
    procedure btnSupplierManagementClick(Sender: TObject);
    procedure btnSalesOverviewClick(Sender: TObject);
    procedure dbgProductsCellClick(Column: TColumn);
    procedure FormShow(Sender: TObject);
    procedure btnNewProductClick(Sender: TObject);
    procedure btnSaveClick(Sender: TObject);
    procedure btnIDSearchClick(Sender: TObject);
    procedure btnNameSearchClick(Sender: TObject);
    procedure cmbCategorySearchChange(Sender: TObject);
    procedure cmbSupplierSearchChange(Sender: TObject);
    procedure btnShowAllClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure btnHelpClick(Sender: TObject);
    procedure tmrFadeTimer(Sender: TObject);
    procedure Button5Click(Sender: TObject);
    procedure pclProductsChange(Sender: TObject);
    procedure btnSalesClick(Sender: TObject);
  private
    { Private declarations }
    byFadeAlpha: Byte;
    bFadingOut: Boolean;
    procedure ShowStatusMessage(sMsg: String);

  public
    { Public declarations }
    function GetHelpText(sSectionName, sFileName: String): String;
    procedure btnCancelClick(Sender: TObject);
  end;

var
  frmProductManagement: TfrmProductManagement;
  bNewProductInProgress : Boolean;
  btnCancel : TButton;

implementation
Uses
dmConnection_u, LogIn_u, SalesOverview_u, Suppliers_u, clsProduct;

{$R *.dfm}

procedure TfrmProductManagement.btnFirstClick(Sender: TObject);
begin
dmConnection.tblProducts.First;                  //navigate to firts record
end;

procedure TfrmProductManagement.btnLastClick(Sender: TObject);
begin
dmConnection.tblProducts.Last;                   //navigate to last record
end;

procedure TfrmProductManagement.btnLogOutClick(Sender: TObject);
begin
frmProductManagement.Hide;                        //navigate to log in form
frmLogIn.Show;
end;

procedure TfrmProductManagement.btnNextClick(Sender: TObject);
begin
dmConnection.tblProducts.Next;                    //navigate to next record
end;

procedure TfrmProductManagement.btnPreviousClick(Sender: TObject);
begin
dmConnection.tblProducts.Prior;                    //navigate to previous record
end;

procedure TfrmProductManagement.btnSalesClick(Sender: TObject);
begin
//restrict Access to staff
If frmlogIn.arrUserDetails[5] = 'Management' then
begin
frmProductManagement.Hide;                     //if user has management user role in global array give access to Sales
frmSales.Show;
end
else ShowMessage('You do not have authorised access to Sales Management');
end;

procedure TfrmProductManagement.btnSalesOverviewClick(Sender: TObject);
begin
//restrict Access to staff
If frmlogIn.arrUserDetails[5] = 'Management' then
begin
frmProductManagement.Hide;                    //if user has management user role in global array give access to Sales Overview
frmSalesOverview.Show;
end
else ShowMessage('You do not have authorised access to Product Management');
end;

procedure TfrmProductManagement.btnHelpClick(Sender: TObject);
begin
ShowMessage(GetHelpText('ProductManagement', 'Help.txt')); //use function to displau help text
end;

procedure TfrmProductManagement.Button5Click(Sender: TObject);
begin
ShowStatusMessage('Data saved successfully!');
end;

procedure TfrmProductManagement.btnShowAllClick(Sender: TObject);
begin
dmConnection.qSearches.Close;                                  //Return datasource of TDBGrid to Tables dsc
dmConnection.qSearches.SQL.Clear;
dbgProducts.Datasource := dmConnection.dscProducts;
end;

procedure TfrmProductManagement.btnNameSearchClick(Sender: TObject);
begin
dbgProducts.Datasource := dmConnection.dscQSearch;              //change TDBGrids datasource to Query dsc
dmConnection.qSearches.Close;
dmConnection.qSearches.SQL.Clear;
//Select all products that have the same name as search
dmConnection.qSearches.SQL.Text := 'SELECT * FROM tblProducts WHERE ProductName = '+ QuotedStr(edtNameSearch.Text);
dmConnection.qSearches.Open;

if dmConnection.qSearches.IsEmpty then               //inform user if no matches were found
ShowMessage('No matching products found.');

end;

procedure TfrmProductManagement.btnIDSearchClick(Sender: TObject);
var
iProductID : Integer;
begin
if not TryStrToInt(edtIDSearch.Text, iProductID) then
  begin
    ShowMessage('Please enter a valid numeric Product ID');        //validates user input
    Exit;
  end;

dbgProducts.Datasource := dmConnection.dscQSearch;                  //change TDBGrids datasource to Query dsc
dmConnection.qSearches.Close;
dmConnection.qSearches.SQL.Clear;
//Select all products that have same ID as search
dmConnection.qSearches.SQL.Text := 'SELECT * FROM tblProducts WHERE ProductID = ' + IntToStr(iProductID);
dmConnection.qSearches.Open;

if dmConnection.qSearches.IsEmpty then
  begin
  ShowMessage('No matching products found.');        //inform user if no results were found
  end
else
    begin
    Showmessage('Matches found: '+ IntToStr(dmConnection.qSearches.RecordCount));   //inform user of no. of matches found
    end;
end;

procedure TfrmProductManagement.btnNewProductClick(Sender: TObject);
begin
//create Cancel Button
            btnSave.Width :=  250;                //adjust Save Button width to accomodate for btnCancel
            btnCancel := TButton.Create(Self);
            btnCancel.Parent := Self;
            btnCancel.Caption := 'Cancel';
            btnCancel.Left := 282;
            btnCancel.Top := 478;
            btnCancel.Width := 250;
            btnCancel.Height := 25;
            btnCancel.OnClick := btnCancelClick;

//inform user of next step
ShowMessage('Fill in the details of the new product in the input fields below.');
bNewProductInProgress := True;
edtName.SetFocus;
end;

procedure TfrmProductManagement.btnCancelClick(Sender: TObject);
begin
//reset input fields and flag variable
bNewProductInProgress := False;
end;

procedure TfrmProductManagement.btnDeleteClick(Sender: TObject);
begin
//confirm user actions and delete record if confirmed
if MessageDlg('Are you sure you want to delete this record?', mtConfirmation, [mbYes, mbCancel], 0) = mrYes then
 begin
   dmConnection.tblProducts.Delete;
 end;
end;

procedure TfrmProductManagement.btnSaveClick(Sender: TObject);
var
iSupplierID : Integer;
bFound : Boolean;
objProduct : TProduct;
begin
//ensure all fields have values before proceeding
if (edtPrice.text <> '') AND (edtName.text <> '') AND (cmbCategory.ItemIndex <> -1) AND (cmbSuppliers.ItemIndex <> -1)then
  begin
  with dmConnection do
    begin
    if bNewProductInProgress = FALSE then         //tests if user is just changing information or recording a new product
      begin                                    //If only changing info then
      //save data to database

      //Retrieve the SupplierID to write to the product Record from the selected Supplier in the comboBox

      tblSuppliers.First; //go to first record
      //initialise variables
      bFound := False;
      iSupplierID := 0  ;
      while NOT(tblSuppliers.EOF) AND NOT(bFound) do        //loop through table until end or flag is triggered
        begin
          //if Supplier matches selected supplier extract SupplierID and flag
          if tblSuppliers['SupplierName'] = cmbSuppliers.Items[cmbSuppliers.ItemIndex] then
          begin
          iSupplierID := tblSuppliers['SupplierID'];
          bFound := TRUE;
          end;
          tblSuppliers.Next;
        end;

      //create dynamic object
      objProduct := TProduct.Create(edtName.text, cmbCategory.Items[cmbCategory.ItemIndex], dmConnection.tblProducts['ProductID'], sedStock.Value, iSupplierID, StrToFloat(edtPrice.text));
      //write to database
      objProduct.UpdateExistingProduct;
      objProduct.Free;
      end
      ELSE                                        //if the user is adding a new product a new record needs to be appended
        begin
             //initialise variable
              bFound := False;
              iSupplierID := 0  ;
             //find the supplierID of the selected supplier and record it in the product record
             tblSuppliers.First;
                while NOT(tblSuppliers.EOF) AND NOT(bFound) do
                  begin
                    if tblSuppliers['SupplierName'] = cmbSuppliers.Items[cmbSuppliers.ItemIndex] then
                    begin
                    iSupplierID := tblSuppliers['SupplierID'];
                    bFound := TRUE;
                    end ;
                    tblSuppliers.Next;
                  end;
                //Create object
              objProduct := TProduct.Create(edtName.text, cmbCategory.Items[cmbCategory.ItemIndex], dmConnection.tblProducts['ProductID'], sedStock.Value, iSupplierID, StrToFloat(edtPrice.text));
                //Append to database
                objProduct.WriteAsNewProduct;
                ShowMessage(edtName.text + ' has been added as a new product'); //inform user
                //remove the Cancel Button
                FreeAndNil(btnCancel);
                //reset variable and object
                bNewProductInProgress := False;
                objProduct.Free;
        end;
    end;
    ShowStatusMessage('Data saved successfully!');    //inform user of result using user defined animation
  end
  else
  ShowMessage('Please complete all product details fields.');      //warn usre of incomplete fields
  //reset button size
  btnSave.Width := 512;
end;

procedure TfrmProductManagement.btnSupplierManagementClick(Sender: TObject);
begin
//restrict Access to staff
If frmlogIn.arrUserDetails[5] = 'Management' then
begin
frmProductManagement.Hide;
frmSuppliers.Show;
end
else ShowMessage('You do not have authorised access to Product Management');   //inform user if access is denied
end;

procedure TfrmProductManagement.cmbCategorySearchChange(Sender: TObject);
begin
dbgProducts.Datasource := dmConnection.dscQSearch;              //set TDBGrids datasource to Query dsc
dmConnection.qSearches.Close;
//Select all records from products table which have same category as the search
dmConnection.qSearches.SQL.Text := 'SELECT * FROM tblProducts WHERE Category = '+ QuotedStr(cmbCategorySearch.Items[cmbCategorySearch.ItemIndex]);
dmConnection.qSearches.Open;

//inform user of outcomes
if dmConnection.qSearches.IsEmpty then
ShowMessage('No matching products found.')
else
Showmessage('Matchehs found: '+ IntToStr(dmConnection.qSearches.RecordCount));
end;

procedure TfrmProductManagement.cmbSupplierSearchChange(Sender: TObject);
var
sSupplier : String;
iSupplierID : Integer;
begin
iSupplierID := 0;      //initialise

with dmConnection do
  begin
  //extract selected supplier
  sSupplier:= cmbSupplierSearch.Items[cmbSupplierSearch.ItemIndex];
  tblSuppliers.First;
  while NOT(tblSuppliers.EOF) do          //loop through suppliers table to extract supplierID of selected supplier
    begin
    if Uppercase(tblSuppliers['SupplierName']) = Uppercase(sSupplier) then
      iSupplierID := tblSuppliers['SupplierID'];              //extract SupplierID of Suppliers products searched for

      tblSuppliers.Next;
    end;

  //set datasource of TDBGrid to Query dsc
  dbgProducts.Datasource := dmConnection.dscQSearch;
  qSearches.Close;
  //select products from searched supplier (search by supplier ID)
  qSearches.SQL.Text := 'SELECT * FROM tblProducts WHERE SupplierID = '+ IntToStr(iSupplierID);
  qSearches.Open;

  //inform user of outcomes
  if dmConnection.qSearches.IsEmpty then
    begin
    ShowMessage('No matching products found.')
    end
  else
    begin
    Showmessage('Matches found: '+ IntToStr(dmConnection.qSearches.RecordCount));
    end;
  end;
end;

procedure TfrmProductManagement.dbgProductsCellClick(Column: TColumn);
var
bFound : Boolean;
iSupplierID : Integer;
sSupplierName : String;
begin
dbgProducts.Datasource := dmConnection.dscProducts;               //return TDBGrids datasource to Products table datasource
tbsProductDetails.SetFocus;
    with dmConnection do                                          //populate input fieldswith record data
    begin
    edtID.text := tblProducts['ProductID'];
    edtName.text := tblproducts['ProductName'];
    cmbCategory.ItemIndex := cmbCategory.Items.IndexOf(tblProducts['Category']);

    //find the correct supplier based on the supplier ID in the record and display it in the combobox
    iSupplierID :=  tblProducts['SupplierID'];
    bFound := False;
    //loop through suppliers table to find supplier NAME corresponding to its ID in record
    tblSuppliers.First;
    repeat
      begin
        if tblSuppliers['SupplierID'] = iSupplierID then
        begin
        sSupplierName := tblSuppliers['SupplierName'];
        bFound := TRUE;
        end
        else tblSuppliers.Next;
      end;
      until tblSuppliers.EOF OR bFound;

    cmbSuppliers.ItemIndex := cmbSuppliers.Items.IndexOf(sSupplierName);

    //populate the rest of the input fields
    sedStock.Value := tblProducts['StockQuantity'];
    edtPrice.text := FloatToStr(tblProducts['Price']);
    end;

end;

procedure TfrmProductManagement.FormClose(Sender: TObject;
  var Action: TCloseAction);
begin
Application.Terminate;          //Terminate program if user closes this form
end;

procedure TfrmProductManagement.FormShow(Sender: TObject);
var
sLine : String;
begin
  //center form
frmProductManagement.Left := Monitor.Left + (Monitor.Width - frmProductManagement.Width) div 2;
frmProductManagement.Top := Monitor.Top + (Monitor.Height - frmProductManagement.Height) div 2;

dmConnection.dbConnection.Connected := True;          //open tables
dmConnection.tblProducts.Open;
dmConnection.tblSuppliers.Open;
//set datasource
dbgProducts.Datasource := dmConnection.dscProducts;

//populate Log In Status Label
lblStatus.Caption := 'Logged in as: ' + frmLogIn.arrUserDetails[1] + ' ' + frmLogIn.arrUserDetails[2];
redLowStock.clear;
//set tabs
redLowStock.Paragraph.TabCount := 2;
redLowStock.Paragraph.Tab[0] := 70;
redLowStock.Paragraph.Tab[1] := 220;
//Add headings
redLowStock.SelAttributes.Style := [fsBold];
redLowStock.Lines.Add('Product ID' + #9 + 'Product Name' + #9 + 'Stock') ;
redLowStock.SelAttributes.Style := [];
redLowStock.Lines.Add('');

//extract products that are low on stock
with dmConnection do
  begin
    tblProducts.First;
    while NOT(tblProducts.EOF) do
    begin
      if tblProducts['StockQuantity'] < 5 then
      begin
        sLine := IntToStr(tblProducts['ProductID']) + #9 + tblProducts['ProductName'] + #9 + IntToStr(tblProducts['StockQuantity']);
        redLowStock.Lines.Add(sLine);
      end;
      tblProducts.Next;
    end;


    if not tblSuppliers.Active then         //ensures table is open
    tblSuppliers.Open;
    cmbSupplierSearch.Clear;
    cmbSuppliers.Clear;
    cmbSupplierSearch.Text := 'Select a Supplier';
    cmbSuppliers.Text := 'Select a Supplier';

    //populate Suppliers ComboBox
    tblSuppliers.First;
    while NOT(tblSuppliers.EOF) do
    begin
       cmbSupplierSearch.Items.Add(tblSuppliers['SupplierName']);
       cmbSuppliers.Items.Add(tblSuppliers['SupplierName']);
       tblSuppliers.Next;
    end;
       cmbSupplierSearch.Repaint;
       cmbSuppliers.Repaint;

  end;

  //clear all the input fields
  cmbCategory.ItemIndex := -1;
  cmbSupplierSearch.ItemIndex := -1;
  cmbSuppliers.ItemIndex := -1;
  edtIDSearch.clear;
  edtNameSearch.Clear;
  edtID.Clear;
  edtPrice.Clear;
  edtName.Clear;
  sedStock.Value := 0;
  cmbCategorySearch.ItemIndex := -1;

  //set the right page control to active
  pclProducts.ActivePage := tbsProductDetails ;

  //format button layout depending on mode (determined by global variable)
  if bNewProductInProgress = False then
  btnSave.Width :=  512;


end;

function TfrmProductManagement.GetHelpText(sSectionName, sFileName: String): String;     //function to extract help text for program
  var
  sLine, sHeader :  String;
  bInSection : Boolean;
  tfHelp : TextFile;
begin
  sHeader := '[' + sSectionName + ']';           //determine heading to look for
  bInSection := False;

  AssignFile(tfHelp, 'Help.txt');                      //assign and reset the file
  Reset(tfHelp);

  While NOT(EOF(tfHelp)) do
  begin                                                     //loop through textfile and extract all help text into Result
    ReadLn(tfHelp, sLine);

    If sLine = sHeader then                                       //once found, set found variable to true
    begin
      bInSection := True;
      Continue;    //this will skip the header line
    end;

    If bInSection then                                             //if found variable is true we are in the right section and will read lines
    begin
      if (Length(sLine) > 0) AND (sLine[1] = '[') then               //if there is a line and it starts with a section break, we have reached the end of the help text
        Break
      else
        Result := Result + sLine + #13#10;              //if still reading then add the read line to existing lines with a line break
    end;
  end;

  CloseFile(tfHelp);
end;

procedure TfrmProductManagement.pclProductsChange(Sender: TObject);
begin
dbgProducts.Datasource := dmConnection.dscProducts;             //reset TDBGrid datasource to Products table datasource
end;

procedure TfrmProductManagement.ShowStatusMessage(sMsg: String);  //user defined animation
begin
  lblSaved.Caption := sMsg;
  lblSaved.Visible := True;
  byFadeAlpha := 0;            // Start fully transparent
  bFadingOut := False;
  tmrFade.Enabled := True;   // Start animation
end;

procedure TfrmProductManagement.tmrFadeTimer(Sender: TObject);
var
clColor : TColor;
begin
clColor := lblSaved.Font.Color;

  if not bFadingOut then          //if flagging variable is false
  begin
    if byFadeAlpha < 255 then
      Inc(byFadeAlpha, 15) // Fade in
    else
      bFadingOut := True; // Start fade out after fully visible
  end
  else
  begin
    if byFadeAlpha > 0 then
      Dec(byFadeAlpha, 15) // Fade out
    else
    begin
      tmrFade.Enabled := False;
      lblSaved.Visible := False;
    end;
  end;

  lblSaved.Font.Color := (clColor and $00FFFFFF) or (byFadeAlpha shl 24);   //sets colour of label
end;

end.
