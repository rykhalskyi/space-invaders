unit InvaderDraw;

interface

uses
  PiGraph, InvadersFactory;

procedure InvaderDraw(x,y:Integer; size_x,size_y:Integer; invader:InvaderMatrix; color:Integer);

implementation

const
  LINE_WIDTH=1;

function RotateCCW(var matrix:InvaderMatrix): InvaderMatrix;
var
  i,j:Integer;
  rows,cols:Integer;

begin
  rows := Length(matrix);
  if rows = 0 then
  begin
    SetLength(RotateCCW,0);
    Exit;
  end;

  cols := Length(matrix[0]);
  SetLength(RotateCCW, cols);

  for i:=0 to cols-1 do
   SetLength(RotateCCW[i], rows);

  for i:=0 to rows-1 do
    for j:=0 to cols-1 do
      RotateCCW[cols-1-j,i] := matrix[i,j];

end;

procedure InvaderDraw(x,y:Integer; size_x,size_y:Integer; invader:InvaderMatrix; color:Integer);
var
  i,j: Integer;
  cur_x,cur_y:Integer;
begin
  cur_x := x;

  invader := RotateCCW(invader);

  for i:=0 to High(invader) do
  begin
   cur_y := y;

   for j:=0 to High(invader[i]) do
    begin
      SetColor(0);
      SetBkColor(0);

      if invader[i,j] > 0 then
      begin
        SetColor(color);
        SetBkColor(color);
      end;

      Rectangle(cur_x, cur_y, cur_x + size_x, cur_y + size_y);
      cur_y := cur_y + size_y + LINE_WIDTH;
    end;

   cur_x := cur_x + size_x + LINE_WIDTH;
   end;
end;

end.
