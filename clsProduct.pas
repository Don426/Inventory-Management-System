unit clsProduct;

interface
type
 TProduct = class(TObject)
   private
  fName, fCategory : String;
  fProductID, fQuantityInStock, fSupplierID : Integer;
  fPrice : Real;
   public
  Constructor Create(sName, sCategory : String; iProductID, iQuantityInStock, iSupplierID : Integer; rPrice : real);
  Procedure UpdateStock(iQuantityInStock : Integer);
  Procedure UpdatePrice(rPrice : Real);
  Procedure WriteAsNewProduct();
  Procedure UpdateExistingProduct();
   end;

implementation
uses
dmConnection_u;

{ TProduct }

constructor TProduct.Create(sName, sCategory: String; iProductID,
  iQuantityInStock, iSupplierID: Integer; rPrice: real);
begin
     fName := sName;
     fSupplierID := iSupplierID;
     fCategory := sCategory;
     fProductID := iProductID;
     fQuantityInStock := iQuantityInStock;
     fPrice := rPrice;
end;

procedure TProduct.UpdateExistingProduct;
begin
    //code to edit selected record with new details
    with dmConnection do
    begin
          tblProducts.Edit;
          tblproducts['ProductName'] := fName;
          tblProducts['Category'] :=  fCategory;
          tblProducts['StockQuantity'] :=  fQuantityInStock;
          tblProducts['Price'] := fPrice;
          tblProducts['SupplierID'] :=  fSupplierID;
          tblProducts.Post;
    end;
end;

procedure TProduct.UpdatePrice(rPrice: Real);
begin
    fPrice := rPrice;
end;

procedure TProduct.UpdateStock(iQuantityInStock: Integer);
begin
     fQuantityInStock := iQuantityInStock ;
end;

procedure TProduct.WriteAsNewProduct;
begin
    //appends new record to database
    with dmConnection do
    begin
          tblProducts.Append;
          tblproducts['ProductName'] := fName;
          tblProducts['Category'] :=  fCategory;
          tblProducts['StockQuantity'] :=  fQuantityInStock;
          tblProducts['Price'] := fPrice;
          tblProducts['SupplierID'] :=  fSupplierID;
          tblProducts.Post;
    end;
end;

end.
