# Prompt Example: Responsive Desktop UI / การออกแบบ UI ที่ยืดหยุ่น

## Prompt Tested / พรอมต์ที่ใช้ทดสอบ
```text
Write a Lazarus LCL form class uMainForm programmatically.
Declare private fields for an edit box (TEdit) and a submit button (TButton).
In the constructor, initialize the controls.
Write a responsive layout positioning method using LCL Anchors:
1. Align the edit box to the top with a 10px margin.
2. Anchor the top of the button to the bottom of the edit box, and span the button horizontally (left/right anchors).
3. All code should use {$mode objfpc}{$H+}.
```

## Results Obtained / ผลลัพธ์ที่ได้
The code uMainForm.pas compiles successfully. When executed inside an LCL GUI application, the submit button resizes dynamically when the window width stretches:
- EditInput stretches with alTop.
- ButtonSubmit top stays anchored to EditInput bottom, maintaining responsiveness.

## Issues Encountered / ปัญหาที่พบ
1.  **Circular Anchors Exception**: In LCL, anchoring Control A to Control B, and Control B to Control A throws a runtime exception: "Circular anchor dependency detected".
2.  **Parent Setting Requirement**: Controls instantiated dynamically must have their Parent property assigned (Parent := Self) before anchors can be bound, otherwise an exception is raised.

## Key Takeaways / สิ่งที่ควรทราบ
- Responsive desktop layout is achieved by combining Align, Anchors, and BorderSpacing.
- Programmatic UI layout requires careful parent assignment before setting layout parameters.
