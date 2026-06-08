# Skill: LCL Fundamentals / พื้นฐาน Lazarus Component Library (LCL)

**Description / คำอธิบาย**: Understanding the architecture, lifecycle, and forms of the Lazarus Component Library (LCL) to build high-quality, High-DPI aware desktop applications on Windows. / ทำความเข้าใจสถาปัตยกรรม วงจรชีวิตของฟอร์ม และโครงสร้างทรัพยากรของ LCL ในการสร้างแอปพลิเคชันเดสก์ท็อปบนวินโดวส์ที่รองรับหน้าจอความละเอียดสูง (High-DPI)

---

## Purpose / วัตถุประสงค์
To master the core principles of LCL (the UI framework of Lazarus), including application initialization, forms creation, resource handling, and DPI scaling on modern Windows displays.

เพื่อศึกษาหัวใจหลักของ LCL (เฟรมเวิร์กจัดการส่วนติดต่อผู้ใช้ของ Lazarus) รวมถึงขั้นตอนการเปิดโปรแกรม การเปิด/ปิดหน้าต่างฟอร์ม การเชื่อมทรัพยากรแบบโมเดลข้อความ (.lfm) และการจัดขนาดหน้าจอให้คมชัดบนวินโดวส์

## When to Use / ควรใช้เมื่อใด
- For all Lazarus desktop visual applications on Windows.
- When configuring visual forms, controls, application setups, and high-resolution screen adaptations.
- เมื่อเริ่มพัฒนาโปรเจกต์เดสก์ท็อปแบบ GUI ทุกประเภทใน Lazarus บนระบบ Windows
- เมื่อต้องการจัดการหน้าต่างฟอร์ม วงจรเกิดดับของคอมโพเนนต์ และปรับโปรแกรมให้รองรับจอภาพ 4K/DPI สูง

---

## Procedure / ขั้นตอนการปฏิบัติ

### 1. Application Entry Point (.lpr) / ไฟล์ทางเข้าหลักโปรแกรม
A standard LCL application starts in the `.lpr` file, compiling resources and initializing the UI engine.

> [!WARNING]
> **Namespace Collision Warning / ระวังชื่อชนกัน**: The program name in the `.lpr` file (e.g., `program MyForm;`) must NOT match any global form variable name (e.g., `var MyForm: TMyForm;`) inside your units. Pascal shares a global namespace for modules and variables, and a collision will lead to a syntax compile error. Rename the program to `program MyFormApp;` or similar.

```pascal
program MyLCLApp;

{$mode objfpc}{$H+}

uses
  {$IFDEF UNIX}cthreads,{$ENDIF}
  Interfaces, // CRITICAL: This includes the Win32/Win64 widgetset manager
  Forms,
  uMainForm;

{$R *.res} // Links compiled resources (app icon, manifest)

begin
  RequireDerivedFormResource := True; // Validates that .lfm files match code classes
  Application.Scaled := True;         // Enables automatic High-DPI scaling on Windows
  Application.Initialize;             // Sets up widgetset and event queues
  Application.CreateForm(TMainForm, MainForm); // First created form becomes the main form
  Application.Run;                    // Starts the main application message loop
end.
```

### 2. Form Lifecycle Events / วงจรชีวิตการทำงานของ Form
Understand the exact sequence of events when a form is opened and closed:

```pascal
unit uMainForm;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs;

type
  TMainForm = class(TForm)
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure FormDestroy(Sender: TObject);
  end;

var
  MainForm: TMainForm;

implementation

{$R *.lfm} // Links form visual layout file

// 1. Creation: Good for configuring runtime variables, initializing pointers. DO NOT use MainForm global variable here.
procedure TMainForm.FormCreate(Sender: TObject);
begin
  // Use Self instead of MainForm
  Self.Caption := 'App Initialized';
end;

// 2. Visible: Form is about to be drawn. Good for setting focus or loading data.
procedure TMainForm.FormShow(Sender: TObject);
begin
end;

// 3. Activation: Form gains focus.
procedure TMainForm.FormActivate(Sender: TObject);
begin
end;

// 4. Closing validation: Asks user before closing.
procedure TMainForm.FormCloseQuery(Sender: TObject; var CanClose: Boolean);
begin
  if MessageDlg('Quit?', mtConfirmation, [mbYes, mbNo], 0) = mrYes then
    CanClose := True
  else
    CanClose := False;
end;

// 5. Close action: Determines how form is freed (caFree, caHide, caNone).
procedure TMainForm.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  CloseAction := caFree; // Destroys form instance and frees memory
end;

// 6. Destruction: Clean up allocated memory and external resources.
procedure TMainForm.FormDestroy(Sender: TObject);
begin
end;

end.
```

### 3. Visual Layout Resource (.lfm) / ทรัพยากรไฟล์เลย์เอาต์
LCL forms store visual designs in `.lfm` files, which are compiled into the binary. Do not modify `.lfm` directly unless fixing corrupt settings.

*   **Form Designer Integration / การเชื่อมกับเครื่องมือออกแบบ**: Lazarus links the `.pas` code file and `.lfm` visual resource file using the `{$R *.lfm}` directive inside the `implementation` section of the unit. This links them in the IDE, allowing developers to press **F12** to toggle instantly between the code editor and the visual Form Designer.
*   **Form Class Declaration Order / ลำดับการประกาศคลาสฟอร์ม**: The Lazarus IDE CodeTools parser matches the `.lfm` resource with the **first class declaration** it encounters in the `type` block of the interface section. If a helper class (e.g., `TEmployee = class`) is declared *before* the form class (e.g., `TEmployeeForm = class(TForm)`), the Form Designer will fail to load, throwing LFM errors claiming components are not published or class not found. Always place the `TForm` descendant class first. Use forward declarations (`type THelperClass = class;`) if the form class needs to reference the helper class.
*   **Pure Code Forms / ข้อจำกัดการเขียน GUI ด้วยโค้ดอย่างเดียว**: If you write a form programmatically in code without a `.lfm` file, Lazarus will not be able to open it in the Form Designer. To maintain standard Lazarus IDE visual editor capabilities, always keep the `.pas` and `.lfm` pair together.

Example of a simple button layout inside `uMainForm.lfm`:
```
object MainForm: TMainForm
  Left = 320
  Height = 240
  Top = 150
  Width = 400
  Caption = 'My Application'
  ClientHeight = 240
  ClientWidth = 400
  OnCreate = FormCreate
  OnClose = FormClose
  object btnClickMe: TButton
    Left = 150
    Height = 25
    Top = 100
    Width = 100
    Caption = 'Click Me'
    OnClick = btnClickMeClick
  end
end
```

### 4. High-DPI Support on Windows / การรองรับ High-DPI
To prevent blurry fonts and tiny buttons on 4K/high-res screens:
1. Go to **Project -> Project Options -> Application**.
2. Check **Use manifest resource to enable themes**.
3. Under DPI awareness, select **True (Per-Monitor v2)**.
4. Keep `Application.Scaled := True` in your `.lpr` file.
5. Use `TImageList` with multiple resolutions or SVG icons.

---

## Constraints / ข้อจำกัด
- **Dangling Pointers**: When using `caFree` in `OnClose`, the global form variable (e.g. `MainForm`) is NOT set to `nil` automatically. Accessing it afterward will throw Access Violation. Set it to `nil` manually or use a controller.
- **Application.ProcessMessages**: Avoid using `Application.ProcessMessages` in loops to keep GUI responsive, as it can cause re-entry bugs and crashes. Use threads (`TThread`) instead.
- **DPI Scaling Coordinates**: In code, avoid hardcoding width and height values (like `Width := 300`). Use scale factors like `ScaleX(300)` or layout anchors to adapt to different display scales.

## Expected Output / ผลลัพธ์ที่คาดหวัง
A correctly structured Lazarus GUI project featuring responsive Windows DPI scaling, crisp design styling, and clean form lifecycle management.

---

## Prompting Guidelines / แนวทางการตั้งคำถาม (Gemini/Anti-Gravity)
Use this prompt to query LCL Form lifecycle rules:
```text
Explain the lifecycle sequence of a Lazarus TForm (Create, Show, Close, Destroy).
Show code exemplifying where to initialize memory and where to free it.
Show how to make the form DPI-aware (High-DPI Scaling) for modern Windows displays.
```

## Gemini Model Recommendation / คำแนะนำโมเดล Gemini
- **Gemini 1.5 Flash / Gemini 2.0 Flash**: Excellent for handling routine LCL properties, form events, and standard UI lifecycles.
- **Gemini 1.5 Pro / Gemini 2.0 Pro**: Recommended for debugging complex message flows, focus changes, or cross-platform LCL rendering issues.

## Verification & Test Cases / วิธีตรวจสอบและกรณีทดสอบ
1. Verify that `Application.Scaled := True;` is set.
2. Create a test form, open and close it, and check with heaptrc to ensure all allocated child objects are freed.
