# Skill: SOLID Design Principles in Object Pascal / หลักการออกแบบ SOLID ในภาษาอ็อบเจกต์ปาสคาล

**Description / คำอธิบาย**: Applying the five SOLID design principles in Object Pascal using interfaces, ensuring decoupling, modularity, and high testability in Lazarus applications. / การประยุกต์ใช้หลักการออกแบบ SOLID ห้าประการในภาษา Object Pascal โดยการใช้ Interfaces เพื่อช่วยให้การเขียนโค้ดแยกส่วนกันอย่างชัดเจน มีความยืดหยุ่น และทดสอบได้ง่ายบนระบบ Lazarus

---

## Purpose / วัตถุประสงค์
To construct clean, scalable, and decoupled Object Pascal codebases. By adopting SOLID, components can be modified or extended independently, unit tests can run via mock interfaces, and the desktop GUI is completely separated from backend business logic.

เพื่อสร้างระบบซอร์สโค้ด Object Pascal ที่สะอาด ขยายขนาดง่าย และไม่ยึดติดกันเกินไป (Decoupled) การใช้หลักการ SOLID จะช่วยให้แต่ละส่วนสามารถแก้ไขหรือขยายได้โดยไม่กระทบกัน สามารถเขียนยูนิตเทสแยกต่างหากได้ง่าย และหน้าจอ GUI จะแยกออกจากส่วนทำงานทางธุรกิจอย่างแท้จริง

## When to Use / ควรใช้เมื่อใด
- When building mid-to-large business logic layers in Lazarus desktop projects.
- When writing testable code that requires mocking databases or external services.
- When multiple developers are working on different layers of the same application.
- เมื่อต้องการสร้างเลเยอร์ตรรกะธุรกิจในโปรเจกต์ Lazarus ขนาดกลางถึงใหญ่
- เมื่อต้องการเขียนโค้ดที่รองรับการทดสอบระดับยูนิต และจำเป็นต้องจำลอง (Mock) ส่วนฐานข้อมูลหรือบริการภายนอก
- เมื่อต้องพัฒนาแอปพลิเคชันร่วมกันหลายคนในส่วนเลเยอร์ที่ต่างกัน

---

## Procedure / ขั้นตอนการปฏิบัติ

### 1. The 5 Principles in Object Pascal / หลักการทั้ง 5 ใน Object Pascal
- **Single Responsibility Principle (SRP)**: A class/unit should have only one reason to change. Separate UI logic from business calculations.
- **Open/Closed Principle (OCP)**: Classes should be open for extension but closed for modification. Use virtual methods or interface implementations instead of modifying existing classes.
- **Liskov Substitution Principle (LSP)**: Derived classes must be completely substitutable for their base classes. Do not violate parent class contracts.
- **Interface Segregation Principle (ISP)**: Clients should not be forced to depend on interfaces they do not use. Split large interfaces into smaller, cohesive ones.
- **Dependency Inversion Principle (DIP)**: Depend on abstractions (interfaces), not concretions. Inject dependencies through constructors.

### 2. Dependency Inversion using Pascal Interfaces / การทำ Dependency Inversion ด้วย Interfaces
Use COM-style interfaces (inheriting from `IInterface` and requiring a GUID) to enable decoupling.

```pascal
unit uServiceInterfaces;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  // Declare interface with a unique GUID (Ctrl+Shift+G in Lazarus to generate)
  IEmailService = interface
    ['{F4A7596C-77EA-4A2D-B6E3-CEFEAA12B7C8}']
    procedure SendEmail(const ATo, ASubject, ABody: string);
  end;

  // High-level module depending on abstraction
  TNotificationManager = class(TObject)
  private
    FEmailService: IEmailService; // Dependency injected via interface
  public
    constructor Create(AEmailService: IEmailService);
    procedure NotifyUser(const AUserEmail, AMessage: string);
  end;

implementation

constructor TNotificationManager.Create(AEmailService: IEmailService);
begin
  inherited Create;
  FEmailService := AEmailService;
end;

procedure TNotificationManager.NotifyUser(const AUserEmail, AMessage: string);
begin
  if AUserEmail <> '' then
    FEmailService.SendEmail(AUserEmail, 'System Alert', AMessage);
end;

end.
```

### 3. Implementing the Interface / การสืบทอดและทำงานจริงของ Interface
Inherit from `TInterfacedObject` to get automatic reference counting (COM-style).

```pascal
unit uSmtpEmailService;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, uServiceInterfaces;

type
  TSmtpEmailService = class(TInterfacedObject, IEmailService)
  public
    procedure SendEmail(const ATo, ASubject, ABody: string);
  end;

implementation

procedure TSmtpEmailService.SendEmail(const ATo, ASubject, ABody: string);
begin
  // Real implementation using an SMTP client library on Windows (e.g. Synapse, Indy)
  WriteLn('SMTP: Sending email to ', ATo, ' Subject: ', ASubject);
end;

end.
```

---

## Prompting Guidelines / แนวทางการตั้งคำถาม (Gemini/Anti-Gravity)
Use this prompt format to guide the AI model in refactoring tightly-coupled Pascal code into SOLID-compliant code:

```text
Please refactor the following Object Pascal unit to follow SOLID principles.
Ensure that:
1. Business logic is separated from GUI/LCL components (SRP).
2. Tight dependencies are replaced with interfaces (DIP).
3. The interface implementation descends from TInterfacedObject.
4. Add a unique GUID to all interface declarations.
5. All code is valid under {$mode objfpc}{$H+} syntax.

Code to Refactor:
[Insert your Pascal unit here]
```

---

## Gemini Model Recommendation / คำแนะนำโมเดล Gemini
- **For Designing Architecture & Refactoring (การออกแบบโครงสร้างและการปรับปรุงโค้ด)**: Use **Gemini 1.5 Pro** / **Gemini 2.0 Pro**. Decoupling code, creating interfaces, and designing dependency graphs require high reasoning capabilities.
- **For Generating Implementation Boilerplate (การเขียนโค้ดสืบทอดทั่วไป)**: Use **Gemini 1.5 Flash** / **Gemini 2.0 Flash**. Once the interfaces are defined, generating concrete classes (like SMTP mailers or SQL repositories) is routine and can be done quickly and cheaply with Flash.

---

## Verification & Test Cases / วิธีตรวจสอบและกรณีทดสอบ

### Test Case: Mocking for Unit Testing / กรณีทดสอบ: การจำลองการทำงานสำหรับการทำยูนิตเทส
To prove that the high-level manager is decoupled from the actual SMTP protocol, compile and run a test case where a Mock is injected.

```pascal
unit uNotificationTest;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry, uServiceInterfaces;

type
  // Mock service that does not send real emails
  TMockEmailService = class(TInterfacedObject, IEmailService)
  public
    WasCalled: Boolean;
    procedure SendEmail(const ATo, ASubject, ABody: string);
  end;

  TNotificationTest = class(TTestCase)
  published
    procedure TestNotifyUser;
  end;

implementation

procedure TMockEmailService.SendEmail(const ATo, ASubject, ABody: string);
begin
  WasCalled := True;
end;

procedure TNotificationTest.TestNotifyUser;
var
  Mock: IEmailService;
  Manager: TNotificationManager;
begin
  Mock := TMockEmailService.Create; // Reference counting starts
  Manager := TNotificationManager.Create(Mock);
  try
    Manager.NotifyUser("test@domain.com", "Hello World");
    AssertTrue('Email service should have been called', TMockEmailService(Mock).WasCalled);
  finally
    Manager.Free; // Manager does not free Mock; Mock is freed automatically when out of scope
  end;
end;

initialization
  RegisterTest(TNotificationTest);
end.
```

---

## Constraints / ข้อจำกัด
- **Interface Reference Counting Safety / ความปลอดภัยในการนับอ้างอิงของอินเทอร์เฟซ**:
  > [!WARNING]
  > Objects that implement interfaces and inherit from `TInterfacedObject` are reference counted. Do NOT manually call `Instance.Free` on these objects if you are using interface references, as this will result in immediate Access Violations (AV) or heap corruption when the reference count drops to zero. Let the compiler free them automatically.
  > 
  > ห้ามเรียกคำสั่ง `Instance.Free` บนออบเจกต์ที่สืบทอดมาจาก `TInterfacedObject` และถูกเรียกใช้งานผ่านตัวแปรอินเทอร์เฟซ เพราะตัวแปรประเภทนี้จัดการหน่วยความจำผ่าน Reference Counting อัตโนมัติ การสั่ง Free ด้วยมือจะทำให้เกิด Access Violation
- **Avoid Circular Interface Uses / หลีกเลี่ยงการ uses ยูนิตอินเทอร์เฟซวนลูป**: Put all shared interface definitions in a separate contract unit (`uServiceInterfaces`) to prevent circular dependencies in the interface section.

## Expected Output / ผลลัพธ์ที่คาดหวัง
A clean, modular desktop architecture where business services are fully abstract and testable independently of database tables or GUI dialog states.
