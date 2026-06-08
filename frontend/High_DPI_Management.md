# Skill: High DPI Management / การจัดการระบบ High-DPI

**Description / คำอธิบาย**: Best practices and configurations for building crisp, high-resolution and multi-monitor DPI aware applications on Windows 10/11 using Lazarus IDE. / วิธีตั้งค่าและเขียนโค้ดสำหรับแอปพลิเคชันที่รองรับหน้าจอความละเอียดสูง (Hi-DPI) และจอภาพหลายตัวบน Windows 10/11 ให้แสดงผลคมชัด ไม่เบลอ

---

## Purpose / วัตถุประสงค์
To master the configuration, manifest settings, and coordinate scaling methods necessary for LCL applications to scale cleanly across systems with different DPI scales (96 PPI, 120 PPI, 144 PPI, etc.) without blurriness or visual clipping.

เพื่อให้สามารถตั้งค่าแอปพลิเคชัน LCL, กำหนดรายละเอียด Manifest และเขียนสเกลพิกัดการวาดภาพลงบน Canvas ให้รองรับการปรับระดับความละเอียดสูง (High-DPI) ของระบบปฏิบัติการ Windows ได้อย่างถูกต้องและคมชัด

---

## Technical Core Concepts / หัวใจสำคัญทางเทคนิค

### 1. Project Manifest Configuration (.lpi) / การตั้งค่าระดับโปรเจกต์
Modern Windows versions (10, 11) support **Per-Monitor V2 (PMv2)** DPI scaling. This ensures the operating system notifies the application dynamically when dragged between monitors with different scales.

To enable this in Lazarus:
1. Go to **Project Options -> Application**.
2. Enable **Use manifest resource to enable themes**.
3. Set **DPI awareness** to **True (Per-Monitor v2)**.
4. Enable **Use LCL scaling (Hi-DPI)**.

In the `.lpi` file, this corresponds to:
```xml
<UseXPManifest Value="True"/>
<XPManifest>
  <DpiAware Value="True/PM_V2"/>
  <UseLCLscaling Value="True"/>
</XPManifest>
```

### 2. Application-Level Scaling / การเปิดใช้ที่ระดับโปรแกรม
In the main project file (`.lpr`), `Application.Scaled := True;` must be called before initialization. This triggers LCL to scale font heights and control positions based on runtime PPI.

```pascal
begin
  RequireDerivedFormResource := True;
  Application.Scaled := True; // MUST be before Application.Initialize
  Application.Initialize;
  Application.CreateForm(TMainForm, MainForm);
  Application.Run;
end.
```

### 3. Designer Guidelines / ข้อกำหนดขณะออกแบบ UI
- **Design in 96 DPI**: Always design your forms under a standard 96 PPI environment (100% Windows scaling). Designing in High DPI mode directly will save form coordinates at higher PPI values, leading to display inconsistencies when run on standard DPI screens.
- **Form Scaling Property**: Keep `Scaled := True` (default) on all form instances.

### 4. Dynamic Canvas Scaling / การคำนวณและวัดขนาดบน Canvas
If you use custom graphic rendering via `TPaintBox` or form `OnPaint` events, raw hardcoded pixel coordinates (e.g. `Canvas.Rectangle(10, 10, 100, 100)`) will remain static and look tiny on high PPI screens. You must scale coordinate parameters dynamically.

#### Scaling Helper Function:
```pascal
function TCreditCardForm.Scale(AVal: Integer): Integer;
begin
  // PixelsPerInch is the active runtime DPI, design-time baseline is 96
  Result := (AVal * Self.PixelsPerInch) div 96;
end;
```

#### Before Scaling (Blurry/Tiny on 4K):
```pascal
Canvas.RoundRect(20, 10, 240, 140, 10, 10);
```

#### After Scaling (Crisp & Perfectly Sized on all screens):
```pascal
Canvas.RoundRect(Scale(20), Scale(10), Scale(240), Scale(140), Scale(10), Scale(10));
```

---

## Constraints / ข้อจำกัด
- Do not mix hardcoded pixel additions and scaled values (e.g. `Scale(20) + 10` should be `Scale(20) + Scale(10)` or `Scale(30)`).
- Images inside `TImage` will become blurry if stretched. Use SVG-based rendering or multi-resolution `TImageList` structures.

## Expected Output / ผลลัพธ์ที่คาดหวัง
All visual controls, window borders, inner buttons, fonts, and custom graphic canvas structures resize proportionally and remain crisp across multiple displays with varying Windows scaling values.
