# Skill: Clean Architecture in Object Pascal / คลีนอาร์คิเทกเจอร์ในอ็อบเจกต์ปาสคาล

**Description / คำอธิบาย**: Designing decoupled, testable, and maintainable Object Pascal applications by separating business logic from the Lazarus LCL GUI and databases. / การออกแบบแอปพลิเคชัน Object Pascal ที่แยกส่วน ทดสอบง่าย และบำรุงรักษาง่าย โดยแยกตรรกะทางธุรกิจออกจาก GUI (LCL) และฐานข้อมูล

---

## Purpose / วัตถุประสงค์
To decouple core business logic from LCL visual components, databases, and external libraries. This enables easy unit testing, makes the codebase highly maintainable, and allows changing frontend (e.g., LCL GUI to Console or Web) or backend (e.g., SQLite to PostgreSQL) without rewriting core logic.

เพื่อแยกตรรกะทางธุรกิจหลักออกจากหน้าต่างควบคุม GUI (LCL), ฐานข้อมูล และไลบรารีภายนอก ช่วยให้ทำการทดสอบยูนิต (Unit Test) ได้ง่าย ทำให้โค้ดบำรุงรักษาได้ง่าย และทำให้สามารถเปลี่ยนเฟรนด์เอนด์ (เช่นจาก GUI เป็น Console/Web) หรือแบ็กเอนด์ (เช่น SQLite เป็น PostgreSQL) ได้โดยไม่ต้องเขียนตรรกะหลักใหม่

## When to Use / ควรใช้เมื่อใด
- When building medium-to-large Lazarus enterprise desktop applications.
- When you need to run automated unit tests (using FPCUnit) on business logic without spawning visual GUI forms.
- When the application needs to support multiple database engines or might migrate its data store in the future.
- เมื่อสร้างแอปพลิเคชันเดสก์ท็อปขนาดกลางถึงใหญ่ใน Lazarus
- เมื่อต้องการรันยูนิตเทสอัตโนมัติ (ด้วย FPCUnit) บนตรรกะธุรกิจหลักโดยไม่ต้องเปิดหน้าต่าง GUI
- เมื่อแอปพลิเคชันต้องการรองรับฐานข้อมูลหลายประเภท หรืออาจเปลี่ยนฐานข้อมูลในอนาคต

---

## Procedure / ขั้นตอนการปฏิบัติ

### 1. Layers Definition / การกำหนดชั้นเลเยอร์
Divide your Lazarus project units into 3-4 separate directories/packages:
- **Domain/Entities**: Plain Object Pascal classes (`class` or `record`) representing core models and rules. Absolutely NO references to `Forms`, `Db`, or LCL units.
- **Application/Use Cases**: Interactors that implement specific business flows. They use interfaces to talk to external layers.
- **Infrastructure/Gateways**: Concrete implementations of databases (SQLdb, SQLite), file system, and API clients.
- **Presentation/UI**: Lazarus Forms (`TForm`), controls, and views.

แบ่งยูนิตในโปรเจกต์ออกเป็นเลเยอร์ย่อยๆ:
- **Domain/Entities**: คลาสทั่วไปที่เก็บโมเดลหลักและกฎธุรกิจ ห้าม uses ยูนิต LCL, Forms หรือ Db เด็ดขาด
- **Application/Use Cases**: คลาส interactor ที่ทำตาม Use Case ของแอปพลิเคชัน โดยเรียกผ่าน Interfaces
- **Infrastructure/Gateways**: คลาสที่ทำงานกับฐานข้อมูล ไฟล์ หรือเครือข่ายจริง
- **Presentation/UI**: หน้าต่าง TForm และคอนโทรลต่างๆ ของ Lazarus LCL

### 2. Implement the Entity (Domain) / การสร้าง Entity
```pascal
unit uUserEntity;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TUser = class(TObject)
  private
    FId: Integer;
    FUsername: string;
    FEmail: string;
  public
    constructor Create(AId: Integer; const AUsername, AEmail: string);
    function IsValidEmail: Boolean;
    
    property Id: Integer read FId write FId;
    property Username: string read FUsername write FUsername;
    property Email: string read FEmail write FEmail;
  end;

implementation

constructor TUser.Create(AId: Integer; const AUsername, AEmail: string);
begin
  FId := AId;
  FUsername := AUsername;
  FEmail := AEmail;
end;

function TUser.IsValidEmail: Boolean;
begin
  Result := (Pos('@', FEmail) > 0) and (Pos('.', FEmail) > Pos('@', FEmail));
end;

end.
```

### 3. Implement the Use Case & Interface (Application) / การสร้าง Use Case และ Interface
Use interfaces to enforce dependency inversion.

```pascal
unit uCreateUserUseCase;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, uUserEntity;

type
  // Interface for data access (Dependency Inversion)
  IUserRepository = interface
    ['{8F9E0D4C-76A3-41FB-8B7C-A5A5C709403B}']
    procedure Save(AUser: TUser);
    function FindByEmail(const AEmail: string): TUser;
  end;

  // Use Case Interactor
  TCreateUserUseCase = class(TObject)
  private
    FUserRepo: IUserRepository;
  public
    constructor Create(AUserRepo: IUserRepository);
    procedure Execute(const AUsername, AEmail: string);
  end;

implementation

constructor TCreateUserUseCase.Create(AUserRepo: IUserRepository);
begin
  FUserRepo := AUserRepo;
end;

procedure TCreateUserUseCase.Execute(const AUsername, AEmail: string);
var
  NewUser: TUser;
begin
  if AUsername = '' then
    raise Exception.Create('Username cannot be empty');
    
  NewUser := TUser.Create(0, AUsername, AEmail);
  try
    if not NewUser.IsValidEmail then
      raise Exception.Create('Invalid email format');
      
    if FUserRepo.FindByEmail(AEmail) <> nil then
      raise Exception.Create('Email already exists');
      
    FUserRepo.Save(NewUser);
  finally
    NewUser.Free;
  end;
end;

end.
```

### 4. Implement the Repository (Infrastructure) / การทำ Repository ในระดับโครงสร้าง
This layer knows about SQL database connection, queries, and file access.

```pascal
unit uSqlUserRepository;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, sqldb, uUserEntity, uCreateUserUseCase;

type
  TSqlUserRepository = class(TInterfacedObject, IUserRepository)
  private
    FQuery: TSQLQuery;
  public
    constructor Create(AQuery: TSQLQuery);
    procedure Save(AUser: TUser);
    function FindByEmail(const AEmail: string): TUser;
  end;

implementation

constructor TSqlUserRepository.Create(AQuery: TSQLQuery);
begin
  FQuery := AQuery;
end;

procedure TSqlUserRepository.Save(AUser: TUser);
begin
  FQuery.SQL.Text := 'INSERT INTO users (username, email) VALUES (:username, :email)';
  FQuery.ParamByName('username').AsString := AUser.Username;
  FQuery.ParamByName('email').AsString := AUser.Email;
  FQuery.ExecSQL;
end;

function TSqlUserRepository.FindByEmail(const AEmail: string): TUser;
begin
  FQuery.SQL.Text := 'SELECT id, username, email FROM users WHERE email = :email LIMIT 1';
  FQuery.ParamByName('email').AsString := AEmail;
  FQuery.Open;
  try
    if FQuery.EOF then
      Result := nil
    else
      Result := TUser.Create(
        FQuery.FieldByName('id').AsInteger,
        FQuery.FieldByName('username').AsString,
        FQuery.FieldByName('email').AsString
      );
  finally
    FQuery.Close;
  end;
end;

end.
```

### 5. Wiring in the Lazarus Form (Presentation) / การเชื่อมต่อในหน้าต่างฟอร์ม Lazarus
```pascal
unit uMainForm;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls,
  sqldb, sqlite3conn,
  uCreateUserUseCase, uSqlUserRepository;

type
  TMainForm = class(TForm)
    btnCreateUser: TButton;
    edtUsername: TEdit;
    edtEmail: TEdit;
    SQLite3Connection1: TSQLite3Connection;
    SQLTransaction1: TSQLTransaction;
    SQLQuery1: TSQLQuery;
    procedure btnCreateUserClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
  private
    FUserRepository: IUserRepository;
    FCreateUserUseCase: TCreateUserUseCase;
  public
  end;

var
  MainForm: TMainForm;

implementation

{$R *.lfm}

procedure TMainForm.FormCreate(Sender: TObject);
begin
  // Dependency Injection setup
  FUserRepository := TSqlUserRepository.Create(SQLQuery1);
  FCreateUserUseCase := TCreateUserUseCase.Create(FUserRepository);
end;

procedure TMainForm.btnCreateUserClick(Sender: TObject);
begin
  try
    FCreateUserUseCase.Execute(edtUsername.Text, edtEmail.Text);
    ShowMessage('User created successfully!');
    SQLTransaction1.Commit;
  except
    on E: Exception do
    begin
      SQLTransaction1.Rollback;
      ShowMessage('Error: ' + E.Message);
    end;
  end;
end;

end.
```

---

## Constraints / ข้อจำกัด
- **Dependency Rule**: Outermost layers (UI, DB) point inward to Domain. Business logic units must never references UI units (`Forms`, `Dialogs`, etc.).
- **Object Lifecycle**: Take extra care when instantiating entities or interactor objects. Always use `try...finally` block to free memory on Windows to prevent memory leaks (`heaptrc` is highly recommended during development).
- **Interface Reference Counting**: Objects implementing interfaces (like `TInterfacedObject`) are reference counted. Do NOT manually free them using `.Free` if they are referred via an interface variable, as this causes Access Violation (AV) errors.

## Expected Output / ผลลัพธ์ที่คาดหวัง
A modular Lazarus application codebase where logic can be tested entirely in console tests without loading LCL libraries, and databases can be switched simply by swapping the class implementing the repository interface.

---

## Prompting Guidelines / แนวทางการตั้งคำถาม (Gemini/Anti-Gravity)
Use this prompt to separate business logic from Lazarus Forms:
```text
Please refactor the following Lazarus form unit into a Clean Architecture model.
Identify the core domain rules and extract them into a separate domain class with NO LCL references.
Provide an interface for database access (Repository pattern) and show how to inject it into the Use Case.
```

## Gemini Model Recommendation / คำแนะนำโมเดล Gemini
- **Gemini 1.5 Pro / Gemini 2.0 Pro**: Required to plan clean boundaries, draw design pattern classes, and configure proper inversion of control.
- **Gemini 1.5 Flash / Gemini 2.0 Flash**: Use for generating simple data repositories (e.g. SQLite connection implementations) once the interfaces are established.

## Verification & Test Cases / วิธีตรวจสอบและกรณีทดสอบ
Validate that your business logic has no visual GUI dependencies:
1. Create an FPCUnit test case that instantiates the Use Case object directly.
2. Pass a mock database gateway that returns fixed entities in-memory.
3. Verify that all rules (validation, math calculations) execute correctly and can be tested without launching any Windows Form GUI.
