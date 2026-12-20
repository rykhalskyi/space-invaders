program SpaceInvaders;

uses
  Crt, PiGraph, InvadersFactory, InvaderDraw;

type  
  TInvaderColumn = array of TInvader;

const
  SCREEN_WIDTH = 640;
  SCREEN_HEIGHT = 480;
  MARGIN = 5;
  BLOCK_SIZE_X = 1;
  BLOCK_SIZE_Y = 2;

  SAFE_LEFT   = BLOCK_SIZE_X * 20;
  SAFE_RIGHT  = SCREEN_WIDTH - BLOCK_SIZE_X * 20;
  SAFE_TOP    = BLOCK_SIZE_Y * 10;
  SAFE_BOTTOM = SCREEN_HEIGHT - BLOCK_SIZE_Y * 10;

  X_COL_DISTANCE = 8;
  Y_ROW_DISTANCE = 10;

  INVADER_START_SPEED = 5;
  PROJECTILE_SPEED = 5;

  INVADERS_PHASE = 2;
  INVADERS_VERTICAL_STEP = 10;

  INVADER_ROWS = 6;
  INVADER_COLS = 10;

  INVADER_COL_WIDTH = 11 * (BLOCK_SIZE_X + 1); {11 is the widest invador }
  BLAST_RADIUS = 4;

  { Spaceship }
  SPACESHIP_SPEED = 10;
  SPACESHIP_START_OFFSET_Y = 20;
  SPACESHIP_FIRE_KEY = 44;

  { Keyboard }
  KEY_ESC = 41;
  KEY_LEFT = 79;
  KEY_RIGHT = 80;

  { Timing }
  FRAME_DELAY_MS = 20;
  INVADER_ACCU_LIMIT = 10;
  PROJECTILE_ACCU_LIMIT = 2;

{---- State ----}

{ Game state }
var
   gameRunning: Boolean;
   keys: PUInt8;

   invader_speed: Integer = INVADER_START_SPEED;
   frame: Integer = 0;
   invaderAccu, projectileAccu: Integer;

   spaceDown: Boolean;
   
   invaders_phase_cnt: Integer;

   shift_Y: Boolean;

   { Invader field }
   invaders: array of TInvaderColumn;
   start_x, end_x: Integer;

   { Spaceship }
   spaceShip: TInvader;

   { Projectiles }
   projectiles: array of TInvader;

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

  {SetColor(Yellow);
  Line(SAFE_LEFT, margin+2, SAFE_LEFT, SCREEN_HEIGHT-margin-2);
  Line(SAFE_RIGHT, margin+2, SAFE_RIGHT, SCREEN_HEIGHT-margin-2);}
end;

function NextFrame(frame:Integer):Integer;
begin
   if frame = 0 then
      Inc(frame)
    else
      Dec(frame);
    NextFrame := frame;
end;

{---- Invader field ----}

function InvaderStep(invader: TInvader): Tpoint;
begin
  InvaderDraw.InvaderHide(invader, BLOCK_SIZE_X, BLOCK_SIZE_Y, frame);
  invader.Coord.X := invader.Coord.X + invader_speed;
  if shift_Y then
    invader.Coord.Y := invader.Coord.Y + INVADERS_VERTICAL_STEP;
  InvaderDraw.InvaderDraw(invader, BLOCK_SIZE_X, BLOCK_SIZE_Y, frame);

  InvaderStep := invader.Coord;
end;

procedure InvadersStep();
var
  i,j: Integer;
begin
  if (start_x + invader_speed < SAFE_LEFT) or (end_x + invader_speed > SAFE_RIGHT) then
    begin
      invader_speed := -1 * invader_speed;
      Inc(invaders_phase_cnt);
      if (invaders_phase_cnt > INVADERS_PHASE) then
        begin
          invaders_phase_cnt := 0;
          shift_Y := true;
          if invader_speed > 0 then
              invader_speed := invader_speed + 3
          else
              invader_speed := invader_speed - 3;
        end;
    end;

   start_x := start_x + invader_speed;
   end_x   := end_x + invader_speed;

  for i:=0 to High(invaders) do
    for j:=0 to High(invaders[i]) do
      invaders[i,j].Coord := InvaderStep(invaders[i,j]);

  frame := NextFrame(frame);
  Present;
  shift_Y := false;
end;

{---- Initialization ----}
function InitInvadersColumn(x: Integer): TInvaderColumn;
const
  invader_types: array of InvadersFactory.Invaders = (One, Two, Three, Four, Five, Six);
  invader_colors: array of Integer = (Green, Red, Yellow, Blue, Cyan, Magenta);
var
  i: Integer;
  result: array of TInvader;
begin
  SetLength(result, INVADER_ROWS);

  for i:=0 to INVADER_ROWS-1 do
    begin
      result[i] := CreateInvader(invader_types[i], invader_colors[i]);
      result[i].Coord.X := x;
      result[i].Coord.Y := SAFE_TOP * (i*2+1) + Y_ROW_DISTANCE;
    end;

    InitInvadersColumn := result;
end;

procedure InitInvaders;
var
  i: Integer;
  x: Integer;
begin

  SetLength(invaders,INVADER_COLS);

  for i:=0 to INVADER_COLS-1 do
  begin
    x:= SAFE_LEFT + (11 * (BLOCK_SIZE_X + 1) + X_COL_DISTANCE)*i;
    invaders[i] := InitInvadersColumn(x);
  end;
end;

{---- Spaceship ----}

procedure DrawSpaceShip;
begin
    InvaderDraw.InvaderDraw(spaceShip, BLOCK_SIZE_X, BLOCK_SIZE_Y, 0);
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
  spaceShip.Coord.Y := SAFE_BOTTOM - SPACESHIP_START_OFFSET_Y;
  spaceShip.Color := Green;
end;

{---- Projectiles ----}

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
      InvaderDraw.InvaderHide(projectiles[i], BLOCK_SIZE_X, BLOCK_SIZE_Y, 0);

      projectiles[i].Coord.Y := projectiles[i].Coord.Y - PROJECTILE_SPEED;

      if (projectiles[i].Coord.Y < SAFE_TOP) then
        Delete(projectiles, i, 1)
      else
        InvaderDraw.InvaderDraw(projectiles[i], BLOCK_SIZE_X, BLOCK_SIZE_Y, 0);
    end;

  Present;
end;

{---- Collisions ----}

{ Removes the blast area and cleans up leftover cells. }

function DestroyMask(x,y:Integer; mask: InvaderMatrix): InvaderMatrix;
var
  i,j: Integer;
  di,dj: Integer;
  neighbors: Integer;
begin
  
  for i:= 0 to High(mask) do
    for j:=0 to High(mask[i]) do
      if (j-x)*(j-x)+(i-y)*(i-y) <= BLAST_RADIUS*BLAST_RADIUS then
        mask[i,j]:=0;
  
      {Clean leftovers. dont work as expeced yet}
  for i:=0 to High(mask) do
    for j:=0 to High(mask[i]) do
      begin
        neighbors := 0;

        for di:= -1 to 1 do
          for dj:= -1 to 1 do
            if not ((di = 0) and (dj = 0)) and 
               (i + di >= 0) and (j + dj >= 0) and
               (i + di <= High(mask)) and (j+dj <= High(mask[i])) and 
               (mask[i+di,j+dj] > 0) then
                 Inc(neighbors);

         if neighbors < 2 then 
          mask[i,j]:= 0;
      end;

  DestroyMask := mask;
end;

function CheckCollisionsInInvader(invader,projectile: TInvader): Boolean;
var
  x,y: Integer;
  hit: boolean = false;
  cols: Integer;
begin

  cols := High(invader.Mask[0]);
  x:= (projectile.Coord.X - invader.Coord.X) div (BLOCK_SIZE_X + 1);
  y:= (projectile.Coord.Y - invader.Coord.Y) div (BLOCK_SIZE_Y + 1);

  if x > cols then
    begin
      CheckCollisionsInInvader := false;
      Exit;
    end;
  hit := invader.Mask[y, cols-x] > 0;
  
  if hit then
  begin
    invader.Mask := DestroyMask(cols-x, y, invader.Mask);
  end;

  CheckCollisionsInInvader := hit;
end;

{ Bottom Y coordinate of the invader mask, in screen pixels. }
function InvaderExtentY(invader: TInvader): Integer;
begin
  InvaderExtentY := invader.Coord.Y + High(invader.Mask) * (BLOCK_SIZE_Y + 1);
end;

procedure CheckCollisions;
var
  i, j: Integer;
  delta, col: Integer;
  hit: Boolean = false;
begin
  for i:=0 to High(projectiles) do
    begin
      delta := projectiles[i].Coord.X - start_x;
      if (delta < 0) or (projectiles[i].Coord.X >= end_x) then break;

      col := delta div (INVADER_COL_WIDTH + X_COL_DISTANCE);
      for j:=High(invaders[col]) downto 0 do
        begin
           if (projectiles[i].Coord.Y >= invaders[col,j].Coord.Y) and (projectiles[i].Coord.Y < InvaderExtentY(invaders[col,j])) then 
           begin
             hit := CheckCollisionsInInvader(invaders[col,j], projectiles[i]);
             break;
           end;
        end; 
 
      if hit then 
      begin
        InvaderDraw.InvaderHide(projectiles[i], BLOCK_SIZE_X, BLOCK_SIZE_Y, 0);
        Delete(projectiles,i,1);

        break;
      end;
    end;
end;

{ Initial right edge of the invader field, in screen pixels. }
function InvaderEndX: Integer;
begin
  InvaderEndX := invaders[0, High(invaders[0])].Coord.X + INVADER_COLS * INVADER_COL_WIDTH + X_COL_DISTANCE * (INVADER_COLS-1);
end;

{---- Main loop ----}

{ Reads the keyboard state; must be called after PumpEvents. }
procedure HandleInput;
begin
  if (keys[KEY_ESC] <> 0) then
    gameRunning := false;

  if (keys[KEY_LEFT] <> 0) then
    MoveSpaceShip(SPACESHIP_SPEED);

  if (keys[KEY_RIGHT] <> 0) then
    MoveSpaceShip(-SPACESHIP_SPEED);

  if (keys[SPACESHIP_FIRE_KEY] <> 0) and not spaceDown then 
    Fire;

  spaceDown := keys[SPACESHIP_FIRE_KEY] <> 0;  
end;

{ Advances the invaders and the projectiles according to the accumulators. }
procedure GameStep;
begin
  Delay(FRAME_DELAY_MS);

  Inc(invaderAccu);
  if (invaderAccu > INVADER_ACCU_LIMIT) then
  begin
    InvadersStep;
    invaderAccu := 0;
  end;

  Inc(projectileAccu);
  if (projectileAccu > PROJECTILE_ACCU_LIMIT) then
  begin
    projectileAccu := 0;
    SetAutoPresent(false);
    ProjectilesStep;
    CheckCollisions;
  end;
end;

begin

  invaderAccu := 0;
  projectileAccu := 0;

  gameRunning := True;

  InitGraph(SCREEN_WIDTH, SCREEN_HEIGHT);

  DrawBorder(MARGIN, Green);
  SetAutoPresent(False);

  InitSpaceShip;
  InitInvaders;

  DrawSpaceShip;

  keys := GetKeyboardState;
  spaceDown := false;
  
  start_x := invaders[0,0].Coord.X; 
  end_x   := InvaderEndX;

  while gameRunning do
  begin
    GameStep;

    PumpEvents;
    HandleInput;
  end;
  CloseGraph;

end.
