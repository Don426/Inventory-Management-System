program InventoryManagementSystem_p;

uses
  Vcl.Forms,
  LogIn_u in 'LogIn_u.pas' {frmLogIn},
  ProductManagement_u in 'ProductManagement_u.pas' {frmProductManagement},
  SalesManagement_u in 'SalesManagement_u.pas' {frmSales},
  Suppliers_u in 'Suppliers_u.pas' {frmSuppliers},
  SignUp_u in 'SignUp_u.pas' {frmSignUp},
  SalesOverview_u in 'SalesOverview_u.pas' {frmSalesOverview},
  dmConnection_u in 'dmConnection_u.pas' {dmConnection: TDataModule},
  clsProduct in 'clsProduct.pas';

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TfrmLogIn, frmLogIn);
  Application.CreateForm(TfrmProductManagement, frmProductManagement);
  Application.CreateForm(TfrmSales, frmSales);
  Application.CreateForm(TfrmSuppliers, frmSuppliers);
  Application.CreateForm(TfrmSignUp, frmSignUp);
  Application.CreateForm(TfrmSalesOverview, frmSalesOverview);
  Application.CreateForm(TdmConnection, dmConnection);
  Application.Run;
end.
