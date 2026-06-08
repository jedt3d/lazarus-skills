# Skill: Refactoring Pascal Code / การรีแฟกเตอร์โค้ดปาสคาล

**Description / คำอธิบาย**: Restructuring existing Object Pascal code using Lazarus IDE CodeTools, renaming identifiers safely, and enforcing proper naming conventions (T-prefix, F-prefix, A-prefix). / การปรับปรุงโครงสร้างโค้ดปาสคาลด้วยเครื่องมืออัตโนมัติ CodeTools ใน Lazarus IDE, เปลี่ยนชื่อตัวระบุตัวแปรแบบปลอดภัย และจัดระเบียบตามรูปแบบการตั้งชื่อที่เป็นระบบ (T-prefix, F-prefix, A-prefix)

---

## Purpose / วัตถุประสงค์
To restructure legacy or poorly written Pascal units into clean, readable, and maintainable classes without altering their runtime behavior.

เพื่อจัดระเบียบหน้าตาของซอร์สโค้ด ย่อยยูนิตที่ใหญ่เกินไป และเปลี่ยนชื่อฟิลด์ต่างๆ ให้สอดคล้องตามมาตรฐานการเขียนโปรแกรมเดลฟาย/ปาสคาล โดยที่การรันโปรแกรมยังทำงานถูกต้องคงเดิม

## When to Use / ควรใช้เมื่อใด
- When cleaning up large monolithic Lazarus forms containing mixed GUI and logic code.
- When renaming methods or fields that are referenced across multiple forms and visual component layout files (`.lfm`).
- When modernizing older Pascal projects.
- เมื่อต้องการย้ายตรรกะประมวลผลออกจากยูนิตหน้าฟอร์มที่ใหญ่จนแก้ไขยาก
- เมื่อต้องปรับเปลี่ยนชื่อฟังก์ชันหรือตัวแปรที่จะกระทบไปถึงหลายจุดและไฟล์ควบคุมหน้าจอ (`.lfm`)
- เมื่อพยายามปรับจูนโปรแกรมเก่าเพื่อให้อ่านง่ายและทำงานเสถียรกว่าเดิม

---

## Procedure / ขั้นตอนการปฏิบัติ

### 1. Enforcing Naming Conventions / บังคับใช้หลักการตั้งชื่อที่ถูกต้อง
Ensure all types, fields, and parameters follow these Object Pascal conventions:
- **Types/Classes**: Prefix with **`T`** (e.g., `TCustomer`, `TInvoiceState`).
- **Interfaces**: Prefix with **`I`** (e.g., `IUserRepository`).
- **Private Fields**: Prefix with **`F`** inside classes (e.g., `FUsername: string;`).
- **Method Parameters**: Prefix with **`A`** to distinguish from fields (e.g., `procedure SetName(const AName: string);`).
- **Local Variables**: Write in CamelCase without prefix (e.g., `tempCount: Integer;`).

```pascal
type
  TUser = class(TObject)
  private
    FEmail: string; // F-prefix for fields
    procedure SetEmail(const AEmail: string); // A-prefix for parameters
  public
    property Email: string read FEmail write SetEmail;
  end;
```

### 2. Rename Identifier Safely / การเปลี่ยนชื่อตัวแปรและฟังก์ชันแบบปลอดภัย
Never use simple Search-and-Replace to rename classes or properties, as this might corrupt code strings or fail to update visual layout `.lfm` files.
1. Place the cursor on the identifier (variable, class name, or method name) you wish to rename.
2. Press **Ctrl+Shift+E** (or right-click -> **Refactoring -> Rename Identifier**).
3. Type the new name and press Enter.
4. CodeTools will scan all uses units and update references, including link points inside visual `.lfm` form files.

1. วางเคอร์เซอร์ลงบนชื่อตัวแปร คลาส หรือฟังก์ชันที่ต้องการเปลี่ยน
2. กดคีย์ลัด **Ctrl+Shift+E** (หรือคลิกขวาเลือก Refactoring -> Rename Identifier)
3. พิมพ์ชื่อใหม่แล้วกดตกลง ระบบจะทำการตรวจสอบและเปลี่ยนชื่อทุกยูนิตรวมถึงไฟล์เลย์เอาต์ `.lfm` ให้อย่างถูกต้องปลอดภัย

### 3. Automatic Declaration Completion (Class Completion) / สรุปประกาศคลาสอัตโนมัติ
Instead of writing method declarations in `interface` and then copy-pasting them to `implementation`:
1. Declare the method definition in the class signature (inside `interface` section):
   ```pascal
   procedure CalculateTax(const ARate: Double);
   ```
2. Press **Ctrl+Shift+C** (Class Completion).
3. CodeTools will automatically generate the implementation stub in the `implementation` section:
   ```pascal
   procedure TCustomer.CalculateTax(const ARate: Double);
   begin
     // Cursor automatically lands here
   end;
   ```

### 4. Cleaning the Uses Clause / ปัดกวาดส่วนการใช้งานยูนิต
- Avoid putting units in the `interface` uses clause if they are only needed inside function bodies. Move them to the `implementation` uses clause to reduce compile-time dependencies and prevent circular reference compilation errors.

- หลีกเลี่ยงการ uses ยูนิตที่ไม่จำเป็นไว้ในแผนก `interface` ให้ย้ายยูนิตที่ใช้ประมวลผลภายในฟังก์ชันลงไปใช้ในแผนก `implementation` แทนเพื่อความรวดเร็วในการคอมไพล์

---

## Constraints / ข้อจำกัด
- **Sync with LFM files**: Renaming event handlers (e.g., `procedure Button1Click(Sender: TObject)`) manually can break the connection to visual controls. Always double-click the event in Object Inspector to let the IDE manage handler linkage or use the IDE refactoring menu.
- **Save Backup**: Refactoring across multiple files can touch many files. Commit your changes to Git before launching extensive refactoring operations so you can roll back if needed.

## Expected Output / ผลลัพธ์ที่คาดหวัง
A clean Pascal codebase with standardized naming conventions, no unused uses dependencies, and properly decoupled UI and business logic code.

---

## Prompting Guidelines / แนวทางการตั้งคำถาม (Gemini/Anti-Gravity)
Use this prompt to clean up naming and use modern Pascal conventions:
```text
Refactor this legacy Pascal unit to follow modern Object Pascal syntax.
Enforce strict naming conventions (T-prefix for classes, private F-fields, const A-parameters).
Enable {$scopedenums on} for enums and show how to use Generics for list structures instead of raw pointers.
```

## Gemini Model Recommendation / คำแนะนำโมเดล Gemini
- **Gemini 1.5 Pro / Gemini 2.0 Pro**: Excellent for major refactoring tasks, migrating raw pointers to generic structures, and reorganizing units.
- **Gemini 1.5 Flash / Gemini 2.0 Flash**: Great for renaming variables and simple code restructuring.

## Verification & Test Cases / วิธีตรวจสอบและกรณีทดสอบ
1. Compile the refactored unit using `lazbuild` to verify zero compiler errors.
2. Run tests to confirm that all logic functions exactly as before.
