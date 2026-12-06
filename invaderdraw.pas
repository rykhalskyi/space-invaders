unit InvaderDraw;

interface

uses
  PiGraph, InvadersFactory;

procedure InvaderDraw(x,y:Integer; size_x,size_y:Integer; invader:InvaderMatrix; color:Integer);

implementation

const
  LINE_WIDTH=1;

procedure InvaderDraw(x,y:Integer; size_x,size_y:Integer; invader:InvaderMatrix; color:Integer);
var
  i,j: Integer;
  cur_x,cur_y:Integer;
begin
  cur_x := x;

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
