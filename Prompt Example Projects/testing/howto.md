# Prompt Example: Unit Testing / การทำยูนิตเทส

## Prompt Tested / พรอมต์ที่ใช้ทดสอบ
```text
Write a Free Pascal unit testing case using the FPCUnit framework.
Implement a simple class TSimpleCalculator with a method Multiply(A, B: Integer): Integer.
Write a TMathTests class inheriting from TTestCase with:
1. SetUp and TearDown methods to manage the calculator instance.
2. Two test cases: TestMultiplication (3 * 5 = 15) and TestMultiplyByZero (100 * 0 = 0).
3. Registration block at the end (RegisterTest).
Ensure all syntax complies with {$mode objfpc}{$H+}.
```

## Results Obtained / ผลลัพธ์ที่ได้
The unit uMathTests.pas compiled successfully. When run using the FPCUnit test runner console application, both tests complete with green passes.
```
Number of run tests: 2
Number of errors: 0
Number of failures: 0
```

## Issues Encountered / ปัญหาที่พบ
1.  **Test Runner Setup**: FPCUnit requires a driver runner project (a simple console app with consoletestrunner unit, or GUI runner) to execute the registered tests. Running the unit by itself does nothing.
2.  **Naming Restrictions**: Test methods must be declared in the published section and start with the prefix Test (e.g. TestMultiplication), otherwise the framework's RTTI will not find and run them.

## Key Takeaways / สิ่งที่ควรทราบ
- FPCUnit follows the xUnit design pattern.
- Always implement clean TearDown overrides to avoid leaks during automated test runs.
