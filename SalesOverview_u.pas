unit SalesOverview_u;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ExtCtrls,
  Vcl.Imaging.jpeg, Data.DB, Vcl.Grids, Vcl.DBGrids, Vcl.ComCtrls;

type
  TfrmSalesOverview = class(TForm)
    Panel3: TPanel;
    Label11: TLabel;
    btnLogOut: TButton;
    btnHelp: TButton;
    Image2: TImage;
    Panel2: TPanel;
    dbgTransactions: TDBGrid;
    btnPrevious: TButton;
    btnNext: TButton;
    btnFirst: TButton;
    btnLast: TButton;
    Label1: TLabel;
    pclFilters: TPageControl;
    tbsAnalytics: TTabSheet;
    TabSheet1: TTabSheet;
    redAnalyses: TRichEdit;
    btnRefresh: TButton;
    dtpSearch: TDateTimePicker;
    cmbProductSoldSearch: TComboBox;
    Label3: TLabel;
    btnSearchDate: TButton;
    edtNameSearch: TEdit;
    btnSearchName: TButton;
    Label4: TLabel;
    Label5: TLabel;
    edtLastNameSearch: TEdit;
    btnSearchLName: TButton;
    Label6: TLabel;
    btnSearchProduct: TButton;
    Label7: TLabel;
    btnShowAll: TButton;
    btnSupplierManagement: TButton;
    btnProductManagement: TButton;
    Label8: TLabel;
    lblStatus: TLabel;
    btnSales: TButton;
    procedure btnLogOutClick(Sender: TObject);
    procedure btnSupplierManagementClick(Sender: TObject);
    procedure btnProductManagementClick(Sender: TObject);
    procedure btnSearchDateClick(Sender: TObject);
    procedure btnSearchProductClick(Sender: TObject);
    procedure btnSearchNameClick(Sender: TObject);
    procedure btnSearchLNameClick(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure btnHelpClick(Sender: TObject);
    procedure btnPreviousClick(Sender: TObject);
    procedure btnNextClick(Sender: TObject);
    procedure btnFirstClick(Sender: TObject);
    procedure btnLastClick(Sender: TObject);
    procedure btnShowAllClick(Sender: TObject);
    procedure btnRefreshClick(Sender: TObject);
    procedure pclFiltersChange(Sender: TObject);
    procedure btnSalesClick(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  frmSalesOverview: TfrmSalesOverview;

implementation
uses
LogIn_u, SalesManagement_u, Suppliers_u, ProductManagement_u, dmConnection_u;

{$R *.dfm}

procedure TfrmSalesOverview.btnFirstClick(Sender: TObject);
begin
dmConnection.tblTransactions.First;        //navigate to first record
end;

procedure TfrmSalesOverview.btnLastClick(Sender: TObject);
begin
dmConnection.tblTransactions.Last;          //navigate to last record
end;

procedure TfrmSalesOverview.btnLogOutClick(Sender: TObject);
begin
frmSalesOverview.Hide;                        //navigate user back to log in form
frmLogIn.Show;
end;

procedure TfrmSalesOverview.btnNextClick(Sender: TObject);
begin
dmConnection.tblTransactions.Next;              //navigate to next record
end;

procedure TfrmSalesOverview.btnPreviousClick(Sender: TObject);
begin
dmConnection.tblTransactions.Prior;                   //navigate to previous record
end;

procedure TfrmSalesOverview.btnRefreshClick(Sender: TObject);
begin
// trigger a rerun of the code to create analyses
frmSalesOverview.Show;
end;

procedure TfrmSalesOverview.btnSalesClick(Sender: TObject);
begin
 //no need to restrict staff access since only admin management has access to this form
//navigate user to other forms
frmSalesOverview.Hide;
frmSales.Show;
end;

procedure TfrmSalesOverview.btnSearchDateClick(Sender: TObject);
begin
//perform a query search for transactions on certain date
with dmConnection do
  begin
  dbgTransactions.Datasource := dscQSearch;         //set TDBGrid datasource to Query dsc
  qSearches.Close;
  dmConnection.qSearches.SQL.Clear;
  //select all records that have same transactiond date as selected
  dmConnection.qSearches.SQL.Text := 'SELECT * FROM tblTransactions WHERE TransactionDate = #' + FormatDateTime('mm/dd/yyyy', dtpSearch.Date) +'#';
  dmConnection.qSearches.Open;
  //inform user if no matches were found
  if dmConnection.qSearches.IsEmpty then
  ShowMessage('No matching products found.');
  end;
end;

procedure TfrmSalesOverview.btnSearchLNameClick(Sender: TObject);
var
sLastNameSearch : String;
begin
//perform query search of transactions with input customer last name
with dmConnection do
begin
sLastNameSearch:= edtLastNameSearch.Text;    //extract
dbgTransactions.Datasource := dscQSearch;      //set datasource of TDBGrid to query dsc
qSearches.Close;
dmConnection.qSearches.SQL.Clear;
dmConnection.qSearches.SQL.Text := 'SELECT * FROM tblTransactions WHERE UCASE(CustomerSurname) = ' + QuotedStr(UPPERCASE(sLastNameSearch));
dmConnection.qSearches.Open;
//inform user if no matches are found
if dmConnection.qSearches.IsEmpty then
ShowMessage('No matching products found.');
end;
end;

procedure TfrmSalesOverview.btnSearchNameClick(Sender: TObject);
var
sNameSearch: String;
begin
//query search with matching customer names
with dmConnection do
begin
sNameSearch:= edtNameSearch.Text;
dbgTransactions.Datasource := dscQSearch;
qSearches.Close;
dmConnection.qSearches.SQL.Clear;
dmConnection.qSearches.SQL.Text := 'SELECT * FROM tblTransactions WHERE UCASE(CustomerName) = ' + QuotedStr(Uppercase(sNameSearch));
dmConnection.qSearches.Open;

if dmConnection.qSearches.IsEmpty then
ShowMessage('No matching products found.');
end;
end;

procedure TfrmSalesOverview.btnSearchProductClick(Sender: TObject);
var
sProductSold : String;
begin
//query search with selected products sold in transactions
with dmConnection do
begin
sProductSold := cmbProductSoldSearch.Items[cmbProductSoldSearch.itemIndex];
dbgTransactions.Datasource := dscQSearch;
qSearches.Close;
dmConnection.qSearches.SQL.Clear;
dmConnection.qSearches.SQL.Text := 'SELECT * FROM tblTransactions WHERE UCASE(ProductSold) = ' + QuotedStr(Uppercase(sProductSold));
dmConnection.qSearches.Open;

if dmConnection.qSearches.IsEmpty then        //inform user if no results
ShowMessage('No matching products found.');
end;
end;

procedure TfrmSalesOverview.btnShowAllClick(Sender: TObject);
begin
dbgTransactions.DataSource := dmConnection.dscTransactions;   //reset the source of the database grid to the table itself
end;

procedure TfrmSalesOverview.btnHelpClick(Sender: TObject);
begin
ShowMessage(frmProductManagement.GetHelpText('SalesOverview', 'Help.txt')); //use function to displau help text
end;

procedure TfrmSalesOverview.btnSupplierManagementClick(Sender: TObject);
begin
//no need to restrict staff access since only admin management has access to this form
//navigate user to other forms
frmSalesOverview.Hide;
frmSuppliers.Show;
end;

procedure TfrmSalesOverview.btnProductManagementClick(Sender: TObject);
begin
//no need to restrict staff access since only admin management has access to this form
//navigate user to other forms
frmSalesOverview.Hide;
frmProductManagement.Show;
end;

procedure TfrmSalesOverview.FormClose(Sender: TObject;
  var Action: TCloseAction);
begin
Application.Terminate;        //terminate program if user closes this form
end;


procedure TfrmSalesOverview.FormShow(Sender: TObject);
var
  rTotalIncome : Real;
  arrProductNames : array[1..100] of String;
  arrProductCounts : array[1..100] of Integer;
  iProductIndex, iNumProducts, i : Integer;
  sMostPopularName : String;
  iMostPopularCount : Integer;
  iLastTransactionLine, iNumTransactions, iLastTransactionID : Integer;
begin

  //center form
  frmSalesOverview.Left := Monitor.Left + (Monitor.Width - frmSalesOverview.Width) div 2;
  frmSalesOverview.Top := Monitor.Top + (Monitor.Height - frmSalesOverview.Height) div 2;

  dmConnection.dbConnection.Connected := True;
  dmConnection.tblProducts.Open;
  dmConnection.tblSuppliers.Open;
  dmConnection.tblTransactions.Open;
//populate login status label
lblStatus.Caption := 'Logged in as: ' + frmLogIn.arrUserDetails[1] + ' ' + frmLogIn.arrUserDetails[2];
//Populate Combobox for searching with product items
cmbProductSoldSearch.Items.Clear;
with dmConnection do
begin
tblProducts.First;
while NOT(tblProducts.Eof) do
begin
  cmbProductSoldSearch.Items.Add(tblProducts['ProductName']);
  tblProducts.Next;
end;
end;
//clear fields
edtNameSearch.Clear;
edtLastNameSearch.Clear;
cmbProductSoldSearch.ItemIndex := -1;

pclFilters.ActivePage := tbsAnalytics;

//reset the Database Grid
dbgTransactions.DataSource := dmConnection.dscTransactions;

//=================SALES ANALYSES===============

with dmConnection do
begin
  //initialise variables
  rTotalIncome := 0;
  iNumProducts := 0;
  iNumTransactions := 0;
  iLastTransactionLine := -1;
  iLastTransactionID := -1;

  tblTransactions.First;
  while not tblTransactions.Eof do
  begin
    // Add to total income
    rTotalIncome := rTotalIncome + tblTransactions['SubPrice'];

    // Count number of transactions
     tblTransactions.First;
      while not tblTransactions.EOF do
      begin
        if tblTransactions['TransactionLine'] <> iLastTransactionID then
        begin
          Inc(iNumTransactions);
          iLastTransactionID := tblTransactions['TransactionLine'];
        end;

        tblTransactions.Next;
      end;


    // Find or add product to list
    iProductIndex := 0;
    for i := 1 to iNumProducts do
    begin
      if arrProductNames[i] = tblTransactions['ProductSold'] then
      begin
        iProductIndex := i;
        Break;
      end;
    end;

    if iProductIndex = 0 then
    begin
      iNumProducts := iNumProducts + 1;
      iProductIndex := iNumProducts;
      arrProductNames[iProductIndex] := tblTransactions['ProductSold'];
      arrProductCounts[iProductIndex] := 0;
    end;

    // Increase count for this product
    arrProductCounts[iProductIndex] := arrProductCounts[iProductIndex] + tblTransactions['Quantity'];

    tblTransactions.Next;
  end;

  // Find most popular product by looping through arrays
  sMostPopularName := '';
  iMostPopularCount := 0;
  for i := 1 to iNumProducts do
  begin
    if arrProductCounts[i] > iMostPopularCount then
    begin
      iMostPopularCount := arrProductCounts[i];
      sMostPopularName := arrProductNames[i];
    end;
  end;

  // Output results to RichEdit
  redAnalyses.Lines.Clear;
  redAnalyses.SelAttributes.Style := [fsBold];
  redAnalyses.Lines.Add('SALES ANALYSIS');
  redAnalyses.Lines.Add('-----------------------------------------------------');
  redAnalyses.SelAttributes.Style := [];
  redAnalyses.Lines.Add('Number of transactions: ' + #9 + IntToStr(iNumTransactions));
  redAnalyses.Lines.Add('Total income: ' + #9 + #9 + 'R' +  FloatToStrF(rTotalIncome, ffFixed, 8, 2));
  redAnalyses.Lines.Add('Most popular product: ' + #9 +  sMostPopularName + ' (' + IntToStr(iMostPopularCount) + ' sold)');
end;

end;

procedure TfrmSalesOverview.pclFiltersChange(Sender: TObject);
begin
dbgTransactions.DataSource := dmConnection.dscTransactions;   //reset the source of the database grid to the table itself
end;

end.
