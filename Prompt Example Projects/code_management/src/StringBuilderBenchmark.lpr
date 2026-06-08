program StringBuilderBenchmark;

{$mode objfpc}{$H+}

uses
  Classes, SysUtils, DateUtils;

const
  ITERATIONS = 50000;

procedure RunStandardConcat;
var
  S: string;
  I: Integer;
  Start: TDateTime;
begin
  S := '';
  Start := Now;
  for I := 1 to ITERATIONS do
  begin
    S := S + 'A';
  end;
  WriteLn('Standard Concat: ', MilliSecondsBetween(Now, Start), ' ms (Length: ', Length(S), ')');
end;

procedure RunStringBuilder;
var
  SB: TStringBuilder;
  S: string;
  I: Integer;
  Start: TDateTime;
begin
  SB := TStringBuilder.Create;
  Start := Now;
  for I := 1 to ITERATIONS do
  begin
    SB.Append('A');
  end;
  S := SB.ToString;
  WriteLn('StringBuilder: ', MilliSecondsBetween(Now, Start), ' ms (Length: ', Length(S), ')');
  SB.Free;
end;

begin
  WriteLn('String Concatenation Performance Benchmark');
  WriteLn('-----------------------------------------');
  WriteLn('Running iterations: ', ITERATIONS);
  
  RunStandardConcat;
  RunStringBuilder;
end.
