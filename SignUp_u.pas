unit SignUp_u;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ExtCtrls,
  Vcl.Imaging.pngimage, Vcl.Imaging.jpeg, dmConnection_u;

type
  TfrmSignUp = class(TForm)
    Image2: TImage;
    Panel1: TPanel;
    Label3: TLabel;
    Label2: TLabel;
    Label1: TLabel;
    edtName: TEdit;
    edtEmail: TEdit;
    btnSignUp: TButton;
    lblLogInPage: TLabel;
    Label6: TLabel;
    cmbRole: TComboBox;
    edtPassword: TEdit;
    Label7: TLabel;
    Label8: TLabel;
    edtLastName: TEdit;
    imgLogo: TImage;
    procedure btnSignUpClick(Sender: TObject);
    procedure lblLogInPageClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure FormShow(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  frmSignUp: TfrmSignUp;

implementation
uses
LogIn_u;

{$R *.dfm}

procedure TfrmSignUp.btnSignUpClick(Sender: TObject);
var
sEmail, sPassword, sName, sLastName, sUserRole, sLine : String;
begin
//ensure all components have been filled in
if (edtEmail.text <> '') AND (edtPassword.Text <> '') AND (edtName.Text <> '') AND (cmbRole.ItemIndex <> -1) then
begin
   sEmail := edtEmail.text;                             //
   sPassword := edtPassword.Text;                       //
   sName := edtName.Text;                               // extract data from inputs
   sLastName := edtLastName.Text;                       //
   sUserRole := cmbRole.Items[cmbRole.ItemIndex];       //
end
else
ShowMessage('Please complete all fields');

   if Length(sPassword) > 8 then         //tests strength of password
   begin
        with dmConnection do
         begin
           tblUsers.Append;
           tblUsers['FirstName'] := sName  ;              //record input fields into the users table
           tblUsers['LastName'] := sLastName;
           tblUsers['Email'] := Lowercase(sEmail);
           tblUsers['Password'] := sPassword;
           tblUsers['UserRole'] := sUserRole;
           tblUsers.Post;
          end;
          ShowMessage('You have successfully registered');
          //return to login screen
          frmSignUp.Hide;
          frmLogIn.Show;
   end
   else
   ShowMessage('Your password is too weak. A good password is atleast 8 characters long')
end;

procedure TfrmSignUp.FormClose(Sender: TObject; var Action: TCloseAction);
begin
Application.Terminate;
end;

procedure TfrmSignUp.FormShow(Sender: TObject);
begin
  dmConnection.dbConnection.Connected := True;         //open tables
  dmConnection.tblUsers.Open;

    //center form
  frmSignUp.Left := Monitor.Left + (Monitor.Width - frmSignUp.Width) div 2;
  frmSignUp.Top := Monitor.Top + (Monitor.Height - frmSignUp.Height) div 2;
end;

procedure TfrmSignUp.lblLogInPageClick(Sender: TObject);
begin
frmLogIn.Show;                                //return to login page
frmSignUp.Hide;
edtEmail.Clear;                         //clear inputs
edtPassword.Clear;
edtName.Clear;
edtLastName.Clear;
cmbRole.ItemIndex := -1;
end;

end.
