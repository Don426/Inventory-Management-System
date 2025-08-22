object dmConnection: TdmConnection
  Height = 480
  Width = 640
  object tblTransactions: TADOTable
    Connection = dbConnection
    CursorType = ctStatic
    TableName = 'tblTransactions'
    Left = 240
    Top = 40
  end
  object dbConnection: TADOConnection
    ConnectionString = 
      'Provider=Microsoft.Jet.OLEDB.4.0;Data Source=TechHut Database.md' +
      'b;Mode=ReadWrite|Share Deny None;Persist Security Info=False'
    LoginPrompt = False
    Provider = 'Microsoft.Jet.OLEDB.4.0'
    Left = 96
    Top = 184
  end
  object tblProducts: TADOTable
    Connection = dbConnection
    CursorType = ctStatic
    TableName = 'tblProducts'
    Left = 240
    Top = 128
  end
  object tblSuppliers: TADOTable
    Connection = dbConnection
    CursorType = ctStatic
    TableName = 'tblSuppliers'
    Left = 240
    Top = 216
  end
  object tblUsers: TADOTable
    Connection = dbConnection
    CursorType = ctStatic
    TableName = 'tblUsers'
    Left = 240
    Top = 312
  end
  object dscUsers: TDataSource
    DataSet = tblUsers
    Left = 352
    Top = 312
  end
  object dscSuppliers: TDataSource
    DataSet = tblSuppliers
    Left = 352
    Top = 216
  end
  object dscProducts: TDataSource
    DataSet = tblProducts
    Left = 352
    Top = 128
  end
  object dscTransactions: TDataSource
    DataSet = tblTransactions
    Left = 352
    Top = 40
  end
  object qSearches: TADOQuery
    Connection = dbConnection
    Parameters = <>
    Left = 240
    Top = 400
  end
  object dscQSearch: TDataSource
    DataSet = qSearches
    Left = 352
    Top = 400
  end
end
