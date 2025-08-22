unit Suppliers_u;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Data.DB, Vcl.StdCtrls, Vcl.ComCtrls,
  Vcl.Grids, Vcl.DBGrids, Vcl.ExtCtrls, Vcl.Imaging.jpeg, dmConnection_u,
  Vcl.WinXCtrls;

type
  TfrmSuppliers = class(TForm)
    pnlSupplierDetails: TPanel;
    dbgSuppliers: TDBGrid;
    redProducts: TRichEdit;
    Produc: TLabel;
    edtName: TEdit;
    edtID: TEdit;
    edtEmail: TEdit;
    edtContact: TEdit;
    btnDeleteSupplier: TButton;
    btnSave: TButton;
    btnAddProduct: TButton;
    Image2: TImage;
    Panel3: TPanel;
    Label11: TLabel;
    btnLogOut: TButton;
    btnHelp: TButton;
    Panel2: TPanel;
    btnPrevious: TButton;
    btnNext: TButton;
    btnFirst: TButton;
    btnLast: TButton;
    Label1: TLabel;
    lblStatus: TLabel;
    btnProductManagement: TButton;
    btnSalesOverview: TButton;
    Label2: TLabel;
    btnNewSupplier: TButton;
    Label4: TLabel;
    pnlAddExistingProduct: TPanel;
    Label5: TLabel;
    lblSupplierName: TLabel;
    sbProduct: TSearchBox;
    lbxSearchResults: TListBox;
    btnCancel: TButton;
    Label3: TLabel;
    btnSales: TButton;
    procedure btnSalesOverviewClick(Sender: TObject);
    procedure btnProductManagementClick(Sender: TObject);
    procedure btnLogOutClick(Sender: TObject);
    procedure btnPreviousClick(Sender: TObject);
    procedure btnNextClick(Sender: TObject);
    procedure btnFirstClick(Sender: TObject);
    procedure btnLastClick(Sender: TObject);
    procedure dbgSuppliersCellClick(Column: TColumn);
    procedure FormShow(Sender: TObject);
    procedure btnSaveClick(Sender: TObject);
    procedure btnDeleteSupplierClick(Sender: TObject);
    procedure btnNewSupplierClick(Sender: TObject);
    procedure btnAddProductClick(Sender: TObject);
    procedure sbProductChange(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure lbxSearchResultsClick(Sender: TObject);
    procedure btnCancelClick(Sender: TObject);
    procedure btnHelpClick(Sender: TObject);
    procedure btnSalesClick(Sender: TObject);
    procedure sbProductClick(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
    bNewSupplierInProgress : Boolean;
    bNewSupplierProductInProgress : Boolean;
  end;

var
  frmSuppliers: TfrmSuppliers;
  iAddProductSupplierID : Integer;


implementation
uses
SalesOverview_u, ProductManagement_u, LogIn_u, SalesManagement_u;

{$R *.dfm}

procedure TfrmSuppliers.btnFirstClick(Sender: TObject);
begin
dmConnection.tblSuppliers.First;                 //navigate to first record
end;

procedure TfrmSuppliers.btnLastClick(Sender: TObject);
begin
dmConnection.tblSuppliers.Last;                 //navigate to last record
end;

procedure TfrmSuppliers.btnLogOutClick(Sender: TObject);
begin
frmSuppliers.Hide;                             //navigate back to log in form
frmLogIn.Show;
end;

procedure TfrmSuppliers.btnNewSupplierClick(Sender: TObject);
begin
//Confirm
if MessageDlg('Do you want to record a new supplier', mtConfirmation, [mbYes, mbNo],  0) = mrYes then
begin
//clear all inputs and RichEdit output
edtID.Clear;
edtName.Clear;
edtEmail.Clear;
edtContact.Clear;
redProducts.Clear;
redProducts.SelAttributes.Style := [fsBold];
redProducts.Lines.Add('Product ID' + #9 + 'Product Name') ;
redProducts.SelAttributes.Style := [];

//set flag variable to true
bNewSupplierInProgress := True;
//Inform User
ShowMessage('Input the new suppliers details in the input fields below.');
//setfocus
edtName.SetFocus;
end;


end;

procedure TfrmSuppliers.btnNextClick(Sender: TObject);
begin
dmConnection.tblSuppliers.Next;         //navigate to next record
end;

procedure TfrmSuppliers.btnPreviousClick(Sender: TObject);
begin
dmConnection.tblSuppliers.Prior;          //navigate to previous record
end;

procedure TfrmSuppliers.btnSalesClick(Sender: TObject);
begin
//restrict Access to staff
If frmlogIn.arrUserDetails[5] = 'Management' then
begin
frmSuppliers.Hide;
frmSales.Show;
end
else ShowMessage('You do not have authorised access to Sales Management');      //inform user if their access is denied
end;

procedure TfrmSuppliers.btnSaveClick(Sender: TObject);
begin
  with dmConnection do
    begin
    if bNewSupplierInProgress = False then
      begin
      //write input data into database
        tblSuppliers.Edit;
        tblSUppliers['SupplierName'] := Trim(edtName.text);          //trim inputs and edit write to suppliers table
        tblSuppliers['Email'] := Trim(edtEmail.text);
        tblSuppliers['ContactNumber'] := Trim(edtContact.text);
        tblSuppliers.Post;
        ShowMessage('Changes Saved!');
      end
        else
        begin
          tblSuppliers.Append;
          tblSUppliers['SupplierName'] := Trim(edtName.text);              //trim inputs and append to suppliers table
          tblSuppliers['Email'] := Trim(edtEmail.text);
          tblSuppliers['ContactNumber'] := Trim(edtContact.text);
          tblSuppliers.Post;
          bNewSupplierInProgress := False;
          ShowMessage('New Supplier Added!');
        end
    end;

end;


procedure TfrmSuppliers.btnCancelClick(Sender: TObject);
begin
pnlAddExistingProduct.Hide;                     //hide search panel and go back to normal view
pnlSupplierDetails.Show;
iAddProductSupplierID := 0;                     //reset variable
end;

procedure TfrmSuppliers.btnDeleteSupplierClick(Sender: TObject);
var
sSelected, sString : String;
iSupplierID : Integer;
bFlag : Boolean;
begin
  //confirm users choice, delete child records and then delete parent record
  sSelected := dmConnection.tblSuppliers['SupplierName'];
  sString := 'Are you sure you want to delete the supplier: '+ sSelected +' and all of their corresponding products' ;
  //if user confirms:
  if MessageDlg(sString, mtConfirmation, [mbYes, mbCancel], 0) = mrYes then
  begin
   with dmConnection do
   begin
     iSupplierID := tblSuppliers['SupplierID'];   //save supplierID to be deleted
     tblProducts.First;
     While NOT(tblProducts.EOF) AND bFlag do          //loop through products table and delete child products of supplier
     begin
       if tblProducts['SupplierID'] = iSupplierID then
       begin
         tblProducts.Delete;
       end;
       tblProducts.Next
     end;
     //once all children are deleted, delete parent supplier
     tblSuppliers.Delete;
     tblSuppliers.First;
     //clear fields of old data
     redProducts.Clear;
     redProducts.SelAttributes.Style := [fsBold];
     redProducts.Lines.Add('Product ID' + #9 + 'Product Name') ;
     redProducts.SelAttributes.Style := [];
     //clear all input fields
      edtID.Clear;
      edtName.Clear;
      edtEmail.Clear;
      edtContact.Clear;
     ShowMessage('Supplier and corresponsing products deleted.');      //inform user of result/success
   end;
  end;
end;

procedure TfrmSuppliers.btnAddProductClick(Sender: TObject);
var
iResponse : Integer;
begin
//determine if new product is existing or new
//if new, take user to product management form and input through input fields
//if existing

iResponse := MessageDlg('Is the product to be added an existing product?', mtConfirmation, [mbYes, mbNo, mbCancel], 0);
If iResponse = mrYes then
begin
  //retrieve product from product table and user selection
pnlAddExistingProduct.Left:= 8 ;
pnlAddExistingProduct.Top := 307 ;
lbxSearchResults.Clear;
sbProduct.text := 'Search';
pnlAddExistingProduct.Show;
iAddProductSupplierID := dmConnection.tblSuppliers['SupplierID'];         //records suppliers ID to global variable for use in another event handler
lblSupplierName.Caption := dmConnection.tblSuppliers['SupplierName'];
end
else if iResponse = mrNo then
     begin
       //start process for creating a new product
       frmSuppliers.Hide;
       frmProductManagement.Show;
       ShowMessage('Please add the new product to the system');
       frmProductManagement.btnNewProduct.Click; //activate procedure for adding a new product
     end;

end;

procedure TfrmSuppliers.btnHelpClick(Sender: TObject);
begin
ShowMessage(frmProductManagement.GetHelpText('Suppliers', 'Help.txt')); //use function to displau help text
end;

procedure TfrmSuppliers.btnSalesOverviewClick(Sender: TObject);
begin
//Sales overview
frmSuppliers.Hide;
frmSalesOverview.Show;
end;

procedure TfrmSuppliers.btnProductManagementClick(Sender: TObject);
begin
//product management
frmSuppliers.Hide;
frmProductManagement.Show;
end;

procedure TfrmSuppliers.dbgSuppliersCellClick(Column: TColumn);
begin
//prepare RichEdit
    redproducts.lines.clear;
    redProducts.paragraph.tabcount := 2;
    redProducts.paragraph.tab[0] := 100;
    redProducts.paragraph.tab[1] := 100;
    redProducts.SelAttributes.Style := [fsBold];
    redProducts.Lines.Add('Product ID' + #9 + 'Product Name') ;
    redProducts.SelAttributes.Style := [];
    redProducts.Lines.Add('');

  with dmConnection do
  begin
     //populate input components with record data
  edtID.text := IntToStr(tblSuppliers['SupplierID']);
  edtName.text := tblSuppliers['SupplierName'];
  edtEmail.text:= tblSuppliers['Email'];
  edtContact.text := tblSuppliers['ContactNumber'];

  //loop through Products table, extract products with matching supplier ID into RichEdit
               //prepare the output RichEdit

  tblProducts.First;
  while NOT(tblProducts.eof) do
    begin
      if tblProducts['SupplierID'] = tblSuppliers['SupplierID'] then
      begin
        redProducts.lines.add(IntToStr(tblProducts['ProductID'])  + #9 + tblProducts['ProductName']);
      end;
    tblProducts.Next;
    end;

  end;

end;

procedure TfrmSuppliers.FormClose(Sender: TObject; var Action: TCloseAction);
begin
Application.Terminate;
end;


procedure TfrmSuppliers.FormShow(Sender: TObject);
begin
  //center form
frmSuppliers.Left := Monitor.Left + (Monitor.Width - frmSuppliers.Width) div 2;
frmSuppliers.Top := Monitor.Top + (Monitor.Height - frmSuppliers.Height) div 2;

pnlAddExistingProduct.Hide;
pnlSupplierDetails.Show;

//prepare edit for mock display
redProducts.Lines.Clear;
redProducts.SelAttributes.Style := [fsBold];
redProducts.Lines.Add('Product ID' + #9 + 'Product Name') ;
redProducts.SelAttributes.Style := [];
redProducts.Lines.Add('');

//initialise
iAddProductSupplierID := 0;

//fill label with details
lblStatus.Caption := frmLogIn.arrUserDetails[1] + ' ' + frmLogIn.arrUserDetails[2];

//clear all input fields
edtID.Clear;
edtName.Clear;
edtEmail.Clear;
edtContact.Clear;
end;

procedure TfrmSuppliers.lbxSearchResultsClick(Sender: TObject);
var
sProductName : String;
iProductID : Integer;
begin
//extract selected product from the ListBox
sProductName := lbxSearchResults.Items[lbxSearchResults.ItemIndex];
//confirm user actions
if MessageDlg('Do you want to add the following product: ' + sProductName + '?', mtConfirmation, [mbYes, mbNo], 0) = mrYes then
begin
  with dmConnection do
    begin
    //if user confirms, move cursor to selected product to be added to supplier
     tblProducts.Locate('sProductName', sProductName, []);
     //change supplierID field in product record to that of selected supplier that is being added to
     tblProducts.Edit;
     tblProducts['SupplierID'] := iAddProductSupplierID;  //:global variable set when user clicked add new product
     tblProducts.Post;              //save
    end;
    ShowMessage('Product Successfully Added');      //inform user
    pnlAddExistingProduct.Hide;                     //return to normal view
    pnlSupplierDetails.Show;
end;
end;

procedure TfrmSuppliers.sbProductChange(Sender: TObject);     //search results when SearchBox text is edited
var
sSearch : String;
begin
 sSearch := LowerCase(sbProduct.Text);
  lbxSearchResults.Clear;
  //loop through Products table to find matching products
  with dmConnection do
  begin
    tblProducts.First;
    while not tblProducts.EOF do
      begin
      //if the search text is empty(we dont want old search products to display) or the position of the search is found in a record name then display records
      if (sSearch = '') or (Pos(sSearch, LowerCase(tblProducts.FieldByName('ProductName').AsString)) > 0) then
        begin
          lbxSearchResults.Items.Add(tblProducts.FieldByName('ProductName').AsString);
        end;
          tblProducts.Next;
      end;
  end;

  if lbxSearchResults.Items.Count > 0 then
    lbxSearchResults.ItemIndex := 0;  // Select first item if results are there


end;

procedure TfrmSuppliers.sbProductClick(Sender: TObject);
begin
sbProduct.Clear;
end;

end.
