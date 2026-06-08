# Prompt Example: SOLID Design Principles / หลักการออกแบบ SOLID

## Prompt Tested / พรอมต์ที่ใช้ทดสอบ
```text
Write a Free Pascal program illustrating the Dependency Inversion Principle (DIP) and Single Responsibility Principle (SRP).
Define an INotifier interface with a unique GUID.
Create a TConsoleNotifier class inheriting from TInterfacedObject that implements INotifier.
Create a TSystemMonitor class that takes INotifier in its constructor and checks temperature values, raising alerts only if the temperature exceeds 80C.
Ensure correct reference management inside the main block.
```

## Results Obtained / ผลลัพธ์ที่ได้
The generated file SOLIDdemo.lpr compiles cleanly. It correctly uses interfaces to decouple the monitor from the console output, which enables mocking during testing.
```
SOLID Design Interface Demo
---------------------------
ALERT: Temperature is too high: 85.3C
```

## Issues Encountered / ปัญหาที่พบ
1.  **Reference Counting AV**: Beginners often declare Notifier: TConsoleNotifier instead of Notifier: INotifier. If the object is passed as an interface, reference counting will auto-free it when the interface variable goes out of scope, causing an Access Violation (AV) if the programmer tries to call Notifier.Free manually.
2.  **GUID Requirement**: Every interface in ObjFpc mode used for querying (is, as, or casting) must have a unique GUID string.

## Key Takeaways / สิ่งที่ควรทราบ
- Always inherit interface implementation classes from TInterfacedObject on Windows to get automatic memory management.
- Do NOT call Free on variables storing interface types.
