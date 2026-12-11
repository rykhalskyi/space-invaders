program SpaceInvaders;

uses
  Crt, PiGraph, InvadersFactory, InvaderDraw;

const
  SCREEN_WIDTH = 640;
  SCREEN_HEIGHT = 480;
  MARGIN = 5;
  BLOCK_SIZE_X = 1;
  BLOCK_SIZE_Y = 2;

  SAFE_LEFT   = BLOCK_SIZE_X * 20;
  SAFE_RIGHT  = SCREEN_WIDTH - BLOCK_SIZE_X * 30;
  SAFE_TOP    = BLOCK_SIZE_Y * 10;
  SAFE_BOTTOM = SCREEN_HEIGHT - BLOCK_SIZE_Y * 10;

  INVADER_START_SPEED = 5; {Pixels pro second}
  
  INVADER_ROWS = 6;
  INVADER_COLS = 10;

var
   gameRunning: Boolean;
   keys: PUInt8;

   invader_speed: Integer = INVADER_START_SPEED;

   frame: Integer = 0;
   invaders_coord: array of TPoint;
   invaders: array of InvaderFrames;
   invaders_color: array of Integer;

   start_x, end_x: Integer;

   spaceShip: TInvader;
   invaderAccu: Integer;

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

function NextFrame(frame:Integer):Integer;
begin
   if frame = 0 then
      Inc(frame)
    else
      Dec(frame);
    NextFrame := frame;
end;

function InvaderStep(invader: InvaderFrames; coord: Tpoint; color: Integer): Tpoint;
begin
  InvaderDraw.InvaderDrawFrames(coord.X, coord.Y, BLOCK_SIZE_X, BLOCK_SIZE_Y, invader, frame, 0);
  coord.X := coord.X + invader_speed;
  InvaderDraw.InvaderDrawFrames(coord.X, coord.Y, BLOCK_SIZE_X, BLOCK_SIZE_Y, invader, frame, color);
  
  InvaderStep := coord;
end;

procedure InvadersStep();
var
  i: Integer;
begin
  if (start_x + invader_speed < SAFE_LEFT) or (end_x + invader_speed >= SAFE_RIGHT) then
    invader_speed := -1 * invader_speed;

   start_x := start_x + invader_speed;
   end_x   := end_x + invader_speed;

  for i:=0 to High(invaders) do
    invaders_coord[i] := InvaderStep(invaders[i], invaders_coord[i], invaders_color[i]);

  frame := NextFrame(frame);
  Present;
end;

procedure InitInvadersRow(index,x: Integer);
var
  i,y: Integer;
begin

  invaders[index] := CreateFrames(InvadersFactory.Invaders.One);
  invaders[index + 1] := CreateFrames(InvadersFactory.Invaders.Two);
  invaders[index + 2] := CreateFrames(InvadersFactory.Invaders.Three);
  invaders[index + 3] := CreateFrames(InvadersFactory.Invaders.Four);
  invaders[index + 4] := CreateFrames(InvadersFactory.Invaders.Five);
  invaders[index + 5] := CreateFrames(InvadersFactory.Invaders.Six);

  invaders_color[index] := Green;
  invaders_color[index + 1] := Red;
  invaders_color[index + 2] := Yellow;
  invaders_color[index + 3] := Blue;
  invaders_color[index + 4] := Cyan;
  invaders_color[index + 5] := Magenta;

  y := 0;
  for i:=index to index+INVADER_ROWS-1 do
    begin
     invaders_coord[i].X := x;
     invaders_coord[i].Y := SAFE_TOP * (y*2+1) + 10;
     Inc(y);
    end;
end;

procedure InitInvaders;
var 
  i: Integer;
begin

  SetLength(invaders,INVADER_ROWS * INVADER_COLS);
  SetLength(invaders_coord,INVADER_ROWS * INVADER_COLS);
  SetLength(invaders_color,INVADER_ROWS * INVADER_COLS);

  for i:=0 to INVADER_COLS-1 do
  begin
     InitInvadersRow(i*6, SAFE_LEFT + 17*(i*2+1)); 
  end; 
end;

procedure DrawSpaceShip;
begin
    InvaderDraw.InvaderDrawR(spaceShip, BLOCK_SIZE_X, BLOCK_SIZE_Y, 0);
end;

procedure MoveSpaceShip(delta_x: Integer);
var
  next_x: Integer;
begin
  spaceShip.color := 0;
  DrawSpaceShip;
  
  next_x := spaceShip.Coord.X + delta_x;
  if (next_x > SAFE_LEFT) and (next_x < SAFE_RIGHT - 10) then
     spaceShip.Coord.X := next_x;

  spaceShip.color := Green;
  DrawSpaceShip;
  Present;
end;

procedure InitSpaceShip;
begin
  spaceShip := CreateSpaceShip;
  spaceShip.Coord.X := SCREEN_WIDTH div 2;
  spaceShip.Coord.Y := SAFE_BOTTOM - 20;
  spaceShip.Color := Green;
end;

begin

  invaderAccu := 0;

  start_x := SAFE_LEFT + 17;
  end_x   := start_x + INVADER_COLS * 32;

  gameRunning := True;

  InitGraph(SCREEN_WIDTH, SCREEN_HEIGHT);

  DrawBorder(MARGIN, Green);
  SetAutoPresent(False);

  InitSpaceShip;
  InitInvaders;

  DrawSpaceShip;

  keys := GetKeyboardState;

  while gameRunning do
  begin
    Delay(20);

    Inc(invaderAccu);
    if (invaderAccu > 10) then
    begin
      InvadersStep;
      invaderAccu := 0;
    end;  

    PumpEvents;
    if (keys[41] <> 0) then
      gameRunning := false;

    if (keys[79] <> 0) then
      MoveSpaceShip(10);

    if (keys[80] <> 0) then
      MoveSpaceShip(-10);

  end;
  CloseGraph;

end.
