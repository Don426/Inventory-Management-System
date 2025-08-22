unit dmConnection_u;

interface

uses
  System.SysUtils, System.Classes, Data.DB, Data.Win.ADODB;

type
  TdmConnection = class(TDataModule)
    tblTransactions: TADOTable;
    dbConnection: TADOConnection;
    tblProducts: TADOTable;
    tblSuppliers: TADOTable;
    tblUsers: TADOTable;
    dscUsers: TDataSource;
    dscSuppliers: TDataSource;
    dscProducts: TDataSource;
    dscTransactions: TDataSource;
    qSearches: TADOQuery;
    dscQSearch: TDataSource;
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  dmConnection: TdmConnection;

implementation

{%CLASSGROUP 'Vcl.Controls.TControl'}

{$R *.dfm}

end.
