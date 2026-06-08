# Skill: API Documenting (FPDoc) / การจัดทำเอกสารด้วย FPDoc

**Description / คำอธิบาย**: Generating API help files and documentation in HTML and CHM formats from Free Pascal source code comments and FPDoc XML files. / การผลิตคู่มือและเอกสารประกอบซอฟต์แวร์ API ในรูปแบบหน้าเว็บ HTML หรือแฟ้ม CHM จากซอร์สโค้ดและชุดโครงสร้าง XML ของ FPDoc ใน Free Pascal

---

## Purpose / วัตถุประสงค์
To document Pascal classes, properties, methods, and types using the native Free Pascal documentation tool (FPDoc). This separates documentation text from source code units and integrates context-sensitive help (F1) into the Lazarus IDE.

เพื่อสร้างเอกสารแนะนำคลาส เมธอด และฟิลด์ต่างๆ ของโปรแกรมผ่านระบบ FPDoc ซึ่งแยกเนื้อหาอธิบายออกจากยูนิตซอร์สโค้ดหลัก ช่วยให้อ่านโค้ดได้ง่ายและสามารถปุ่ม F1 เพื่อเปิดข้อมูลแนะนำความหมายของคลาสนั้นๆ ได้ทันทีใน IDE

## When to Use / ควรใช้เมื่อใด
- When developing shared Lazarus packages (.lpk) or libraries for other developers.
- When creating developer-facing API reference manuals for a Pascal codebase.
- When designing offline help systems (.chm) to bundle with Windows applications.
- เมื่อต้องการสร้างแพ็กเกจ (.lpk) หรือแจกจ่ายไลบรารีปาสคาลให้โปรแกรมเมอร์ท่านอื่นร่วมใช้งาน
- เมื่อต้องการสร้างคู่มืออธิบายคลาสการทำงานต่างๆ (API Reference Manual)
- เมื่อเขียนคู่มือวิธีใช้งานแบบออฟไลน์ (.chm) เพื่อส่งมอบไปพร้อมโปรแกรมเดสก์ท็อป

---

## Procedure / ขั้นตอนการปฏิบัติ

### 1. FPDoc Separation Design / สถาปัตยกรรมของ FPDoc
FPDoc separates code from text by keeping documentation inside structured XML files, referring to code symbols by name.

FPDoc มีระบบที่ยอดเยี่ยมคือเก็บข้อความอธิบายการใช้งานไว้ในไฟล์ XML แยกต่างหาก เพื่อไม่ให้ซอร์สโค้ดรกไปด้วยบรรทัดคอมเมนต์จำนวนมาก

```
MyUnit.pas   (Source code with declarations)
     +
MyUnit.xml   (XML document containing <element name="TMyClass"> descriptions)
     =
Output HTML/CHM  (Compiled documentation)
```

### 2. Creating the Documentation Skeleton / การสร้างโครงร่างเอกสาร
You can generate a base XML skeleton matching your `.pas` unit using the `makeskel` utility included with Free Pascal:

1. Open Command Prompt and navigate to your unit directory.
2. Run `makeskel` to output the initial XML schema:
   ```cmd
   makeskel.exe --package=MyProject --input=MyUnit.pas --output=MyUnit.xml
   ```
3. This creates `MyUnit.xml` containing placeholders for all functions, variables, and classes declared in `MyUnit.pas`.

1. เปิด Command Prompt ไปยังโฟลเดอร์ของซอร์สโค้ด
2. รันคำสั่ง `makeskel` เพื่อวิเคราะห์ซอร์สโค้ดและสร้างโครงร่าง XML:
   ```cmd
   makeskel.exe --package=MyProject --input=MyUnit.pas --output=MyUnit.xml
   ```

### 3. Editing FPDoc XML Files / เขียนข้อมูลอธิบายใน XML
Open `MyUnit.xml` in a text editor or using the Lazarus **Documentation Editor** (View -> Documentation Editor). Edit the elements:

```xml
<topic name="MyUnit">
  <short>Helper utilities for file transfers</short>
  <descr>
    This unit contains functions to copy, split, and hash files on Windows.
  </descr>
  
  <element name="TFileHelper">
    <short>Visual utility to copy local files</short>
  </element>
  
  <element name="TFileHelper.CopyFile">
    <short>Copies a file from source to destination</short>
    <descr>
      Use this method to safely copy large files. This method uses Windows buffering options.
    </descr>
    <errors>Raises EFileNotFound if the source file does not exist.</errors>
    <seealso>TFileHelper.MoveFile</seealso>
  </element>
</topic>
```

### 4. Compiling XML to HTML / คอมไพล์ XML ออกเป็นเอกสาร HTML
Use the `fpdoc.exe` binary to generate the final documentation format:

- **Generate HTML documentation**:
  ```cmd
  fpdoc.exe --package=MyProject --input=MyUnit.pas --descr=MyUnit.xml --format=html --output=docs/html/
  ```

- **Generate CHM documentation** (requires the Microsoft HTML Help Workshop compiler paths):
  ```cmd
  fpdoc.exe --package=MyProject --input=MyUnit.pas --descr=MyUnit.xml --format=chm --output=docs/help.chm
  ```

---

## Constraints / ข้อจำกัด
- **Synchronization**: If you add, delete, or rename classes or methods in your Pascal code, you must update the matching names inside your XML document, otherwise `fpdoc` will emit warning alerts or fail to link symbols correctly.
- **Paths**: FPDoc parses Pascal sources. Ensure it has access to dependent units using the `-Fu` (Unit search path) argument if your unit references classes declared in other units.

## Expected Output / ผลลัพธ์ที่คาดหวัง
A complete website of documentation inside `docs/html/` listing all classes, methods, parameters, and descriptions, or a compiled Windows `.chm` help file integrated into the Lazarus IDE help engine.

---

## Prompting Guidelines / แนวทางการตั้งคำถาม (Gemini/Anti-Gravity)
Use this prompt to generate API documentation:
```text
Generate FPDoc XML node tags for the following Object Pascal class interface.
Provide element descriptions for all methods, properties, and parameters.
```

## Gemini Model Recommendation / คำแนะนำโมเดล Gemini
- **Gemini 1.5 Flash / Gemini 2.0 Flash**: Recommended because generating documentation blocks is highly routine and cost-sensitive.
- **Gemini 1.5 Pro / Gemini 2.0 Pro**: Use if you need to set up complex build rules for generating multi-format API books (CHM, HTML, PDF).

## Verification & Test Cases / วิธีตรวจสอบและกรณีทดสอบ
1. Run the `makeskel` tool on your unit.
2. Fill in the XML documentation tags.
3. Generate HTML documentation using `fpdoc` and verify that the methods and parameters are documented correctly in the web page.
