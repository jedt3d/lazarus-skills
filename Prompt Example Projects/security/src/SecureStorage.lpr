program SecureStorage;

{$mode objfpc}{$H+}

uses
  Classes, SysUtils, Windows;

// Define Windows DPAPI function bindings from crypt32.dll
type
  TDataBlob = record
    cbData: DWORD;
    pbData: PByte;
  end;
  PDataBlob = ^TDataBlob;

function CryptProtectData(
  pDataIn: PDataBlob;
  szDataDescr: LPCWSTR;
  pOptionalEntropy: PDataBlob;
  pvReserved: Pointer;
  pPromptStruct: Pointer;
  dwFlags: DWORD;
  pDataOut: PDataBlob
): BOOL; stdcall; external 'crypt32.dll' name 'CryptProtectData';

function CryptUnprotectData(
  pDataIn: PDataBlob;
  ppszDataDescr: PLPWSTR;
  pOptionalEntropy: PDataBlob;
  pvReserved: Pointer;
  pPromptStruct: Pointer;
  dwFlags: DWORD;
  pDataOut: PDataBlob
): BOOL; stdcall; external 'crypt32.dll' name 'CryptUnprotectData';

var
  SecretText: string;
  InputBlob, OutputBlob: TDataBlob;
  DecryptedBlob: TDataBlob;
  DecryptedText: string;
begin
  WriteLn('Windows DPAPI Secure Storage Demo');
  WriteLn('---------------------------------');
  
  SecretText := 'SuperSecretPassword123';
  WriteLn('Original Data: ', SecretText);
  
  // Set up input blob
  InputBlob.cbData := Length(SecretText);
  InputBlob.pbData := PByte(PChar(SecretText));
  
  // Encrypt using DPAPI
  if CryptProtectData(@InputBlob, 'DemoSecret', nil, nil, nil, 0, @OutputBlob) then
  begin
    WriteLn('Encryption Success. Encrypted Size: ', OutputBlob.cbData, ' bytes.');
    
    // Decrypt
    if CryptUnprotectData(@OutputBlob, nil, nil, nil, nil, 0, @DecryptedBlob) then
    begin
      SetLength(DecryptedText, DecryptedBlob.cbData);
      Move(DecryptedBlob.pbData^, DecryptedText[1], DecryptedBlob.cbData);
      WriteLn('Decrypted Data: ', DecryptedText);
      
      // Zero out memory containing sensitive data
      FillChar(DecryptedText[1], Length(DecryptedText), 0);
      LocalFree(HLOCAL(DecryptedBlob.pbData));
    end;
    
    LocalFree(HLOCAL(OutputBlob.pbData));
  end
  else
    WriteLn('Encryption Failed. Win32 Error: ', GetLastError);
    
  // Zero out original password buffer
  FillChar(SecretText[1], Length(SecretText), 0);
end.
