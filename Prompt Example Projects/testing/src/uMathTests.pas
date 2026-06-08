unit uMathTests;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpcunit, testregistry;

type
  // Test target logic class
  TSimpleCalculator = class
  public
    function Multiply(A, B: Integer): Integer;
  end;

  // Test Case Class
  TMathTests = class(TTestCase)
  private
    FCalc: TSimpleCalculator;
  protected
    procedure SetUp; override;
    procedure TearDown; override;
  published
    procedure TestMultiplication;
    procedure TestMultiplyByZero;
  end;

implementation

{ TSimpleCalculator }
function TSimpleCalculator.Multiply(A, B: Integer): Integer;
begin
  Result := A * B;
end;

{ TMathTests }
procedure TMathTests.SetUp;
begin
  FCalc := TSimpleCalculator.Create;
end;

procedure TMathTests.TearDown;
begin
  FCalc.Free;
end;

procedure TMathTests.TestMultiplication;
begin
  AssertEquals('3 * 5 should be 15', 15, FCalc.Multiply(3, 5));
end;

procedure TMathTests.TestMultiplyByZero;
begin
  AssertEquals('Any number * 0 should be 0', 0, FCalc.Multiply(100, 0));
end;

initialization
  RegisterTest(TMathTests);
end.
