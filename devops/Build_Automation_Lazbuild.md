# Skill: Build Automation (lazbuild) / การคอมไพล์อัตโนมัติด้วย lazbuild

**Description / คำอธิบาย**: Automating compilation of Lazarus projects (.lpi) and packages (.lpk) from the command-line using lazbuild.exe for DevOps pipelines and script-based builds. / การจัดสร้างระบบคอมไพล์ซอร์สโค้ดโปรเจกต์และแพ็กเกจแบบอัตโนมัติผ่านบรรทัดคำสั่งด้วยเครื่องมือ lazbuild.exe ในระบบควบคุมการรวมโค้ด (DevOps CI/CD)

---

## Purpose / วัตถุประสงค์
To compile Lazarus applications without opening the graphical IDE, configuring build targets, selecting build modes, compiling dependencies, and generating release executables dynamically using scripts.

เพื่อคอมไพล์แอปพลิเคชันโดยไม่ต้องเปิดหน้าต่าง GUI ของโปรแกรม Lazarus โดยกำหนดค่าเป้าหมายคอมไพล์ เลือกโหมด รวบรวม Dependencies และสร้างไฟล์โปรแกรมผ่านการสั่งงานด้วยสคริปต์คำสั่ง

## When to Use / ควรใช้เมื่อใด
- When setting up Continuous Integration (CI) server builds (e.g. GitHub Actions, GitLab CI) on Windows runners.
- When compiling multiple Lazarus projects or packages in a batch script.
- When generating separate debug and release executable binaries from the same codebase.
- เมื่อทำการตั้งค่าระบบคอมไพล์โค้ดอัตโนมัติบนเซิร์ฟเวอร์รันเนอร์ (เช่น GitHub Actions บน Windows)
- เมื่อมีโปรเจกต์หรือแพ็กเกจจำนวนมากและต้องการเขียนสคริปต์แบตช์เพื่อทำการรวมไฟล์แบบรวดเร็ว
- เมื่อต้องการสร้างไฟล์รุ่นใช้งานต่างรูปแบบ (เช่น Debug/Release) แยกจากโปรเจกต์เดียวกัน

---

## Procedure / ขั้นตอนการปฏิบัติ

### 1. Locate lazbuild.exe / ค้นหาที่ตั้งไฟล์ lazbuild.exe
On a standard Windows installation, `lazbuild.exe` is located in the Lazarus root installation directory (e.g., `C:\Lazarus\lazbuild.exe`). Ensure this path is added to your Windows Environment variables or defined inside your script.

บนระบบวินโดวส์ ไฟล์ `lazbuild.exe` มักจะถูกติดตั้งอยู่ที่ไดเรกทอรีหลักของ Lazarus (เช่น `c:\Users\sjedt\LazarusFPC\lazarus-4.6-0\lazbuild.exe` ตามที่ตั้งการใช้งานปัจจุบันของคุณ)

### 2. Standard Compilation Syntax / คำสั่งมาตรฐานในการคอมไพล์
Open the Command Prompt (Cmd) and run the compiler:

- **Build project in default mode**:
  ```cmd
  lazbuild.exe path\to\project.lpi
  ```

- **Clean and build all units from scratch** (`-B` / `--build-all`):
  ```cmd
  lazbuild.exe -B path\to\project.lpi
  ```

- **Compile a package** (`.lpk`):
  ```cmd
  lazbuild.exe path\to\package.lpk
  ```

### 3. Build Mode Overriding / กำหนดโหมดในการคอมไพล์
If you configured separate "Debug" and "Release" build modes in your project options:

- **List available build modes**:
  ```cmd
  lazbuild.exe --build-mode=? path\to\project.lpi
  ```

- **Build specifically in Release mode**:
  ```cmd
  lazbuild.exe --build-mode=Release path\to\project.lpi
  ```

### 4. Cross-OS and Target Architecture Compilations / คอมไพล์เจาะจงแพลตฟอร์ม
You can override the target OS, CPU, and GUI widgetset from the command line:

- **Build 32-bit Windows GUI app from a 64-bit Windows environment**:
  ```cmd
  lazbuild.exe --os=win32 --cpu=i386 path\to\project.lpi
  ```

- **Build 64-bit Windows app using the native Win32/64 widgetset**:
  ```cmd
  lazbuild.exe --os=win64 --cpu=x86_64 --ws=win32 path\to\project.lpi
  ```

### 5. macOS project builds and signing / การคอมไพล์และเซ็นแอปบน macOS

On macOS Apple Silicon, Lazarus Cocoa projects normally write build output to a
target-specific folder such as `lib/aarch64-darwin`. When checking a set of
examples, discover the projects first instead of building only the visible or
most familiar one:

```bash
find ex_* -maxdepth 1 -name '*.lpi' -print | sort
```

Then force-build each project with the Lazarus and primary config path you intend
to use:

```bash
export PATH="/Users/worajedt/LazarusFPC/fpc/bin:/Users/worajedt/LazarusFPC/lazarus-4.6.0/source:$PATH"

for project in $(find ex_* -maxdepth 1 -name '*.lpi' -print | sort); do
  lazbuild \
    --lazarusdir=/Users/worajedt/LazarusFPC/lazarus-4.6.0/source \
    --pcp=/Users/worajedt/.lazarus \
    -B "$project"
done
```

For recent macOS/Xcode toolchains, Cocoa LCL projects may need the classic linker
workaround. Prefer a project response file so the option only applies on macOS:

```text
#ifdef darwin
-k-ld_classic
#endif
```

Reference it from the project custom options, for example
`@../macos-linker.cfg`. This avoids forcing Linux or Windows builds to see a
macOS-only linker flag.

After building, verify the actual executables rather than relying on a successful
console message:

```bash
find ex_* -path '*/lib/aarch64-darwin/*' \
  -type f -perm -111 ! -name 'ppaslink.sh' -print | sort
```

Lazarus also creates `.app` bundles for Cocoa GUI projects. The bundle entry
`Contents/MacOS/<AppName>` may be a symlink back to the outer executable. Apple
`codesign` rejects that shape for the main executable, so replace the symlink
with a regular copy before signing:

```bash
app="ex_simple/lib/aarch64-darwin/SimpleApp.app"
bin="ex_simple/lib/aarch64-darwin/SimpleApp"

codesign --force --sign - "$bin"
rm -f "$app/Contents/MacOS/SimpleApp"
cp -p "$bin" "$app/Contents/MacOS/SimpleApp"
chmod 755 "$app/Contents/MacOS/SimpleApp"
codesign --force --deep --sign - "$app"
codesign --verify --strict --verbose=2 "$bin"
codesign --verify --deep --strict --verbose=2 "$app"
```

The `--sign -` form creates an ad hoc signature. That is enough for local
developer testing, but it is not a notarized Developer ID release signature.

### 6. Automated Build Script Example (Windows batch) / ตัวอย่างสคริปต์คอมไพล์อัตโนมัติ
Create a `build.bat` file in your repository:

```batch
@echo off
set LAZ_PATH="c:\Users\sjedt\LazarusFPC\lazarus-4.6-0\lazbuild.exe"
set PROJ_PATH="C:\Users\sjedt\LazarusFPC\LazProjects\MyProject\MyProject.lpi"

echo ==========================================
echo Starting Automated Build in Release Mode...
echo ==========================================

%LAZ_PATH% -B --build-mode=Release %PROJ_PATH%

if errorlevel 1 (
    echo [ERROR] Compilation failed!
    exit /b 1
) else (
    echo [SUCCESS] Compilation completed successfully.
    exit /b 0
)
```

---

## Constraints / ข้อจำกัด
- **Missing Dependencies**: `lazbuild.exe` compiles dependencies automatically if their package paths are registered. If using custom packages, register them first using:
  ```cmd
  lazbuild.exe --add-package path\to\mypackage.lpk
  ```
- **Package Link Registration**: When registering a package link with
  `lazbuild`, pass the path as the next argument:
  ```bash
  lazbuild --add-package-link /absolute/path/to/mypackage.lpk
  ```
  Do not assume every lazbuild option accepts the `--option=value` form.
- **Primary Config Path**: By default, `lazbuild` reads compiler settings from the active user's local AppData. In automated CI environments (like GitHub Actions), specify a temporary config directory using the `--pcp` (Primary Config Path) flag:
  ```cmd
  lazbuild.exe --pcp=C:\temp_config --build-mode=Release project.lpi
  ```
- **Working Copy Confusion**: When two copies of a project exist, build and
  inspect the same path. In the local JGD Forms Layout work, the non-git folder
  `/Users/worajedt/LazarusFPC/jgd-form-layout` and the Git checkout
  `/Users/worajedt/LazarusFPC/lazarus-jgd-form-layout-repo` had separate build
  outputs. Seeing an executable in one did not prove the other had been built.

## Expected Output / ผลลัพธ์ที่คาดหวัง
A compiled executable file generated in the target directory (e.g., `lib\x86_64-win64\MyProject.exe`) without errors, confirmed by a success code in the shell.

---

## Prompting Guidelines / แนวทางการตั้งคำถาม (Gemini/Anti-Gravity)
Use this prompt to automate Lazarus builds:
```text
Write a PowerShell script that uses lazbuild.exe to compile a Lazarus project (.lpi) for both Debug and Release build modes on Windows.
Parse the output to detect if the build succeeded or failed, and exit with the correct code.
```

## Gemini Model Recommendation / คำแนะนำโมเดล Gemini
- **Gemini 1.5 Flash / Gemini 2.0 Flash**: Highly suited for writing build scripts, command-line arguments mapping, and CI configuration YAMLs.
- **Gemini 1.5 Pro / Gemini 2.0 Pro**: Recommended for debugging complex compiler configurations and cross-compilation target setups.

## Verification & Test Cases / วิธีตรวจสอบและกรณีทดสอบ
1. Run your build script on Windows.
2. Confirm that a clean build is executed, output binary is generated in the correct folder, and return code is 0.
