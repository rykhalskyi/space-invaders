program SpaceInvaders;

uses
  Crt, PiGraph, InvadersFactory, InvaderDraw;

type
  TPoint = record
      X: Integer;
      Y: Integer;
  end;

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

  INVADER_START_SPEED = 10; {Pixels pro second}

var
   gameRunning: Boolean;
   keys: PUInt8;

   invader_speed: Integer = INVADER_START_SPEED;
   invaders_bunch_size: Integer = 11 * BLOCK_SIZE_X;  {for now only one}

   frame: Integer = 0;
   invaders_coord: array of TPoint;
   invaders: array of InvaderFrames;
   invaders_color: array of Integer;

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
var 
  next_x: Integer;
begin
    
  InvaderDraw.InvaderDrawFrames(coord.X, coord.Y, BLOCK_SIZE_X, BLOCK_SIZE_Y, invader, frame, 0);

  next_x := coord.X + Round(invader_speed);
  frame := NextFrame(frame);

    if (next_x >= SAFE_RIGHT - invaders_bunch_size) or (next_x < SAFE_LEFT) then
    begin
      invader_speed := -1 * invader_speed;
      coord.X := coord.X + Round(invader_speed);
    end
    else coord.X := next_x;

    InvaderDraw.InvaderDrawFrames(coord.X, coord.Y, BLOCK_SIZE_X, BLOCK_SIZE_Y, invader, frame, color);
  
  InvaderStep := coord;
end;

procedure InvadersStep();
var
  i: Integer;
begin
  for i:=0 to High(invaders) do
    invaders_coord[i] := InvaderStep(invaders[i], invaders_coord[i], invaders_color[i]);

  Present;
end;

procedure InitInvaders;
begin
  SetLength(invaders,3);
  invaders[0] := CreateFrames(InvadersFactory.Invaders.One);
  invaders[1] := CreateFrames(InvadersFactory.Invaders.Two);
  invaders[2] := CreateFrames(InvadersFactory.Invaders.Three);

  SetLength(invaders_color,3);
  invaders_color[0] := Green;
  invaders_color[1] := Red;
  invaders_color[2] := Yellow;

  SetLength(invaders_coord,3);
  invaders_coord[0].X := SAFE_LEFT + 10;
  invaders_coord[0].Y := SAFE_TOP + 10;

  invaders_coord[1].X := SAFE_LEFT + 14;
  invaders_coord[1].Y := SAFE_TOP * 2 + 20;

  invaders_coord[2].X := SAFE_LEFT + 14;
  invaders_coord[2].Y := SAFE_TOP * 3 + 30;
end;

begin

  gameRunning := True;

  InitGraph(SCREEN_WIDTH, SCREEN_HEIGHT);

  DrawBorder(MARGIN, Green);
  SetAutoPresent(False);

  InitInvaders;

  keys := GetKeyboardState;

  while gameRunning do
  begin
    Delay(200);

    InvadersStep; 

    PumpEvents;
    if (keys[41] <> 0) then
      gameRunning := false;
     
  end;
  CloseGraph;

end.
