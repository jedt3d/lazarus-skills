# Prompt Example: Secure Coding / การเขียนโค้ดอย่างปลอดภัย

## Prompt Tested / พรอมต์ที่ใช้ทดสอบ
```text
Write a Free Pascal console application for Windows that securely encrypts and decrypts a sensitive string using the Windows Data Protection API (DPAPI).
Import the external functions CryptProtectData and CryptUnprotectData from crypt32.dll.
Prepare TDataBlob structures, perform the encryption, and decrypt it back.
Critically: show how to safely erase sensitive memory buffers from RAM using FillChar after decryption to prevent data inspection.
```

## Results Obtained / ผลลัพธ์ที่ได้
The application SecureStorage.lpr compiles successfully. Under Windows, it retrieves crypt32 DLL, runs DPAPI, and correctly decrypts while zeroing memory.
```
Windows DPAPI Secure Storage Demo
---------------------------------
Original Data: SuperSecretPassword123
Encryption Success. Encrypted Size: 70 bytes.
Decrypted Data: SuperSecretPassword123
```

## Issues Encountered / ปัญหาที่พบ
1.  **Windows Exclusivity**: Since crypt32.dll is Windows-exclusive, compiling this program on Linux/macOS targets will fail. Use conditional directives ({$IFDEF WINDOWS}) for cross-platform apps.
2.  **Memory Leak on API Buffers**: DPAPI allocates memory on the Windows Local Heap for outputs. Failing to call LocalFree leaks local heap memory.

## Key Takeaways / สิ่งที่ควรทราบ
- Secure credentials should never remain in RAM plaintext. Always call FillChar on string buffers immediately after use.
- DPAPI ties encryption key to the current Windows User account, meaning other processes under different users cannot decrypt the data.
