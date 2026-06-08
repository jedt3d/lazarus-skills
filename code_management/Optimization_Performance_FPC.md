# Skill: FPC Code Optimization / การเพิ่มประสิทธิภาพโค้ด Free Pascal

**Description / คำอธิบาย**: Tuning Free Pascal Compiler flags, optimizing string assignments, handling allocations efficiently, and using smart linking to build fast and compact Windows applications. / การตั้งค่าความสามารถในการคอมไพล์ของ FPC ปรับแต่งการใช้สายอักขระ (Strings) การจัดการหน่วยความจำ และใช้เทคนิค Smart Linking เพื่อผลิตแอปพลิเคชันที่รันเร็วและมีขนาดไฟล์เล็กกะทัดรัด

---

## Purpose / วัตถุประสงค์
To optimize Object Pascal applications for speed and size by utilizing compiler optimizations, avoiding expensive heap allocations, and configuring target output options correctly on Windows.

เพื่อพัฒนาแอปพลิเคชันให้เร็วที่สุดและลดขนาดไฟล์ให้เหมาะสมที่สุด โดยใช้ความสามารถในการปรับประสิทธิภาพของคอมไพเลอร์ FPC หลีกเลี่ยงค่าการคำนวณ RAM ที่ฟุ่มเฟือย และปรับขนาดโปรแกรมอย่างถูกวิธี

## When to Use / ควรใช้เมื่อใด
- When preparing the application for deployment/production release.
- When processing massive string files, parsing large XML/JSON data, or running loops with heavy mathematical equations.
- When executable file size needs to be minimized for portability.
- เมื่อเตรียมออกแอปพลิเคชันเวอร์ชันใช้งานจริง (Release / Production version)
- เมื่อต้องประมวลผลสตริงขนาดใหญ่ อ่านเขียนไฟล์บ่อยครั้ง หรือประมวลผลในลูปที่ทำงานซ้ำสูง
- เมื่อต้องการบีบอัดให้ตัวไฟล์ติดตั้ง `.exe` ปลายทางมีขนาดเล็กที่สุด

---

## Procedure / ขั้นตอนการปฏิบัติ

### 1. Configure Release Build Options / ตั้งค่าโปรแกรมสำหรับการเผยแพร่จริง
To optimize compilation output, configure a separate "Release" mode in Lazarus:
1. Go to **Project -> Project Options -> Compiler Options**.
2. Click **Build Modes** at the top, create a new mode named `Release`.
3. Under **Optimization**:
   - Set Optimization Level to **Level 2 (-O2)** (safe, default speed-up) or **Level 3 (-O3)** (aggressive loop optimization).
   - Check **Generate smaller code** if size is preferred over raw speed.
4. Under **Code Generation**:
   - Check **Smart Linkable** (`-CX`).
5. Under **Linking**:
   - Check **Link smart** (`-XX`).
   - Check **Strip symbols from executable** (`-Xs`). This removes all debug tables, reducing file size by 70-80% (e.g., from 30MB to 4MB).

1. ไปที่เมนู **Compiler Options** ของโปรเจกต์
2. เพิ่มโหมด **Build Modes** ชื่อ `Release`
3. ในหัวข้อ **Optimization** เลือกความเร็วระดับ **Level 2** หรือ **Level 3**
4. ในหัวข้อ **Linking** เลือก **Link Smart** และติ๊กเปิด **Strip symbols** เพื่อลบชุดวิเคราะห์ทิ้ง ทำให้โปรเจกต์กะทัดรัดขึ้นกว่าเดิมมาก

### 2. Optimizing String Manipulations / การใช้งานสตริงให้รวดเร็ว
FPC managed strings (`AnsiString`) are reference-counted, but dynamic creation or concatenation inside loops triggers expensive allocations:

- **Anti-pattern**: Creating string copies continuously.
  ```pascal
  // Slow: concatenates string inside a loop causing multiple memory re-allocations
  var
    i: Integer;
    ResultStr: string = '';
  begin
    for i := 1 to 10000 do
      ResultStr := ResultStr + 'data_' + IntToStr(i) + ';';
  end;
  ```

- **Optimized approach**: Use `TStringBuilder` (from `SysUtils`) or pre-allocate using `SetLength`:
  ```pascal
  uses SysUtils;
  var
    i: Integer;
    SB: TStringBuilder;
    FinalResult: string;
  begin
    SB := TStringBuilder.Create;
    try
      for i := 1 to 10000 do
      begin
        SB.Append('data_');
        SB.Append(i);
        SB.Append(';');
      end;
      FinalResult := SB.ToString;
    finally
      SB.Free;
    end;
  end;
  ```

### 3. Avoiding Unnecessary Copies (const and var parameters) / หลีกเลี่ยงการคัดลอกข้อมูลซ้ำซ้อน
When passing strings or records to functions, FPC increments the reference count or copies the data. Pass them as `const` or `var` if the values are not modified inside the function:

```pascal
// Slow: increments reference count and copies string value
function ProcessData(AInput: string): Boolean;

// Fast: passes the reference pointer directly without copying overhead
function ProcessData(const AInput: string): Boolean;
```

---

## Constraints / ข้อจำกัด
- **No Debugging in Release**: Running a stripped `-Xs` executable will not yield line numbers or variable evaluations during debugging. Always switch back to `Debug` mode when writing/fixing code.
- **Over-Optimization Hazards**: Level 3 optimization (`-O3`) performs code loop changes and inline procedures. While generally stable, test your application thoroughly to verify that compiler optimizations do not alter specific timing-sensitive loops.

## Expected Output / ผลลัพธ์ที่คาดหวัง
A highly optimized Windows executable that has a minimal disk footprint, loads faster, and handles memory operations efficiently.

---

## Prompting Guidelines / แนวทางการตั้งคำถาม (Gemini/Anti-Gravity)
Use this prompt to optimize string concatenations and loops:
```text
Write a performance-optimized Object Pascal routine.
Explain why using TStringBuilder is faster than standard string concatenations in loops.
Show how to use inlining, compiler flags (-O3), and minimize heap allocations to maximize throughput on Windows.
```

## Gemini Model Recommendation / คำแนะนำโมเดล Gemini
- **Gemini 1.5 Pro / Gemini 2.0 Pro**: Essential for low-level memory optimizations, analyzing assembly output, and tuning heap allocations.
- **Gemini 1.5 Flash / Gemini 2.0 Flash**: Use for applying basic coding patterns like pre-allocating arrays and avoiding redundant copy operations.

## Verification & Test Cases / วิธีตรวจสอบและกรณีทดสอบ
1. Write a micro-benchmark using `TStopwatch` (from `Diagnostics` unit).
2. Run 100,000 string concatenations comparing standard operators vs `TStringBuilder`.
3. Assert that the execution time of `TStringBuilder` is significantly shorter.
