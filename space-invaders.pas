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
  PROJECTILE_SPEED = 5;

  INVADER_ROWS = 6;
  INVADER_COLS = 10;

var
   invaders: array of TInvader;
   spaceShip: TInvader;
   projectiles: array of TInvader;

   gameRunning: Boolean;
   keys: PUInt8;

   invader_speed: Integer = INVADER_START_SPEED;
   frame: Integer = 0;
   start_x, end_x: Integer;
   invaderAccu, projectileAccu: Integer;

   spaceDown: Boolean;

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

function InvaderStep(invader: TInvader): Tpoint;
begin
  InvaderDraw.InvaderDrawFrames(invader.Coord.X, invader.Coord.Y, BLOCK_SIZE_X, BLOCK_SIZE_Y, invader.Frames, frame, 0);
  invader.Coord.X := invader.Coord.X + invader_speed;
  InvaderDraw.InvaderDrawFrames(invader.Coord.X, invader.Coord.Y, BLOCK_SIZE_X, BLOCK_SIZE_Y, invader.Frames, frame, invader.Color);

  InvaderStep := invader.Coord;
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
    invaders[i].Coord := InvaderStep(invaders[i]);

  frame := NextFrame(frame);
  Present;
end;

procedure InitInvadersRow(index,x: Integer);
var
  i,y: Integer;
begin

  invaders[index] := CreateInvader(InvadersFactory.Invaders.One, Green);
  invaders[index + 1] := CreateInvader(InvadersFactory.Invaders.Two, Red);
  invaders[index + 2] := CreateInvader(InvadersFactory.Invaders.Three, Yellow);
  invaders[index + 3] := CreateInvader(InvadersFactory.Invaders.Four, Blue);
  invaders[index + 4] := CreateInvader(InvadersFactory.Invaders.Five, Cyan);
  invaders[index + 5] := CreateInvader(InvadersFactory.Invaders.Six, Magenta);

  y := 0;
  for i:=index to index+INVADER_ROWS-1 do
    begin
     invaders[i].Coord.X := x;
     invaders[i].Coord.Y := SAFE_TOP * (y*2+1) + 10;
     Inc(y);
    end;
end;

procedure InitInvaders;
var
  i: Integer;
begin

  SetLength(invaders,INVADER_ROWS * INVADER_COLS);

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

procedure Fire;
var 
  projectile: TInvader;
begin
  SetLength(projectiles, Length(projectiles) + 1);
  projectile :=  CreateProjectile(spaceShip.Coord.x+10, spaceShip.Coord.Y-12, Green);
  projectiles[High(projectiles)] := projectile; 
end;

procedure ProjectilesStep;
var 
  i: Integer;
begin
  for i:=0 to High(projectiles) do
    begin
      InvaderDraw.InvaderDrawFrames(projectiles[i].Coord.X, projectiles[i].Coord.Y, BLOCK_SIZE_X, BLOCK_SIZE_Y, projectiles[i].Frames, 0, 0);

      projectiles[i].Coord.Y := projectiles[i].Coord.Y - PROJECTILE_SPEED;

      if (projectiles[i].Coord.Y < SAFE_TOP) then
        Delete(projectiles, i, 1)
      else
        InvaderDraw.InvaderDrawFrames(projectiles[i].Coord.X, projectiles[i].Coord.Y, BLOCK_SIZE_X, BLOCK_SIZE_Y, projectiles[i].Frames, 0, Green);
    end;

  Present;
end;

function CheckCollisionsInInvader(invader,projectile: TInvader): Boolean;
var
  i,j: Integer;
  x,y: Integer;
  dx,dy: Integer;
  hit: boolean = false;
begin
  for i:=High(invader.Mask) downto 0 do
    begin
    for j:=0 to High(invader.Mask[i]) do
      if (invader.Mask[i][j] > 0) then
      begin
        x:= invader.Coord.X + j*BLOCK_SIZE_X;
        y:= invader.Coord.Y + i*BLOCK_SIZE_Y;

        dx:= x+BLOCK_SIZE_X - projectile.Coord.X;
        dy:= y + BLOCK_SIZE_Y - projectile.Coord.Y;

        hit := (dx>0) and (dx<=BLOCK_SIZE_X) and (dy >= 0); 
        if hit then 
        begin
          WriteLn('dy: ',dy);
          break;
        end;  
      end;
      if hit then Break;
    end;

    CheckCollisionsInInvader := hit;
end;

procedure CheckCollisions;
var i,j:Integer;
    delta: Integer;
    hit: Boolean = false;
begin
  for i:=0 to High(invaders) do
    for j:=0 to High(projectiles) do
      begin
        delta := projectiles[j].Coord.X - invaders[i].Coord.X;
        if (delta < BLOCK_SIZE_X * Length(invaders[i].Mask[0])) and
           (delta >= 0) then
         begin
           hit := CheckCollisionsInInvader(invaders[i], projectiles[j]);
           if hit then 
           begin
             WriteLn('it"s a hit');
             InvaderDraw.InvaderDrawFrames(projectiles[j].Coord.X, projectiles[j].Coord.Y, BLOCK_SIZE_X, BLOCK_SIZE_Y, projectiles[j].Frames, 0, 0);
             Delete(projectiles,j,1);
           end;
         end;
        {  if (delta < BLOCK_SIZE_X*10) and
             (delta >= 0) and 
             (projectiles[j].Coord.Y <= invaders[i].Coord.Y + 40) then
          begin
            WriteLn('px: ',projectiles[j].Coord.X,', py: ',projectiles[j].Coord.Y,', ix:',invaders[i].Coord.X,', iy:', invaders[i].Coord.Y, ', d:', delta, ',bs:',BLOCK_SIZE_X*8);
            CheckCollisionsInInvader(invaders[i], projectiles[j]);
            InvaderDraw.InvaderDrawFrames(projectiles[j].Coord.X, projectiles[j].Coord.Y, BLOCK_SIZE_X, BLOCK_SIZE_Y, projectiles[j].Frames, 0, 0);
            Delete(projectiles,j,1); 
          end;
          }
      end;
end;


begin

  invaderAccu := 0;
  projectileAccu := 0;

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
  spaceDown := false;
   
  while gameRunning do
  begin
    Delay(20);

    Inc(invaderAccu);
    if (invaderAccu > 10) then
    begin
      InvadersStep;
      invaderAccu := 0;
    end;

    Inc(projectileAccu);
    if (projectileAccu > 2) then
    begin
      projectileAccu := 0;
      ProjectilesStep;
      CheckCollisions;
    end;

    PumpEvents;
    if (keys[41] <> 0) then
      gameRunning := false;

    if (keys[79] <> 0) then
      MoveSpaceShip(10);

    if (keys[80] <> 0) then
      MoveSpaceShip(-10);

    if (keys[44] <> 0) and not spaceDown then 
      Fire;

    spaceDown := keys[44] <> 0;  
  end;
  CloseGraph;

end.
