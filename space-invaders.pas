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
  INVADERS_VERTICAL_STEP = 15;

  INVADER_ROWS = 6;
  INVADER_COLS = 10;

  INVADER_COL_WIDTH = 11 * (BLOCK_SIZE_X + 1); {11 is the widest invador }
  BLAST_RADIUS = 4;

var
   invaders: array of TInvaderColumn;
   spaceShip: TInvader;
   projectiles: array of TInvader;
   invader_projectiles: array of TInvader;

   gameRunning: Boolean;
   keys: PUInt8;

   invader_speed: Integer = INVADER_START_SPEED;
   frame: Integer = 0;
   start_x, end_x: Integer;
   invaderAccu, projectileAccu: Integer;

   spaceDown: Boolean;

   invaders_phase_cnt: Integer;

   shift_Y: Boolean;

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

procedure DrawGameOver;
var 
  i,j: Integer;
  gameOver: TInvader;
begin
  for i:=0 to High(invaders) do 
    for j:=0 to High(invaders[i]) do
      InvaderDraw.InvaderHide(invaders[i][j], BLOCK_SIZE_X, BLOCK_SIZE_Y, frame);

  gameOver := CreateGameOver(SCREEN_WIDTH div 2 - 70, SCREEN_HEIGHT div 2 - 20,Red);
  InvaderDraw.InvaderDraw(gameOver, BLOCK_SIZE_X, BLOCK_SIZE_Y, 0);

  Present;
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
              invader_speed := invader_speed + 1
          else
              invader_speed := invader_speed - 1;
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

// Initialization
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

// Spaceship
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
  for i:=High(projectiles) downto 0 do
    begin
      InvaderDraw.InvaderHide(projectiles[i], BLOCK_SIZE_X, BLOCK_SIZE_Y, 0);

      projectiles[i].Coord.Y := projectiles[i].Coord.Y - PROJECTILE_SPEED;

      if (projectiles[i].Coord.Y < SAFE_TOP) then
        Delete(projectiles, i, 1)
      else
        InvaderDraw.InvaderDraw(projectiles[i], BLOCK_SIZE_X, BLOCK_SIZE_Y, 0);
    end;

    for i:=High(invader_projectiles) downto 0 do
      begin
        InvaderDraw.InvaderHide(invader_projectiles[i], BLOCK_SIZE_X, BLOCK_SIZE_Y, 0);

        invader_projectiles[i].Coord.Y := invader_projectiles[i].Coord.Y + PROJECTILE_SPEED;

        if invader_projectiles[i].Coord.Y > SAFE_BOTTOM then 
          Delete(invader_projectiles, i, 1)
        else
          InvaderDraw.InvaderDraw(invader_projectiles[i], BLOCK_SIZE_X, BLOCK_SIZE_Y, 0);
      end;

  Present;
end;

{Collison and destroy}

function DestroyInvaderIfLeftOver(invader: TInvader): InvaderMatrix;
var
   i,j:Integer;
   pixelsLeft: Integer;
begin
   pixelsLeft := 0;

   for i:=0 to High(invader.Mask) do
      for j:=0 to High(invader.Mask[i]) do
         if (invader.Mask[i,j]>0) and (invader.Frames[0][i,j]>0) then Inc(PixelsLeft);

   if pixelsLeft <= 5 then
      for i:=0 to High(invader.Mask) do
          for j:=0 to High(invader.Mask[i]) do
            invader.Mask[i,j] := 0;

  DestroyInvaderIfLeftOver := invader.Mask;
end;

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
  cols, rows: Integer;
begin
  if (Length(invader.Mask) = 0) or (Length(invader.Mask[0]) = 0) then
    begin
      CheckCollisionsInInvader := false;
      Exit;
    end;

  cols := High(invader.Mask[0]);
  rows := High(invader.Mask);
  x:= (projectile.Coord.X - invader.Coord.X) div (BLOCK_SIZE_X + 1);
  y:= (projectile.Coord.Y - invader.Coord.Y) div (BLOCK_SIZE_Y + 1);

  if (x < 0) or (x > cols) or (y < 0) or (y > rows) then
    begin
      CheckCollisionsInInvader := false;
      Exit;
    end;
  hit := invader.Mask[y, x] > 0;

  if hit then
  begin
    invader.Mask := DestroyMask(x, y, invader.Mask);
    invader.Mask := DestroyInvaderIfLeftOver(invader);
  end;

  CheckCollisionsInInvader := hit;
end;

procedure CheckCollisions;
var i,j:Integer;
    delta,col: Integer;
    hit: Boolean = false;
    endy: Integer;
begin
  for i:=0 to High(projectiles) do
    begin
      hit := false;
      delta := projectiles[i].Coord.X - start_x;
      if (delta < 0) or (projectiles[i].Coord.X >= end_x) then Continue;

      col := delta div (INVADER_COL_WIDTH + X_COL_DISTANCE);
      if (col < 0) or (col > High(invaders)) or (Length(invaders[col]) = 0) then
        Continue;

      for j:=High(invaders[col]) downto 0 do
        begin
           endy := invaders[col,j].Coord.Y + High(invaders[col,j].Mask) * (BLOCK_SIZE_Y + 1);
           if (projectiles[i].Coord.Y >= invaders[col,j].Coord.Y) and (projectiles[i].Coord.Y < endY) then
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

function CheckSpaceShipCollision: Boolean;
var
  i: Integer;
begin
  for i:=0 to High(invader_projectiles) do
    if (invader_projectiles[i].Coord.X >= spaceShip.Coord.X) and 
       (invader_projectiles[i].Coord.X <= spaceShip.Coord.X + 20) and
       (invader_projectiles[i].Coord.Y >= spaceShip.Coord.Y) then
         begin
           CheckSpaceShipCollision := true;
           exit;
         end;
  CheckSpaceShipCollision := false; 
end;

function IsInvaderAlive(col, row: Integer): Boolean;
var
  i,j: Integer;
  mask: InvaderMatrix;
begin
  if (col < 0) or (row < 0) or (col > High(invaders)) or (row > High(invaders[col])) then
    begin
      IsInvaderAlive := false;
      Exit;
    end;

    mask := invaders[col][row].Mask; 

   for i:=0 to High(mask) do
     for j:=0 to High(mask[i]) do
       if mask[i][j] > 0 then
         begin
           IsInvaderAlive := true;
           Exit;
         end;

   IsInvaderAlive:= false;
end;

procedure InvaderFire;
var
  col,row: Integer;
  projectile: TInvader;
begin
  if Random(100) > 20 then Exit;

  col := Random(INVADER_COLS);
  row := Random(INVADER_ROWS);

  if not IsInvaderAlive(col,row) then Exit;

  SetLength(invader_projectiles, Length(invader_projectiles) + 1);
  projectile :=  CreateProjectile(invaders[col][row].Coord.x+10, invaders[col][row].Coord.Y+12, Green);
  invader_projectiles[High(invader_projectiles)] := projectile;

end;

function IsGameOver:boolean;
var
  col, row: Integer;
begin
  IsGameOver := true;
  if Length(invaders) = 0 then Exit;

  for col:=0 to High(invaders) do
    for row:=0 to High(invaders[col]) do
      if invaders[col][row].Coord.Y + 9*(BLOCK_SIZE_Y+1) > SAFE_BOTTOM - 20 then
        Exit;

  IsGameOver := false;
end;

begin
  Randomize;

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
  end_x   := invaders[0, High(invaders[0])].Coord.X + INVADER_COLS * INVADER_COL_WIDTH + X_COL_DISTANCE * (INVADER_COLS-1);

  while gameRunning do
  begin
    Delay(20);

    Inc(invaderAccu);
    if (invaderAccu > 10) then
    begin
      InvadersStep;
      InvaderFire;
      invaderAccu := 0;
    end;

    Inc(projectileAccu);
    if (projectileAccu > 2) then
    begin
      projectileAccu := 0;
      SetAutoPresent(false);
      ProjectilesStep;
      CheckCollisions;
      if CheckSpaceShipCollision then gameRunning:=false;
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

    if IsGameOver then gameRunning := false;
  end;

  DrawGameOver;
  Delay(3000);

  CloseGraph;

end.
