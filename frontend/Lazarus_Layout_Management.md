# Skill: Lazarus Layout Management / การจัดการเลย์เอาต์หน้าจอใน Lazarus

**Description / คำอธิบาย**: Designing, implementing, and optimizing layout managers in Lazarus LCL applications. Resolving infinite sizing recursion and managing `.lfm` visual designer assets. / การออกแบบ พัฒนา และปรับแต่งตัวจัดการเลย์เอาต์ (Layout Managers) ในแอปพลิเคชัน LCL ของ Lazarus การแก้ปัญหาวงจรคำนวณขนาดซ้ำซ้อน และการจัดการไฟล์ทรัพยากรหน้าจอ (.lfm) ให้ทำงานร่วมกับ IDE ได้สมบูรณ์

---

## Purpose / วัตถุประสงค์
To construct custom grid or layout containers (such as JGoodies Forms Layout) in LCL, manage visual properties dynamically, integrate them cleanly with the Lazarus Form Designer (using `.pas` and `.lfm` pairing), and avoid common layout runtime crashes.

เพื่อจัดทำระบบคอนเทนเนอร์จัดตำแหน่งแบบกำหนดเอง (เช่น JGoodies Forms Layout) จัดการคุณสมบัติแสดงผลแบบไดนามิก เชื่อมต่อกับ Lazarus Form Designer (ด้วยไฟล์คู่ .pas + .lfm) และป้องกันข้อผิดพลาดวงจรประมวลผลขนาดวนซ้ำขณะโปรแกรมทำงาน

---

## When to Use / ควรใช้เมื่อใด
- When building custom container components (inheriting from `TWinControl` or `TCustomPanel`) that position children programmatically.
- When organizing complex forms with strict alignment rules that standard LCL Anchors and Aligns cannot satisfy.
- เมื่อต้องการสร้างคอมโพเนนต์เก็บคอนโทรลลูกที่มีระบบจัดตำแหน่งเฉพาะตัว (สืบทอดจาก `TWinControl` หรือ `TCustomPanel`)
- เมื่อจัดวางคอนโทรลหน้าจอที่มีความซับซ้อนสูง ซึ่งระบบ Anchors หรือ Align พื้นฐานไม่เพียงพอ

---

## Procedure / ขั้นตอนการปฏิบัติ

### 1. Designing a Custom Layout Container / การออกแบบคอนเทนเนอร์เลย์เอาต์เฉพาะตัว
Inherit from `TCustomPanel` to gain parent-child control, standard backgrounds, and border properties. Override the `AlignControls` method to calculate cell bounds and position children.

สืบทอดคุณสมบัติจาก `TCustomPanel` เพื่อใช้ประโยชน์จากความสามารถในการเก็บคอนโทรลลูก ขอบ และพื้นหลัง จากนั้นให้ override เมธอด `AlignControls` เพื่อใช้สำหรับคำนวณพิกัดและวาดตำแหน่งคอนโทรลลูก

```pascal
unit uMyLayout;

{$mode objfpc}{$H+}
{$scopedenums on}

interface

uses
  Classes, SysUtils, Controls, ExtCtrls, Types;

type
  TMyLayout = class(TCustomPanel)
  private
    FIsAligning: Boolean; // Re-entrancy guard flag
  protected
    procedure AlignControls(AControl: TControl; var ARect: TRect); override;
  public
    constructor Create(AOwner: TComponent); override;
  end;

implementation

constructor TMyLayout.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FIsAligning := False;
end;
```

---

### 2. Preventing Re-entrancy & ChangeBounds Loops / การป้องกันวงจรรันไม่สิ้นสุด
Every call to `SetBounds` inside `AlignControls` might trigger a parent layout update, which calls `AlignControls` again. To prevent stack overflow and infinite loops:
1.  **Re-entrancy Guard**: Use a boolean flag `FIsAligning` to exit `AlignControls` immediately if it's already running.
2.  **Collection Updates Guard**: Ensure your custom collections or constraints do not trigger `Realign` while `FIsAligning` is active.
3.  **Disable AutoSize**: Set `AutoSize := False` on any child controls that are sized by your layout manager. If `AutoSize` is `True`, the child control will fight your layout engine's sizes, causing a `ChangeBounds loop detected` crash.

การเรียกใช้ `SetBounds` ภายในเมธอด `AlignControls` อาจทำให้ระบบส่งสัญญาณจัดตำแหน่งใหม่ ส่งผลให้เมธอดถูกเรียกซ้ำเรื่อยๆ จนเกิดข้อผิดพลาด Stack Overflow หรือ ChangeBounds Loops วิธีป้องกันคือ:
1.  **ตัวป้องกันการเข้าประมวลผลซ้อน (Re-entrancy Guard)**: ใช้แฟล็ก `FIsAligning` เพื่อกั้นไม่ให้ทำงานซ้อนกัน
2.  **ป้องกันคอลเลกชันแจ้งอัพเดต**: ตรวจสอบไม่ให้คอลเลกชันสั่ง `Realign` หากหน้าจออยู่ระหว่างกระบวนการขยายขนาด
3.  **ปิดตัวช่วยขยายขนาดอัตโนมัติ (Disable AutoSize)**: กำหนดให้คอนโทรลลูกที่ถูกคำนวณขนาดโดยเลย์เอาต์มีค่า `AutoSize := False` เพื่อไม่ให้ตัวคอนโทรลลูกและตัวเลย์เอาต์แย่งกันกำหนดขนาด

```pascal
procedure TMyLayout.AlignControls(AControl: TControl; var ARect: TRect);
var
  I: Integer;
  Child: TControl;
  TargetLeft, TargetTop, TargetWidth, TargetHeight: Integer;
begin
  // 1. Check if we are already aligning to prevent infinite recursion
  if FIsAligning then Exit;
  
  FIsAligning := True;
  try
    for I := 0 to ControlCount - 1 do
    begin
      Child := Controls[I];
      if Child = nil then Continue;
      
      // CRITICAL: Disable AutoSize on managed controls to avoid ChangeBounds loop
      if Child.AutoSize then
        Child.AutoSize := False;
        
      // Calculate target coordinates based on your layout spec...
      TargetLeft := ARect.Left + 10;
      TargetTop := ARect.Top + I * 30;
      TargetWidth := ARect.Width - 20;
      TargetHeight := 25;
      
      // Set bounds (only triggers layout if bounds changed)
      Child.SetBounds(TargetLeft, TargetTop, TargetWidth, TargetHeight);
    end;
  finally
    FIsAligning := False;
  end;
end;
```

---

### 3. Visual Designer Integration (.lfm) / การทำโปรเจกต์ที่สลับดูหน้าออกแบบได้
To make forms editable in the Lazarus IDE (so the user can press **F12** to view the form designer), separate the visual properties into a `.lfm` resource file:
*   Declare all visual controls under the `published` section in the form class definition.
*   **First Class Declaration Rule**: Ensure the Form class (e.g., `TEmployeeForm = class(TForm)`) is the **very first class** declared in the unit's `type` block. If helper classes are declared before it, the IDE's Form Designer fails to load and throws LFM publishing errors. Use forward declarations for helper classes if they are needed before the form class declaration.
*   Link the resource in the implementation using `{$R *.lfm}`.
*   Set `RequireDerivedFormResource := True;` in the `.lpr` program entry to ensure it loads cleanly.

เพื่อจัดหน้าต่างให้สามารถเปิดดูผ่านเครื่องมือวาดจอของ Lazarus IDE (กดปุ่ม **F12**) ได้สำเร็จ ให้แยกคุณสมบัติทางด้านภาพเก็บไว้ในไฟล์คู่หูที่เป็นนามสกุล `.lfm` เสมอ:
*   ประกาศตัวแปรคอนโทรลหน้าจอทั้งหมดไว้ในส่วน `published` ของคลาส Form
*   **กฎการประกาศคลาสแรก**: ต้องให้คลาส Form (เช่น `TEmployeeForm = class(TForm)`) เป็นคลาสแรกที่ประกาศในส่วน `type` ของยูนิต หากประกาศคลาสช่วยเหลืออื่นๆ ก่อนคลาสฟอร์ม เครื่องมืออกแบบ (Form Designer) จะโหลดไม่ผ่านและแสดงข้อผิดพลาด LFM ว่าคอมโพเนนต์ไม่ได้ถูก published ให้ใช้คำสั่งประกาศคลาสล่วงหน้า (Forward Declaration) สำหรับคลาสช่วยเหลือ
*   ดึงทรัพยากรมาทำงานผ่านคำสั่ง `{$R *.lfm}` ในส่วน implementation
*   ระบุคำสั่ง `RequireDerivedFormResource := True;` ในไฟล์ `.lpr` เพื่อบังคับให้อ่านค่าคุณสมบัติจากไฟล์ .lfm

---

## Constraints / ข้อจำกัด
- **Design-time Active Code**: Code in `AlignControls` is executed actively inside the Lazarus IDE during design-time. Ensure it handles unassigned pointers, unconfigured properties, or zero widths/heights safely without throwing exceptions that crash the IDE.
- **Design-Time `csLoading` Guard**: When syncing controls automatically with constraint collections inside `AlignControls`, wrap the sync loop in `if not (csLoading in ComponentState) then`. During LFM loading, parent-child relations are bound before collection references are resolved. Syncing during `csLoading` causes duplicate collection items, corrupting the designer state and breaking F12 form pairing.
- **IDE Rebuilding**: Statically installed package code is built directly into the Lazarus executable (`lazarus.exe`). If you modify package sources (like the layout manager code), you must rebuild the IDE (using `lazbuild --build-ide`) for the designer to use the updated logic.
- **AutoSize Override**: If a control has `AutoSize = True`, its preferred size must be calculated by calling `GetPreferredSize(W, H)` rather than reading `Width` or `Height` directly, as their current dimensions might be out-of-date during layout calculation.
- **Runtime Class Registration**: Standard components placed inside layout containers must have their custom container classes (like `TJgdFormLayout`) registered with the FPC streaming system using `RegisterClass` in the unit's `initialization` block. Otherwise, the runtime loader throws `EClassNotFound` when loading the form.
- **Inherit from Concrete Classes**: Inherit custom layout panels from concrete classes like `TPanel` rather than `TCustomPanel` if they need to support standard panel properties (such as `BevelOuter`, `TabOrder`, `ParentBackground`) inside the `.lfm` definition. This automatically publishes all standard layout options, preventing `Unknown property` crashes.


## Expected Output / ผลลัพธ์ที่คาดหวัง
A custom layout engine component that arranges widgets dynamically and supports the standard Lazarus **F12** designer toggle cleanly, showing no `ChangeBounds` loop errors.

---

## Verification & Test Cases / วิธีตรวจสอบและกรณีทดสอบ
1. Compile the component package and ensure it registers correctly on the palette.
2. Build an LCL project using `.pas` + `.lfm` resource pair. Open the project in the IDE, press **F12** to verify the visual designer opens with your custom layout panel, drag and drop components, and resize the form at runtime to confirm stable positioning without layout loops.
