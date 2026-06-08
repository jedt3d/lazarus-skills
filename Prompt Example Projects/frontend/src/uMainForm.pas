unit uMainForm;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls;

type
  TMainForm = class(TForm)
  private
    FButtonSubmit: TButton;
    FEditInput: TEdit;
  public
    constructor Create(AOwner: TComponent); override;
    procedure SetupResponsiveLayout;
  end;

var
  MainForm: TMainForm;

implementation

constructor TMainForm.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  Width := 400;
  Height := 200;
  Caption := 'Responsive Layout Demo';
  
  FEditInput := TEdit.Create(Self);
  FEditInput.Parent := Self;
  FEditInput.Text := 'Type here...';
  
  FButtonSubmit := TButton.Create(Self);
  FButtonSubmit.Parent := Self;
  FButtonSubmit.Caption := 'Submit';
  
  SetupResponsiveLayout;
end;

procedure TMainForm.SetupResponsiveLayout;
begin
  // Positioning EditInput at the top with margin
  FEditInput.Align := alTop;
  FEditInput.BorderSpacing.Around := 10;
  
  // Positioning ButtonSubmit relative to EditInput using AnchorSide (Responsive)
  FButtonSubmit.Anchors := [akTop, akLeft, akRight];
  FButtonSubmit.AnchorSide[akTop].Control := FEditInput;
  FButtonSubmit.AnchorSide[akTop].Side := asBottom;
  
  FButtonSubmit.BorderSpacing.Top := 10;
  FButtonSubmit.BorderSpacing.Left := 10;
  FButtonSubmit.BorderSpacing.Right := 10;
end;

end.
