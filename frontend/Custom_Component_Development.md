# Skill: Custom Component Development / การพัฒนาคอมโพเนนต์แบบกำหนดเอง

**Description / คำอธิบาย**: Designing, writing, packaging, and installing custom visual (TGraphicControl, TWinControl) and non-visual components into the Lazarus IDE palette. / การออกแบบ เขียน บรรจุแพ็กเกจ และติดตั้งคอมโพเนนต์แบบแสดงผลและไม่แสดงผล (Visual & Non-Visual Components) เข้าสู่แถบเครื่องมือของ Lazarus IDE

---

## Purpose / วัตถุประสงค์
To create custom reusable controls, expose their settings to the IDE's Object Inspector via `published` properties, package them into a `.lpk` file, and rebuild the Lazarus IDE to register the new component.

เพื่อสร้างคอมโพเนนต์หรือคอนโทรลไว้ใช้ซ้ำ นำเสนอค่าคอนฟิกให้สามารถปรับผ่านแถบ Object Inspector ใน IDE ด้วย `published` properties รวบรวมยูนิตเข้าแพ็กเกจ (.lpk) และคอมไพล์เพื่อติดตั้งเข้าเป็นแถบเครื่องมือมาตรฐานของ Lazarus

## When to Use / ควรใช้เมื่อใด
- When you need a specialized user interface control (e.g. customized charts, styled buttons, custom gauges) not available in standard LCL.
- When you want to bundle complex business services into a non-visual drag-and-drop component (e.g., specialized api clients).
- เมื่อต้องการสร้างคอนโทรลหน้าจอพิเศษ (เช่น ปุ่มกดลวดลายเฉพาะ, เกจวัด, ตารางแบบพิเศษ) ที่ไม่มีในคอมโพเนนต์หลัก
- เมื่อต้องการรวมตรรกะระบบให้ทำงานเบื้องหลังในรูปแบบกล่องไอคอนลากวาง (Non-Visual Component)

---

## Procedure / ขั้นตอนการปฏิบัติ

### 1. Base Class Selection / เลือกคลาสแม่ที่เหมาะสม
Choose the correct base class to inherit from:
- `TGraphicControl`: Visual control with no OS handle (uses less resource, painted by parent canvas). E.g., `TLabel`, `TShape`.
- `TCustomControl` / `TWinControl`: Visual control with an OS window handle (can receive keyboard focus, handle win32 events). E.g., `TButton`, `TEdit`.
- `TComponent`: Non-visual component that exists at design-time as an icon. E.g., `TTimer`.

เลือกคลาสแม่ที่จะสืบทอดคุณสมบัติ:
- `TGraphicControl`: คอนโทรลที่ไม่มี Handle ของระบบปฏิบัติการ (กินทรัพยากรต่ำ วาดบน Canvas ของหน้าต่างแม่) เช่น `TLabel`
- `TCustomControl` / `TWinControl`: คอนโทรลที่มี OS Window Handle (รับโฟกัสแป้นพิมพ์ได้ คุมหน้าต่างวินโดวส์ย่อยได้) เช่น `TButton`
- `TComponent`: คอมโพเนนต์ที่ทำงานเบื้องหลังและไม่ปรากฏรูปกายขณะโปรแกรมรัน เช่น `TTimer`

### 2. Writing the Component Code / การเขียนโค้ดคอมโพเนนต์
Create a new unit for your custom component. In this example, we create a simple colored indicator panel inheriting from `TGraphicControl`.

```pascal
unit uColorIndicator;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, Graphics;

type
  TColorIndicator = class(TGraphicControl)
  private
    FActiveColor: TColor;
    FInactiveColor: TColor;
    FIsActive: Boolean;
    procedure SetActiveColor(AValue: TColor);
    procedure SetInactiveColor(AValue: TColor);
    procedure SetIsActive(AValue: Boolean);
  protected
    // Overriding the Paint method to draw the control
    procedure Paint; override;
  public
    constructor Create(AOwner: TComponent); override;
  published
    // Expose properties to the Object Inspector
    property ActiveColor: TColor read FActiveColor write SetActiveColor default clGreen;
    property InactiveColor: TColor read FInactiveColor write SetInactiveColor default clRed;
    property IsActive: Boolean read FIsActive write SetIsActive default False;
    
    // Publish standard LCL properties
    property Align;
    property Anchors;
    property Visible;
    property OnClick;
  end;

procedure Register;

implementation

constructor TColorIndicator.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  // Set default dimensions and values
  Width := 50;
  Height := 50;
  FActiveColor := clGreen;
  FInactiveColor := clRed;
  FIsActive := False;
end;

procedure TColorIndicator.Paint;
var
  DrawColor: TColor;
begin
  inherited Paint;
  // Choose color based on active state
  if FIsActive then
    DrawColor := FActiveColor
  else
    DrawColor := FInactiveColor;

  Canvas.Brush.Color := DrawColor;
  Canvas.Brush.Style := bsSolid;
  Canvas.Pen.Color := clBlack;
  Canvas.Pen.Width := 2;
  
  // Draw a circle on the canvas
  Canvas.Ellipse(0, 0, Width, Height);
end;

procedure TColorIndicator.SetActiveColor(AValue: TColor);
begin
  if FActiveColor <> AValue then
  begin
    FActiveColor := AValue;
    Invalidate; // Force repaint of the control
  end;
end;

procedure TColorIndicator.SetInactiveColor(AValue: TColor);
begin
  if FInactiveColor <> AValue then
  begin
    FInactiveColor := AValue;
    Invalidate;
  end;
end;

procedure TColorIndicator.SetIsActive(AValue: Boolean);
begin
  if FIsActive <> AValue then
  begin
    FIsActive := AValue;
    Invalidate;
  end;
end;

procedure Register;
begin
  // Register component on the 'Samples' tab of the Component Palette
  RegisterComponents('Samples', [TColorIndicator]);
end;

end.
```

### 3. Creating and Installing the Package (.lpk) / จัดทำแพ็กเกจและติดตั้ง
1. In Lazarus, click **Package -> New Package**.
2. Save it as `ColorControls.lpk`.
3. In the Package Editor, click **Add -> Add Files** and select `uColorIndicator.pas`.
4. Make sure the file is registered with **Register unit** checked (so the `Register` procedure runs).
5. In Package Options, verify it requires **LCL** package.
6. Click **Compile** to verify.
7. Click **Use -> Install**. Lazarus will prompt you to rebuild the IDE. Click **Yes**.
8. The IDE will recompile and restart. You will find the `TColorIndicator` component in the **Samples** tab of your Component Palette.

---

## Constraints / ข้อจำกัด
- **Design-time vs Run-time state**: While designing inside the IDE, the code of the component is actively running. Ensure your paint method handles null parameters or empty states gracefully, otherwise it can cause the IDE to crash or draw incorrectly.
- **Published Properties Types**: Properties appearing in the Object Inspector must be of basic types, enums, sets, classes inheriting from `TPersistent`, or subcomponents. Standard records cannot be published.
- **Rebuilding IDE**: Lazarus is statically compiled. Adding a designtime package requires compiling a new IDE executable (`lazarus.exe`). Be sure you have write access to the Lazarus directory or compile a user-level IDE.
- **Package Compile vs IDE Link**: Treat these as two different checks. A package
  can compile cleanly and still fail when Lazarus rebuilds the IDE with that
  package installed. On recent macOS/Xcode Cocoa builds, the IDE relink can fail
  with `ld: malformed method list atom ... cocoawsextctrls.o`. In that case,
  first try rebuilding the IDE with the macOS linker workaround
  `lazbuild --build-ide=-k-ld_classic` before changing the component source.
  For repeatable project builds, keep the workaround in a target-scoped response
  file:
  ```text
  #ifdef darwin
  -k-ld_classic
  #endif
  ```
- **Register the Package Path You Actually Build**: When multiple working copies
  exist, verify the package link points to the same checkout you are editing.
  `lazbuild --add-package-link /absolute/path/to/package.lpk` registers a package
  link; the package path is passed as the next argument, not necessarily with an
  equals form.
- **Runtime Class Registration / การลงทะเบียนคลาสขณะทำงาน**: Any custom component placed on a form in the visual designer must be registered with the FPC streaming system at runtime using `RegisterClass(TMyComponent)` inside the unit's `initialization` block. If omitted, the compiled binary will crash at startup with `EClassNotFound: Class "TMyComponent" not found` when loading the form's `.lfm` resource.
- **TCustom vs Concrete Class Inheritance / การสืบทอดจากคลาส Custom หรือคลาสจริง**: Inheriting from `TCustomPanel` or `TCustomControl` hides all standard properties (declaring them `protected`). If you use standard properties like `BevelOuter`, `TabOrder`, or `ParentBackground` in the LFM without explicitly publishing them, the loader crashes with `Unknown property X`. Inheriting from concrete classes (like `TPanel` or `TEdit`) automatically publishes all standard properties.

## Expected Output / ผลลัพธ์ที่คาดหวัง
A custom visual control successfully registered on the Lazarus Component Palette, whose properties (like `IsActive` and `ActiveColor`) can be manipulated directly in the Object Inspector and rendered in real-time.

---

## Prompting Guidelines / แนวทางการตั้งคำถาม (Gemini/Anti-Gravity)
Use this prompt to design custom LCL controls:
```text
Write a custom TGraphicControl descendant in Object Pascal.
Include published properties for the Object Inspector and override the Paint method to draw custom shapes on the canvas.
Show the Register procedure to install it into the Component Palette.
```

## Gemini Model Recommendation / คำแนะนำโมเดล Gemini
- **Gemini 1.5 Pro / Gemini 2.0 Pro**: Recommended due to package dependency rules, IDE integration design, and custom canvas GDI drawing states.
- **Gemini 1.5 Flash / Gemini 2.0 Flash**: Good for simple property listings and published variable declarations.

## Verification & Test Cases / วิธีตรวจสอบและกรณีทดสอบ
1. Compile the component package (`.lpk`) using `lazbuild` to verify it compiles without errors.
2. Install the package in the IDE, verify it appears on the Component Palette, and draw it on a form.
