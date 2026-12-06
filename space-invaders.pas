program SpaceInvaders;

uses
  PiGraph;

const
  SCREEN_WIDTH = 640;
  SCREEN_HEIGHT = 480;
  MARGIN = 5;

var
        name: String;

procedure DrawBorder(margin:Integer; color:Integer);
begin
  if (margin < 0) or (margin > 100) then
  begin
    margin := 5;
  end;

  SetColor(color);
  Line(margin, margin, margin, SCREEN_HEIGHT-margin);
  Line(margin, margin, SCREEN_WIDTH-margin, margin);
  Line(margin, SCREEN_HEIGHT-margin, SCREEN_WIDTH-margin, SCREEN_HEIGHT-margin);
  Line(SCREEN_WIDTH-margin, margin, SCREEN_WIDTH-margin, SCREEN_HEIGHT-margin);
end;

begin
  InitGraph(SCREEN_WIDTH, SCREEN_HEIGHT);
  DrawBorder(MARGIN, Green);

  Delay(3000);
  CloseGraph;

  name := 'Jaro';
  WriteLn('Hello',name);
end.
