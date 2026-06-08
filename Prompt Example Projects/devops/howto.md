# Prompt Example: Build Automation / การคอมไพล์อัตโนมัติ

## Prompt Tested / พรอมต์ที่ใช้ทดสอบ
```text
Create a Windows PowerShell build script named compile_project.ps1.
The script should:
1. Locate lazbuild.exe in common Windows directories.
2. Generate a simple test program testci.lpr dynamically.
3. Call lazbuild.exe to build the program.
4. Check the process exit code, printing BUILD SUCCESS if 0, and raising an error otherwise.
```

## Results Obtained / ผลลัพธ์ที่ได้
The script runs in Windows PowerShell. It successfully locates lazbuild.exe and outputs:
```
Lazarus CI/CD Build Automation Script
-------------------------------------
Using compiler builder: C:/lazarus/lazbuild.exe
Compiling test program C:/Users/sjedt/LazarusFPC/lazarus-skills/Prompt Example Projects/devops/src/scratch/testci.lpr...
BUILD SUCCESS!
```

## Issues Encountered / ปัญหาที่พบ
1.  **PowerShell Execution Policy**: By default, Windows blocks PowerShell scripts. Users might need to run Set-ExecutionPolicy -Scope Process Bypass to allow it.
2.  **Environment Pathing**: CI servers (like Jenkins or GitHub runners) must install Lazarus and add it to the path variable.

## Key Takeaways / สิ่งที่ควรทราบ
- lazbuild.exe returns 0 on compile success and non-zero on failure. This return code is standard for CI/CD pipeline triggers.
