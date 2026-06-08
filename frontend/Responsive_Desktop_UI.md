# Skill: Responsive Desktop UI / การออกแบบ UI ที่ยืดหยุ่น

**Description / คำอธิบาย**: Utilizing LCL layout controls, Anchors, Align, and panels (TFlowPanel, TGridPanel) to design responsive desktop user interfaces that adapt to resize and scaling on Windows. / การใช้คุณสมบัติ Anchors, Align และคอนโทรลควบคุมเลย์เอาต์ (TFlowPanel, TGridPanel) ในการจัดวางส่วนต่อประสานให้ยืดหยุ่น ปรับรูปร่างได้ถูกต้องตามขนาดหน้าต่างและหน้าจอคอมพิวเตอร์ที่เปลี่ยนไป

---

## Purpose / วัตถุประสงค์
To construct desktop windows and dialogs that resize correctly, expand, or adjust child controls logically, avoiding static layouts with hardcoded coordinates that clip text or look broken when scaled.

เพื่อออกแบบและจัดทำระบบจัดวางองค์ประกอบปุ่มกด ฟิลด์กรอกข้อความ และตารางข้อมูลให้ยืดหยุ่นตามการย่อขยายหน้าต่างโปรแกรม หลีกเลี่ยงเลย์เอาต์แบบตรึงตำแหน่งตายตัว (Static Coordinates) ซึ่งมักเจอปัญหาตัวอักษรล้นหลุดขอบหน้าจอ

## When to Use / ควรใช้เมื่อใด
- When building forms that are resizable by the user.
- When designing applications that must look uniform on different Windows screen resolutions and aspect ratios.
- When creating complex panels with dynamic content or hidden panels.
- เมื่อต้องการสร้างหน้าต่างฟอร์มที่อนุญาตให้ผู้ใช้ย่อขยายหน้าต่างได้อิสระ
- เมื่อออกแบบหน้าจอระบบที่ต้องการให้สัดส่วนสวยงามเท่ากันในทุกๆ จอภาพคอมพิวเตอร์และสัดส่วนจอ (Aspect Ratio) ที่ต่างกัน
- เมื่อต้องซ่อนหรือแสดงแถบเมนูด้านข้าง (Collapsible panels) แบบไดนามิก

---

## Procedure / ขั้นตอนการปฏิบัติ

### 1. Control Alignment (Align Property) / การตั้งค่าคุณสมบัติ Align
Use `Align` to attach controls to the outer borders of parent forms or panels.
- `alTop`: Extends control horizontally, docks at top (e.g., Toolbars).
- `alBottom`: Docks at bottom (e.g., Status bar).
- `alLeft` / `alRight`: Docks at side (e.g., Sidebar menus).
- `alClient`: Fills the remaining central space.
- `alNone`: Control floats freely (falls back to manual positioning).

ใช้คุณสมบัติ `Align` ยึดเกาะด้านข้างตัวควบคุมแม่:
- `alTop`: ยืดแนวนอน ติดขอบบน (เช่น แถบเครื่องมือ Toolbar)
- `alBottom`: ยืดแนวนอน ติดขอบล่าง (เช่น แถบสถานะ Status Bar)
- `alLeft` / `alRight`: ยืดแนวตั้ง ติดขอบซ้ายหรือขวา (เช่น เมนูข้าง)
- `alClient`: ขยายกินพื้นที่ว่างที่เหลืออยู่ตรงกลางทั้งหมด

```pascal
// Example: Creating a sidebar layout programmatically
procedure TMainForm.FormCreate(Sender: TObject);
var
  pnlSidebar: TPanel;
  pnlContent: TPanel;
  splitter: TSplitter;
begin
  pnlSidebar := TPanel.Create(Self);
  pnlSidebar.Parent := Self;
  pnlSidebar.Align := alLeft;
  pnlSidebar.Width := 150;
  
  // A splitter allows the user to resize the sidebar at runtime
  splitter := TSplitter.Create(Self);
  splitter.Parent := Self;
  splitter.Align := alLeft;

  pnlContent := TPanel.Create(Self);
  pnlContent.Parent := Self;
  pnlContent.Align := alClient; // Fills everything else
end;
```

### 2. Precise Positioning using Anchors / การยึดตำแหน่งด้วย Anchors
For controls that must maintain relative distance from form edges or from other sibling controls, use `Anchors` instead of `Align`.
- Go to the control properties in Object Inspector, expand `Anchors`.
- Set `akTop`, `akBottom`, `akLeft`, `akRight` (True or False).
- Example: To make an Edit box expand horizontally with the window, set `akLeft = True`, `akRight = True`, `akTop = True`, and `akBottom = False`.
- In Lazarus, use the **Anchor Editor** (Window -> Anchor Editor) for visual constraint relationships.

การจัดการระยะออฟเซตด้วย `Anchors` (ยึดติดขอบ):
- เปิดเมนู `Anchors` ในตัวตรวจสอบวัตถุ (Object Inspector)
- กำหนดค่า `akTop`, `akBottom`, `akLeft`, `akRight` (True/False)
- ตัวอย่างเช่น: หากต้องการให้ช่องอินพุตขยายขวาตามขนาดจอ ให้ตั้ง `akLeft = True` และ `akRight = True`

### 3. Grid & Flow Panel Layouts / การใช้ TGridPanel และ TFlowPanel
For dashboards, calculator-like grids, or wrap-around command panels:
- **TGridPanel**: Divides the layout into rows and columns (in percentage or pixel counts). Dropping a control into a cell auto-centers or stretches it within the cell boundaries.
- **TFlowPanel**: Places controls sequentially. When space runs out horizontally, it automatically wraps controls to the next line (like HTML inline-block elements).

การสร้างระบบเลย์เอาต์ขั้นสูง:
- **TGridPanel**: แบ่งช่องตารางแบบแถวและคอลัมน์ (กำหนดเป็นเปอร์เซ็นต์หรือพิกเซล) ช่วยจัดตารางปุ่ม เช่น เครื่องคิดเลขหรือ Dashboard
- **TFlowPanel**: วางวัตถุเรียงต่อกันไปเรื่อยๆ หากหมดพื้นที่แนวนอน จะปัดตกไปเริ่มบรรทัดใหม่ให้ทันที (เหมือน HTML Flow)

---

## Constraints / ข้อจำกัด
- **Alignment Conflicts**: Do not set `Align` and `Anchors` simultaneously on the same control, as this will lead to conflicting placement calculations and glitchy display logic.
- **Minimum Size Constraint**: Always set `Constraints.MinHeight` and `Constraints.MinWidth` on your form. This prevents users from shrinking the window to a tiny size where UI controls overlay and become unusable.
- **ChangeBounds Infinite Loops / ปัญหาวงจรรันขยายขนาดไม่สิ้นสุด**: Setting bounds (via `SetBounds`) on controls that have `AutoSize := True` (e.g. `TLabel`) inside a custom layout engine can lead to a `ChangeBounds loop detected` crash. The control fights the layout manager's size and resizes itself back, triggering infinite loops. Always set `AutoSize := False` on controls whose sizes are managed by a layout container.
- **Handle Recreation & Bulk Setup / การจัดเรียงซ้อนระหว่างเริ่มระบบ**: Avoid modifying layout properties or parent bindings dynamically in nested loops, as it triggers repeated alignments. Wrap all bulk creation and positioning blocks inside `DisableAlign` and `EnableAlign` on the parent layout control, and configure all control properties *before* setting their `Parent`:
  ```pascal
  ParentLayout.DisableAlign;
  try
    MyLabel := TLabel.Create(Self);
    MyLabel.Caption := 'Click';
    MyLabel.AutoSize := False;
    MyLabel.Parent := ParentLayout; // Set Parent LAST!
    
    // Set layout constraints
  finally
    ParentLayout.EnableAlign; // Align exactly once!
  end;
  ```

## Expected Output / ผลลัพธ์ที่คาดหวัง
A Lazarus form that handles resizing perfectly—where lists expand to take full space, labels stay centered, buttons remain anchored to their respective corners, and no components overlap.

---

## Prompting Guidelines / แนวทางการตั้งคำถาม (Gemini/Anti-Gravity)
Use this prompt to align LCL controls responsively:
```text
Write a Lazarus LCL layout using Anchors and Alignments.
Explain how to configure AnchorSide properties programmatically to position a button relative to an edit box.
Show how to use TFlowPanel and TGridPanel for dynamic resizing on Windows.
```

## Gemini Model Recommendation / คำแนะนำโมเดล Gemini
- **Gemini 1.5 Flash / Gemini 2.0 Flash**: Ideal for generating LCL layout positioning code and anchoring properties.
- **Gemini 1.5 Pro / Gemini 2.0 Pro**: Recommended for advanced dynamic layout scaling computations and custom resize handlers.

## Verification & Test Cases / วิธีตรวจสอบและกรณีทดสอบ
1. Verify that the form layouts scale properly when the form is resized at runtime.
2. Test that UIs render correctly on different screen resolutions.
