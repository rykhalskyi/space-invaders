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

  INVADER_START_SPEED = 10; {Pixels pro second}

var
   invader: InvaderFrames;
   gameRunning: Boolean;
   keys: PUInt8;

   invader_x: Integer;
   invader_speed: Integer = INVADER_START_SPEED;
   invaders_bunch_size: Integer = 11 * BLOCK_SIZE_X;  {for now only one}

   frame: Integer = 0;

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

procedure InvadersStep;
var 
  next_x: Integer;
begin
    
  InvaderDraw.InvaderDrawFrames(invader_x, SAFE_TOP + 10, BLOCK_SIZE_X, BLOCK_SIZE_Y, invader, frame, 0);

  next_x := invader_x + Round(invader_speed);
  frame := NextFrame(frame);

    if (next_x >= SAFE_RIGHT - invaders_bunch_size) or (next_x < SAFE_LEFT) then
    begin
      invader_speed := -1 * invader_speed;
      invader_x := invader_x + Round(invader_speed);
    end
    else invader_x := next_x;

    InvaderDraw.InvaderDrawFrames(invader_x, SAFE_TOP + 10, BLOCK_SIZE_X, BLOCK_SIZE_Y, invader, frame, 2);
     
    Present;

end;

begin

  gameRunning := True;

  InitGraph(SCREEN_WIDTH, SCREEN_HEIGHT);

  DrawBorder(MARGIN, Green);
  SetAutoPresent(False);

  invader_x := SAFE_LEFT + 10;
  invader := CreateFrames(Invaders.One);
  InvaderDraw.InvaderDrawFrames(invader_x, SAFE_TOP + 10,BLOCK_SIZE_X,BLOCK_SIZE_Y,invader,frame,2);

  {
  invader2 := Create(Invaders.Two);
  InvaderDraw.InvaderDraw(250,100,6,10,invader2,4);

  invader3 := Create(Invaders.Three);
  InvaderDraw.InvaderDraw(400,100,6,10,invader3,5);
  }

  Present;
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
