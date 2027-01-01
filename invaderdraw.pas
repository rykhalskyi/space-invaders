unit InvaderDraw;

interface

uses
  PiGraph, InvadersFactory;

procedure InvaderDraw(invader: TInvader; size_x,size_y:Integer; frame:Integer);
procedure InvaderHide(invader:TInvader; size_x,size_y:Integer; frame:Integer);

implementation

const
  LINE_WIDTH=1;

procedure InvaderDrawMatrix(x,y:Integer; size_x,size_y:Integer; invader, mask:InvaderMatrix; color:Integer);
var
  i,j: Integer;
  cur_x,cur_y: Integer;
  rows,cols: Integer;
begin
  rows := Length(invader);
  if rows = 0 then Exit;

  cols := Length(invader[0]);

  cur_x := x;

  for i := 0 to cols-1 do
  begin
    cur_y := y;

    for j := 0 to rows-1 do
    begin
      SetColor(0);
      SetBkColor(0);

      if (invader[j, i] > 0) and (mask[j, i] > 0) then
      begin
        SetColor(color);
        SetBkColor(color);
      end;

      Rectangle(cur_x, cur_y,
                cur_x + size_x, cur_y + size_y);

      cur_y := cur_y + size_y + LINE_WIDTH;
    end;

    cur_x := cur_x + size_x + LINE_WIDTH;
  end;
end;

procedure InvaderDrawFrames(invader:TInvader; size_x,size_y:Integer; frame:Integer; color:Integer);
begin
  if Length(invader.Frames) = 0 then Exit;

  if frame < 0 then
    frame := 0;
  if frame > High(invader.Frames) then
    frame := High(invader.Frames);

  InvaderDrawMatrix(invader.Coord.X, invader.Coord.Y, size_x,size_y, invader.Frames[frame], invader.Mask, color);
end;

procedure InvaderDraw(invader:TInvader; size_x,size_y:Integer; frame:Integer);
begin
  InvaderDrawFrames(invader, size_x, size_y, frame, invader.Color); 
end;

procedure InvaderHide(invader:TInvader; size_x,size_y:Integer; frame:Integer);
begin
  InvaderDrawFrames(invader, size_x, size_y, frame, 0); 
end;

end.
