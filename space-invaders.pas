program SpaceInvaders;

uses
  Crt, PiGraph, InvadersFactory, InvaderDraw;

const
  SCREEN_WIDTH = 640;
  SCREEN_HEIGHT = 480;
  MARGIN = 5;

var
   invader, invader2, invader3: InvaderMatrix;
   gameRunning: Boolean;
   keys: PUInt8;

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

procedure WriteInvader(invader: InvaderMatrix);
var
  i,j: Integer;
begin

  for i:=0 to High(invader) do
  begin
    for j:=0 to High(invader[i]) do
      Write(invader[i,j]);
     Writeln;
  end;
end;

begin

  gameRunning := True;

  InitGraph(SCREEN_WIDTH, SCREEN_HEIGHT);

  DrawBorder(MARGIN, Green);
  SetAutoPresent(False);

  invader := Create(Invaders.One);
  InvaderDraw.InvaderDraw(100,100,6,10,invader,2);

  invader2 := Create(Invaders.Two);
  InvaderDraw.InvaderDraw(250,100,6,10,invader2,4);

  invader3 := Create(Invaders.Three);
  InvaderDraw.InvaderDraw(400,100,6,10,invader3,5);

  Present;
  keys := GetKeyboardState;

  while gameRunning do
  begin
    PumpEvents;
    if (keys[44] <> 0) then
      gameRunning := false;
      
  end;
  CloseGraph;

end.
