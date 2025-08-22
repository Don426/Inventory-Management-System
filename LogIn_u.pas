unit LogIn_u;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ExtCtrls,
  Vcl.Imaging.jpeg, Vcl.Imaging.pngimage, dmConnection_U, SalesManagement_u, ProductManagement_u, SalesOverview_u, SignUp_u;

type
  TfrmLogIn = class(TForm)
    imgLogo: TImage;
    Image1: TImage;
    Panel1: TPanel;
    Label3: TLabel;
    Label2: TLabel;
    edtPassword: TEdit;
    edtEmail: TEdit;
    btnlogIn: TButton;
    lblSignUp: TLabel;
    Label1: TLabel;
    btnMarkerAccess: TButton;
    procedure btnlogInClick(Sender: TObject);
    procedure lblSignUpClick(Sender: TObject);
    procedure btnMarkerAccessClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure FormShow(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
    arrUserDetails : Array[1..5] of string;      //1 First Name
                                                 //2 Last Name
                                                 //3 Email
                                                 //4 Password
                                                 //5 UserRole
  end;

var
  frmLogIn: TfrmLogIn;

implementation

{$R *.dfm}

procedure TfrmLogIn.btnlogInClick(Sender: TObject);
var
sEmail, sPassword, sName, sLastName, sUserRole : String;
bEmailFound, bPasswordFound : Boolean;
begin
//initialsize variables
bEmailFound := False;
bPasswordFound := False;

//extract details
sEmail := edtEmail.Text;
sPassword := edtPassword.Text;

//determine if details are correct
with dmConnection do
  begin
    tblUsers.First;
    while NOT(tblUsers.EOF) do                              //loop through table
    begin
      if Lowercase(sEmail) = lowercase(tblUsers['Email']) then
      begin
        bEmailFound := True;
        if sPassword = tblUsers['Password'] then            //if email is found cross check the password
        begin
          sUserRole := tblUsers['UserRole'];
          arrUserDetails[1] := tblUsers['FirstName'];        //if psw correct, populate program global array for user details
          arrUserDetails[2] := tblUSers['LastName'];
          arrUserDetails[3] := tblUsers['Email'];
          arrUserDetails[4] := tblUsers['Password'];
          arrUserDetails[5] := tblUsers['UserRole'];

          if sUserRole = 'Sales Person' then                   //UserRoles options are:
          begin                                                                       // Management(Full access, focus on Sales Overview and Supplier Management)
          //if sales person give access to sales                                      //SalesPersons (Access only to sales management)
            frmSales.Show;                                                            //FloorAssistant (Access to Product Management)
            frmLogIn.Hide;
          end
          else if sUserRole = 'Floor Assistant' then
               begin
                 frmProductManagement.Show;              //if floor assistant give access to product management
                 frmLogIn.Hide;
               end
               else
                 begin
                   frmSalesOverview.Show;                  //if none of the above, its management where all access given
                   frmLogIn.Hide;                          //lands on sales overview
                 end;
          bPasswordFound := True;                          //set flagging variable
        end;
      end;
      tblUsers.Next;                                       //next record for loop
    end;
  end;

  if bPasswordFound AND bEmailFound then                             //inform user of log in outcome
      ShowMessage('Welcome ' + arrUserDetails[1] +' '+ arrUserDetails[2])
  else
      ShowMessage('Incorrect email or password. Please try again or register if you have not done so yet');
end;

procedure TfrmLogIn.btnMarkerAccessClick(Sender: TObject);
begin
arrUserDetails[1] := 'Quick';        //populate program global array for user details  (MOCK QUICK ENTRY)
arrUserDetails[2] := 'Access';
arrUserDetails[3] := 'Email';
arrUserDetails[4] := 'Password';
arrUserDetails[5] := 'Management';
 //1 First Name
 //2 Last Name
 //3 Email
 //4 Password
 //5 UserRole

frmProductManagement.Show;         //give access
frmLogIn.Hide;
end;

procedure TfrmLogIn.FormClose(Sender: TObject; var Action: TCloseAction);
begin
Application.Terminate;
end;

procedure TfrmLogIn.FormShow(Sender: TObject);
begin
  dmConnection.dbConnection.Connected := True;            //open database
  dmConnection.tblUsers.Open;

  //clear fields
  edtEmail.Clear;
  edtPassword.clear;

  //center form
  frmLogIn.Left := Monitor.Left + (Monitor.Width - frmLogIn.Width) div 2;
  frmLogIn.Top := Monitor.Top + (Monitor.Height - frmLogIn.Height) div 2;

  //set focus
  edtEmail.SetFocus;
end;

procedure TfrmLogIn.lblSignUpClick(Sender: TObject);
begin
frmSignUp.Show;                //navigate to signup form
frmLogIn.Hide;
end;

end.
