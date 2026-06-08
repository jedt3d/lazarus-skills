# Skill: Debugging & Diagnostics / การดีบักและตรวจวิเคราะห์

**Description / คำอธิบาย**: Utilizing Lazarus FpDebug, GDB, watches, call stack inspects, and the heaptrc tool to identify logical errors and trace memory leaks. / การประยุกต์ใช้งานเครื่องมือแกะรอย FpDebug, GDB, ตั้งค่าจุดพัก (Breakpoints), เฝ้าดูตัวแปร (Watches) และดักจับความเสียหายหน่วยความจำรั่วไหลด้วยฟังก์ชัน heaptrc ของ Free Pascal

---

## Purpose / วัตถุประสงค์
To master debugging techniques within the Lazarus IDE, diagnose application crashes, step through execution path, and find pointer leaks at program closure.

เพื่อสร้างทักษะในการเฝ้าระวัง ตรวจสอบ และแก้ไขข้อผิดพลาด (Debug) บนโปรแกรมเดสก์ท็อป โดยควบคุมผ่าน IDE แกะรอยความผิดปกติของตัวแปร และดักการคืนค่า RAM ที่ผิดปกติเมื่อสิ้นสุดโปรแกรม

## When to Use / ควรใช้เมื่อใด
- When tracking runtime errors, Access Violations (AV), or crash indicators on Windows.
- When inspecting variable states and object structures inside complex loops.
- When optimizing memory safety to guarantee zero memory leaks before releasing builds.
- เมื่อต้องการแก้ไขปัญหาความล้มเหลว (Crash) หรือ Access Violation (AV) ระหว่างรันโปรแกรม
- เมื่อต้องการตรวจสอบความถูกต้องของค่าในตัวแปรและโครงสร้างอ็อบเจกต์ขณะโปรแกรมทำงาน
- เมื่อต้องการล้างปัญหาหน่วยความจำรั่วไหล (Memory Leak) ก่อนส่งมอบตัวโปรแกรมจริง

---

## Procedure / ขั้นตอนการปฏิบัติ

### 1. Setting Up the Debugger / การตั้งค่าโปรแกรมช่วยวิเคราะห์
For modern Lazarus development on Windows:
1. Go to **Tools -> Options -> Debugger -> Debugger Backend**.
2. Set debugger to **FpDebug (internal)**. This is the native, fastest, and most stable debugger backend for Pascal, superior to legacy GDB on Windows x64.
3. In **Project -> Project Options -> Debugging**, check:
   - **Generate debugging info for IDE** (preferably `-gw3` / DWARF 3).
   - **Show line numbers in run-time error backtraces** (`-gl`).

1. ไปที่เมนู **Tools -> Options -> Debugger -> Debugger Backend**
2. เลือก **FpDebug (internal)** ซึ่งเป็นระบบดีบักในตัวที่รองรับ Pascal ดีที่สุดสำหรับ Windows x64
3. ไปที่ **Project -> Project Options -> Debugging** และติ๊กเลือกตัวเลือกเพื่อสร้างดีบักซอร์สโค้ดและหมายเลขบรรทัด (flags `-g` และ `-gl`)

### 2. Using Debugging Controls / ปุ่มการทดสอบ
- **F5 (Toggle Breakpoint)**: Set a break point on the editor gutter.
- **F9 (Run)**: Start compilation and run under debugger.
- **F7 (Step Into)**: Step into the current line function.
- **F8 (Step Over)**: Step to the next line without entering functions.
- **Ctrl+F8 (Add Watch)**: Watch a variable's value dynamically in the **Watches** window.
- **View -> Debug Windows**: Open **Call Stack**, **Watches**, and **Breakpoints** panels to analyze execution.

- **F5**: ตั้งจุดพักหยุดชั่วคราว (Breakpoint) บนบรรทัดที่เลือก
- **F9**: สั่งเริ่มโปรแกรมภายใต้ระบบควบคุมดีบักเกอร์
- **F7**: เจาะลึกเข้าไปดูโค้ดภายในฟังก์ชันแถวนั้น (Step Into)
- **F8**: ข้ามไปทำงานในบรรทัดถัดไป (Step Over)
- **Ctrl+F8**: นำค่าตัวแปรไปเฝ้าดูในหน้าต่าง Watches

### 3. Detecting Memory Leaks with `heaptrc` / ตรวจสอบความจำรั่วไหลด้วย heaptrc
Free Pascal features a built-in memory trace manager (`heaptrc`). When enabled, it outputs a detailed report of memory allocations, frees, and leaks upon program termination.

วิธีตรวจสอบหน่วยความจำรั่วไหล:
1. Go to **Project -> Project Options -> Debugging**.
2. Check **Use heaptrc unit (check for memory leaks)** (or compile with `-gh` command-line switch).
3. Run the application, perform features, and close the application.
4. Lazarus will display a console window or a popup dialog showing the heap report. If there are leaks, it will print call stacks of the un-freed allocations!

```pascal
// Example of a memory leak that heaptrc will catch:
procedure TMainForm.btnLeakClick(Sender: TObject);
var
  LeakList: TStringList;
begin
  LeakList := TStringList.Create;
  LeakList.Add('This string list is never freed!');
  // Missing LeakList.Free;
end;
```

When you close the program, `heaptrc` will highlight:
```
Heap dump by heaptrc unit
1 memory blocks allocated : 112 bytes
0 memory blocks freed     : 0 bytes
1 memory blocks leaked    : 112 bytes
... Call stack of leaked block:
  $000000010001B05F uMainForm.pas:L62
```

---

## Constraints / ข้อจำกัด
- **Performance Overhead**: Compiling with debug flags (`-g`, `-gl`, `-gh`) makes compilation slower and produces significantly larger executables. Disable these options or switch to a "Release" build mode with optimization (`-O2` and strip options) when preparing builds for production deployment.
- **Console Applications on Windows**: If running a console application with `heaptrc`, the terminal window might close immediately upon exit. To prevent this, add `ReadLn;` before end of program or run the program via cmd.

## Expected Output / ผลลัพธ์ที่คาดหวัง
An application where logic can be stepped through line-by-line, and a comprehensive memory diagnostic report generated on closure to guarantee zero memory leaks.

---

## Prompting Guidelines / แนวทางการตั้งคำถาม (Gemini/Anti-Gravity)
Use this prompt to debug memory leaks in FPC:
```text
Explain how to enable heaptrc memory leak detection in Free Pascal.
Show how to read a heaptrc log output and trace back to the line of code causing the memory leak.
Provide tips for solving Access Violations (AV) on Windows.
```

## Gemini Model Recommendation / คำแนะนำโมเดล Gemini
- **Gemini 1.5 Pro / Gemini 2.0 Pro**: Highly recommended for parsing GDB call stacks, analyzing heaptrc leak tracebacks, and solving complex race conditions.
- **Gemini 1.5 Flash / Gemini 2.0 Flash**: Suitable for generating simple logging statements or diagnostic wrappers.

## Verification & Test Cases / วิธีตรวจสอบและกรณีทดสอบ
1. Enable `-gh` switch in FPC options.
2. Intentionally leak a class in your test project.
3. Run the application, exit, and verify that heaptrc prints the leak warning with line numbers. Fix the leak and verify the report is clean.
