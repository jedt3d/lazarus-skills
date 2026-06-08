unit SampleUnit;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  {**
   * Class representing a geometric rectangle.
   * FPDoc uses this structure to generate documentation.
   *}
  TRectangle = class
  private
    FWidth: Double;
    FHeight: Double;
  public
    {**
     * Constructor initializing dimensions.
     * @param AWidth The width of the rectangle.
     * @param AHeight The height of the rectangle.
     *}
    constructor Create(AWidth, AHeight: Double);
    
    {**
     * Calculates the area of the rectangle.
     * @return Double value of calculated area.
     *}
    function GetArea: Double;

    property Width: Double read FWidth write FWidth;
    property Height: Double read FHeight write FHeight;
  end;

implementation

constructor TRectangle.Create(AWidth, AHeight: Double);
begin
  FWidth := AWidth;
  FHeight := AHeight;
end;

function TRectangle.GetArea: Double;
begin
  Result := FWidth * FHeight;
end;

end.
