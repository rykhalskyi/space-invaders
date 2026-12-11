unit InvaderDraw;

interface

uses
  PiGraph, InvadersFactory;

procedure InvaderDrawFrames(x,y: Integer; size_x,size_y:Integer; invader:InvaderFrames; frame:Integer; color:Integer);
procedure InvaderDrawR(invader: TInvader; size_x,size_y:Integer; frame:Integer);

implementation

const
  LINE_WIDTH=1;

procedure InvaderDraw(x,y:Integer; size_x,size_y:Integer; invader:InvaderMatrix; color:Integer);
var
  i,j: Integer;
  cur_x,cur_y: Integer;
  rows,cols: Integer;
begin
  rows := Length(invader);
  if rows = 0 then Exit;

  cols := Length(invader[0]);

  cur_x := x;

  // Draw the rotated matrix without actually rotating it
  for i := 0 to cols-1 do
  begin
    cur_y := y;

    for j := 0 to rows-1 do
    begin
      SetColor(0);
      SetBkColor(0);

      if invader[j, cols-1-i] > 0 then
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

procedure InvaderDrawFrames(x,y: Integer; size_x,size_y:Integer; invader:InvaderFrames; frame:Integer; color:Integer);
begin
  if frame > High(invader) then
    frame := High(invader);

  InvaderDraw(x,y,size_x,size_y, invader[frame], color);
end;

procedure InvaderDrawR(invader:TInvader; size_x,size_y:Integer; frame:Integer);
begin
  InvaderDrawFrames(invader.Coord.X, invader.Coord.Y, size_x, size_y, invader.Frames, frame, invader.Color); 
end;
end.
