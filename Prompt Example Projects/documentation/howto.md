# Prompt Example: API Documenting / การสร้างเอกสารอธิบายระบบ

## Prompt Tested / พรอมต์ที่ใช้ทดสอบ
```text
Write a Free Pascal unit SampleUnit.pas containing a TRectangle class.
Add standard FPDoc style XML / Comment blocks to the unit, class, constructor, and GetArea method.
Include description fields and parameter identifiers (@param, @return).
```

## Results Obtained / ผลลัพธ์ที่ได้
The generated file SampleUnit.pas complies with standard Pascal unit syntax. 
The documentation blocks are formatted as:
```pascal
  {**
   * Calculates the area of the rectangle.
   * @return Double value of calculated area.
   *}
  function GetArea: Double;
```
These comments can be parsed by makeskel and fpdoc to create structured HTML API websites automatically.

## Issues Encountered / ปัญหาที่พบ
1.  **Parser Conflicts**: Standard compiler ignores {** ... *} blocks, treating them as regular comments. But fpdoc parses them as documentation tokens. Make sure there are no typos in the block syntax.
2.  **Separate XML Docs**: For large production libraries, FPC developers prefer storing docs in separate XML files rather than inline comments to keep code clean.

## Key Takeaways / สิ่งที่ควรทราบ
- FPDoc can generate documentation directly from inline comment skeletons or separate XML descriptors.
