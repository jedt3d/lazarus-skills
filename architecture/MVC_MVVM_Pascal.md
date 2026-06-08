# Skill: MVC & MVVM Patterns in Lazarus LCL / รูปแบบ MVC และ MVVM ใน Lazarus LCL

**Description / คำอธิบาย**: Transitioning from traditional tightly-coupled RAD (Rapid Application Development) layouts to Model-View-Controller (MVC) and Model-View-ViewModel (MVVM) architectures in Lazarus LCL desktop applications. / การเปลี่ยนผ่านจากการเขียนโปรแกรมแบบ RAD แบบเดิมที่ตัวแปรปนกันวุ่นวาย ไปสู่การแยกชั้นสถาปัตยกรรมแบบ Model-View-Controller (MVC) และ Model-View-ViewModel (MVVM) ในแอปพลิเคชัน Lazarus LCL

---

## Purpose / วัตถุประสงค์
To prevent the "Big Ball of Mud" antipattern where UI logic, database queries, and business calculations are all written inside a single `TForm` class file. Separating concerns enables standalone unit testing (testing the ViewModel or Controller without rendering forms), code reusability, and easier GUI layout modifications.

เพื่อหลีกเลี่ยงข้อผิดพลาดแบบ "Big Ball of Mud" ซึ่งนำตัวเชื่อมฐานข้อมูล ตรรกะประมวลผล และตัวคุม UI ไปกองอยู่ในไฟล์หน้าต่าง `TForm` เดียวกัน การแยกส่วนควบคุมตามสถาปัตยกรรมจะช่วยให้เขียนชุดทดสอบยูนิตแยกต่างหากได้ง่าย โค้ดมีโครงสร้างเรียบร้อย และเปลี่ยนดีไซน์ปุ่มกดหรือตารางโดยไม่พังตรรกะระบบเดิม

## When to Use / ควรใช้เมื่อใด
- When building Lazarus applications with multiple forms sharing the same business workflows.
- When you want to run unit tests to verify UI workflows without loading visual Windows components.
- When migrating LCL desktop layouts to Console or Web clients without rewriting core code.
- เมื่อระบบงานเดสก์ท็อปใน Lazarus เริ่มมีหลายหน้าจอที่เข้าถึงฐานข้อมูลและการประมวลผลรูปแบบเดียวกัน
- เมื่อต้องการเขียนสคริปต์ตรวจความถูกต้องของปุ่มกดและเงื่อนไขการกรอกข้อมูล โดยไม่ต้องรันหน้าต่างหน้าจอจริง
- เมื่อเตรียมย้ายแอปพลิเคชัน LCL ไปรันบน Console หรือ Web Server ในอนาคตโดยไม่ต้องการเขียนซ้ำหมด

---

## Procedure / ขั้นตอนการปฏิบัติ

### 1. Architectural Roles in Lazarus / การกำหนดบทบาทสถาปัตยกรรมใน Lazarus
-   **Model**: Represents the database data or entity structures (e.g., `TCustomer` class).
-   **View**: The actual Lazarus `TForm` file and LCL buttons. It forwards events and contains NO logic.
-   **Controller / ViewModel**:
    -   In **MVC**: The **Controller** intercepts user actions from the View, updates the Model, and modifies the View (using an interface contract) to show results.
    -   In **MVVM**: The **ViewModel** acts as an abstract state representation of the View. It updates when the Model changes, and the View syncs with the ViewModel via observers or direct bindings.

### 2. Implementing MVC in Object Pascal / การสร้างระบบ MVC ใน Object Pascal
Define a View interface contract to keep the Controller testable without any actual LCL dependency.

```pascal
unit uCustomerMvc;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  // 1. Model
  TCustomerModel = record
    Id: Integer;
    Name: string;
    Balance: Double;
  end;

  // 2. View Interface (Contract)
  ICustomerView = interface
    ['{8A462D4A-3D2D-4E6A-AF20-AEBD524DE681}']
    procedure DisplayCustomer(const AModel: TCustomerModel);
    procedure ShowErrorMessage(const AMessage: string);
  end;

  // 3. Controller
  TCustomerController = class(TObject)
  private
    FView: ICustomerView; // Injected contract
    FModel: TCustomerModel;
  public
    constructor Create(AView: ICustomerView);
    procedure LoadCustomer(AId: Integer);
    procedure ApplyDeposit(AAmount: Double);
  end;

implementation

constructor TCustomerController.Create(AView: ICustomerView);
begin
  inherited Create;
  FView := AView;
end;

procedure TCustomerController.LoadCustomer(AId: Integer);
begin
  // Simulating load from database
  FModel.Id := AId;
  FModel.Name := 'Jane Doe';
  FModel.Balance := 1500.0;
  
  FView.DisplayCustomer(FModel);
end;

procedure TCustomerController.ApplyDeposit(AAmount: Double);
begin
  if AAmount <= 0 then
  begin
    FView.ShowErrorMessage('Deposit amount must be positive');
    Exit;
  end;
  
  FModel.Balance := FModel.Balance + AAmount;
  FView.DisplayCustomer(FModel);
end;

end.
```

### 3. Binding the View (Lazarus TForm) / การผูกหน้าต่าง UI เข้ากับระบบ Controller
The form implements the View interface and delegates actions to the Controller.

```pascal
unit uCustomerForm;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls,
  uCustomerMvc;

type
  TfrmCustomer = class(TForm, ICustomerView)
    lblCustomerName: TLabel;
    lblBalance: TLabel;
    edtAmount: TEdit;
    btnDeposit: TButton;
    procedure FormCreate(Sender: TObject);
    procedure btnDepositClick(Sender: TObject);
  private
    FController: TCustomerController;
  public
    // Implement ICustomerView contract
    procedure DisplayCustomer(const AModel: TCustomerModel);
    procedure ShowErrorMessage(const AMessage: string);
  end;

var
  frmCustomer: TfrmCustomer;

implementation

{$R *.lfm}

procedure TfrmCustomer.FormCreate(Sender: TObject);
begin
  FController := TCustomerController.Create(Self); // Inject Self as View
  FController.LoadCustomer(101); // Initial load
end;

procedure TfrmCustomer.btnDepositClick(Sender: TObject);
var
  Amount: Double;
begin
  if TryStrToFloat(edtAmount.Text, Amount) then
    FController.ApplyDeposit(Amount)
  else
    ShowErrorMessage('Invalid numeric value');
end;

procedure TfrmCustomer.DisplayCustomer(const AModel: TCustomerModel);
begin
  lblCustomerName.Caption := AModel.Name;
  lblBalance.Caption := FormatFloat('#,##0.00 THB', AModel.Balance);
end;

procedure TfrmCustomer.ShowErrorMessage(const AMessage: string);
begin
  ShowMessage('Error: ' + AMessage);
end;

end.
```

---

## Prompting Guidelines / แนวทางการตั้งคำถาม (Gemini/Anti-Gravity)
Use this prompt format to guide the AI model in refactoring RAD forms to MVC/MVVM structures:

```text
Please decouple the following Lazarus LCL TForm code to use the MVC (Model-View-Controller) pattern.
Ensure that:
1. All database queries, variable updates, and business logic are removed from the TForm class.
2. Create an interface (IView) declaring display methods (e.g. DisplayData).
3. Implement a Controller class that accepts IView in its constructor.
4. The TForm implements the IView interface, delegates click/create events to the controller, and only updates visual labels/grids.
5. All code is valid under {$mode objfpc}{$H+}.

Form Code to Refactor:
[Insert your TForm unit code here]
```

---

## Gemini Model Recommendation / คำแนะนำโมเดล Gemini
- **For MVC Refactoring & Decoupling (การแยกสถาปัตยกรรมและถอดการพึ่งพา)**: Use **Gemini 1.5 Pro** / **Gemini 2.0 Pro**. Decoupling complex form controls and defining clear visual interface boundaries requires strong reasoning capabilities.
- **For Writing simple View bindings or Observer boilerplate (การเขียนโค้ดผูกประสาน GUI ทั่วไป)**: Use **Gemini 1.5 Flash** / **Gemini 2.0 Flash**. Implementing straightforward LCL control hooks (e.g. button click redirects) or simple event callbacks is well-suited for Flash.

---

## Verification & Test Cases / วิธีตรวจสอบและกรณีทดสอบ

### Test Case: Executing Controller Without GUI / กรณีทดสอบ: ทดสอบ Controller โดยไม่มี UI
Compile and run this command-line or FPCUnit test case to prove that the Controller functions perfectly without loading the Windows graphical system.

```pascal
unit uCustomerControllerTest;

{$mode objfpc}{$H+}

interface

uses
  fpcunit, testregistry, SysUtils, uCustomerMvc;

type
  // Mock View that logs displays instead of showing dialogs
  TMockCustomerView = class(TInterfacedObject, ICustomerView)
  public
    LastDisplayedBalance: Double;
    ErrorMessage: string;
    procedure DisplayCustomer(const AModel: TCustomerModel);
    procedure ShowErrorMessage(const AMessage: string);
  end;

  TCustomerControllerTest = class(TTestCase)
  published
    procedure TestDepositSuccess;
    procedure TestNegativeDepositError;
  end;

implementation

{ TMockCustomerView }
procedure TMockCustomerView.DisplayCustomer(const AModel: TCustomerModel);
begin
  LastDisplayedBalance := AModel.Balance;
end;

procedure TMockCustomerView.ShowErrorMessage(const AMessage: string);
begin
  ErrorMessage := AMessage;
end;

{ TCustomerControllerTest }
procedure TCustomerControllerTest.TestDepositSuccess;
var
  Mock: ICustomerView;
  Controller: TCustomerController;
begin
  Mock := TMockCustomerView.Create;
  Controller := TCustomerController.Create(Mock);
  try
    Controller.LoadCustomer(1); // Set base balance (1500.0)
    Controller.ApplyDeposit(500.0);
    AssertEquals('Balance should increase to 2000.0', 2000.0, TMockCustomerView(Mock).LastDisplayedBalance);
  finally
    Controller.Free;
  end;
end;

procedure TCustomerControllerTest.TestNegativeDepositError;
var
  Mock: ICustomerView;
  Controller: TCustomerController;
begin
  Mock := TMockCustomerView.Create;
  Controller := TCustomerController.Create(Mock);
  try
    Controller.LoadCustomer(1);
    Controller.ApplyDeposit(-10.0);
    AssertEquals('Should throw validation error message', 'Deposit amount must be positive', TMockCustomerView(Mock).ErrorMessage);
  finally
    Controller.Free;
  end;
end;

initialization
  RegisterTest(TCustomerControllerTest);
end.
```

---

## Constraints / ข้อจำกัด
- **Synchronization of States / ความพร้อมพรียงของสถานะ**: In MVVM, keeping the view in sync with the state in ViewModel requires standard observer patterns. If bindings are done manually (without third-party frameworks like DSharp), ensure they are called consistently in Form OnCreate/OnShow.
- **Reference Management / การจัดการสิทธิ์ของวิวจริง**: Do not let the Controller free the View. In LCL, the view (`TForm`) is owned and freed by the application system.

## Expected Output / ผลลัพธ์ที่คาดหวัง
A modular desktop GUI application where form design changes require zero modification to the controller or business database transactions.
