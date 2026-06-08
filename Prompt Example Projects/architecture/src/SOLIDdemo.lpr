program SOLIDdemo;

{$mode objfpc}{$H+}

uses
  Classes, SysUtils;

type
  // Abstraction (DIP)
  INotifier = interface
    ['{C0A72B2C-77FA-4C10-9E11-37EAD24FBE1A}']
    procedure SendAlert(const AMessage: string);
  end;

  // Implementation (SRP)
  TConsoleNotifier = class(TInterfacedObject, INotifier)
  public
    procedure SendAlert(const AMessage: string);
  end;

  // High-level system dependent only on Interface
  TSystemMonitor = class
  private
    FNotifier: INotifier;
  public
    constructor Create(ANotifier: INotifier);
    procedure CheckTemperature(ATemp: Double);
  end;

procedure TConsoleNotifier.SendAlert(const AMessage: string);
begin
  WriteLn('ALERT: ', AMessage);
end;

constructor TSystemMonitor.Create(ANotifier: INotifier);
begin
  inherited Create;
  FNotifier := ANotifier; // Reference counting increases
end;

procedure TSystemMonitor.CheckTemperature(ATemp: Double);
begin
  if ATemp > 80.0 then
    FNotifier.SendAlert('Temperature is too high: ' + FloatToStr(ATemp) + 'C');
end;

var
  Notifier: INotifier;
  Monitor: TSystemMonitor;
begin
  WriteLn('SOLID Design Interface Demo');
  WriteLn('---------------------------');
  
  Notifier := TConsoleNotifier.Create; // Ref count = 1
  Monitor := TSystemMonitor.Create(Notifier); // Ref count = 2
  try
    Monitor.CheckTemperature(50.0); // Safe
    Monitor.CheckTemperature(85.3); // Triggers Alert
  finally
    Monitor.Free; // Monitor releases its reference. Ref count back to 1.
  end;
  // Notifier is automatically freed when leaving scope. Ref count = 0.
end.
