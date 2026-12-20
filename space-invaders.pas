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

  { Step accumulators: an invader step runs every INVADER_STEP_INTERVAL
    frames, a projectile step every PROJECTILE_STEP_INTERVAL frames. }
  INVADER_STEP_INTERVAL = 10;
  PROJECTILE_STEP_INTERVAL = 2;

  { Keyboard scan codes used by the main loop }
  KEY_ESC = 41;
  KEY_LEFT = 79;
  KEY_RIGHT = 80;
  KEY_FIRE = 44;

  SPACESHIP_STEP_X = 10;

  { Fire position offsets, relative to the spaceship }
  FIRE_OFFSET_X = 10;
  FIRE_OFFSET_Y = 12;

  { Extra speed gained by the invaders every INVADERS_PHASE phases }
  INVADER_SPEED_INCREASE = 3;

  { The invader rows are laid out with a vertical step of SAFE_TOP*(i*ROW_SPAN+1) }
  ROW_SPAN = 2;

  { Keeps the right edge of the spaceship inside SAFE_RIGHT }
  SPACESHIP_HALF_WIDTH = 10;

var
  { Field entities }
  invaders: array of TInvaderColumn;
  spaceShip: TInvader;
  projectiles: array of TInvader;

  gameRunning: Boolean;
  keys: PUInt8;

  spaceDown: Boolean;

  { Invader movement state }
  invader_speed: Integer = INVADER_START_SPEED;
  frame: Integer = 0;
  start_x, end_x: Integer;
  invaders_phase_cnt: Integer;

  { Set for a single frame to make the invaders drop one row }
  shift_Y: Boolean;

  { Step accumulators }
  invaderAccu, projectileAccu: Integer;

{ Field border and animation frame --------------------------------------- }

procedure DrawBorder(margin: Integer; color: Integer);
begin
  if (margin < 0) or (margin > 100) then
    margin := MARGIN;

  SetColor(color);
  Line(margin, margin, margin, SCREEN_HEIGHT - margin);
  Line(margin, margin, SCREEN_WIDTH - margin, margin);
  Line(margin, SCREEN_HEIGHT - margin, SCREEN_WIDTH - margin, SCREEN_HEIGHT - margin);
  Line(SCREEN_WIDTH - margin, margin, SCREEN_WIDTH - margin, SCREEN_HEIGHT - margin);

  {SetColor(Yellow);
  Line(SAFE_LEFT, margin+2, SAFE_LEFT, SCREEN_HEIGHT-margin-2);
  Line(SAFE_RIGHT, margin+2, SAFE_RIGHT, SCREEN_HEIGHT-margin-2);}
end;

{ Ping-pongs between the two invader animation frames }
function NextFrame(frame: Integer): Integer;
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

{ True when the formation, moved by the current speed, would leave the safe area }
function InvadersHitWall: Boolean;
begin
  InvadersHitWall := (start_x + invader_speed < SAFE_LEFT) or
                     (end_x + invader_speed > SAFE_RIGHT);
end;

{ Reverses the formation direction; every INVADERS_PHASE reversals the invaders
  drop one row and gain some speed }
procedure ReverseInvaders;
begin
  invader_speed := -1 * invader_speed;
  Inc(invaders_phase_cnt);
  if (invaders_phase_cnt > INVADERS_PHASE) then
  begin
    invaders_phase_cnt := 0;
    shift_Y := true;
    if invader_speed > 0 then
      invader_speed := invader_speed + INVADER_SPEED_INCREASE
    else
      invader_speed := invader_speed - INVADER_SPEED_INCREASE;
  end;
end;

procedure InvadersStep;
var
  i, j: Integer;
begin
  if InvadersHitWall then
    ReverseInvaders;

  start_x := start_x + invader_speed;
  end_x   := end_x + invader_speed;

  for i := 0 to High(invaders) do
    for j := 0 to High(invaders[i]) do
      invaders[i,j].Coord := InvaderStep(invaders[i,j]);

  frame := NextFrame(frame);
  Present;
  shift_Y := false;
end;

{ Invader initialization ------------------------------------------------- }

function InitInvadersColumn(x: Integer): TInvaderColumn;
const
  invader_types: array of InvadersFactory.Invaders = (One, Two, Three, Four, Five, Six);
  invader_colors: array of Integer = (Green, Red, Yellow, Blue, Cyan, Magenta);
var
  i: Integer;
  column: array of TInvader;
begin
  SetLength(column, INVADER_ROWS);

  for i := 0 to INVADER_ROWS - 1 do
  begin
    column[i] := CreateInvader(invader_types[i], invader_colors[i]);
    column[i].Coord.X := x;
    column[i].Coord.Y := SAFE_TOP * (i * ROW_SPAN + 1) + Y_ROW_DISTANCE;
  end;

  Result := column;
end;

procedure InitInvaders;
var
  i, x: Integer;
begin
  SetLength(invaders, INVADER_COLS);

  for i := 0 to INVADER_COLS - 1 do
  begin
    x := SAFE_LEFT + (INVADER_COL_WIDTH + X_COL_DISTANCE) * i;
    invaders[i] := InitInvadersColumn(x);
  end;
end;

{ SpaceShip -------------------------------------------------------------- }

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
  if (next_x > SAFE_LEFT) and (next_x < SAFE_RIGHT - SPACESHIP_HALF_WIDTH) then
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
  projectile := CreateProjectile(spaceShip.Coord.X + FIRE_OFFSET_X,
                                 spaceShip.Coord.Y - FIRE_OFFSET_Y, Green);
  projectiles[High(projectiles)] := projectile;
end;

{ True once the projectile has left the play field and can be dropped }
function IsProjectileOutOfPlay(const projectile: TInvader): Boolean;
begin
  IsProjectileOutOfPlay := projectile.Coord.Y < SAFE_TOP;
end;

procedure ProjectilesStep;
var
  i: Integer;
begin
  for i := 0 to High(projectiles) do
  begin
    InvaderDraw.InvaderHide(projectiles[i], BLOCK_SIZE_X, BLOCK_SIZE_Y, 0);

    projectiles[i].Coord.Y := projectiles[i].Coord.Y - PROJECTILE_SPEED;

    if IsProjectileOutOfPlay(projectiles[i]) then
      Delete(projectiles, i, 1)
    else
      InvaderDraw.InvaderDraw(projectiles[i], BLOCK_SIZE_X, BLOCK_SIZE_Y, 0);
  end;

  Present;
end;

{ Collisions and destruction --------------------------------------------- }

function DestroyMask(x, y: Integer; mask: InvaderMatrix): InvaderMatrix;
var
  i, j: Integer;
  di, dj: Integer;
  neighbors: Integer;
begin
  { Clear the blast area around the impact }
  for i := 0 to High(mask) do
    for j := 0 to High(mask[i]) do
      if (j - x) * (j - x) + (i - y) * (i - y) <= BLAST_RADIUS * BLAST_RADIUS then
        mask[i, j] := 0;

  { Clean leftovers. dont work as expeced yet }
  for i := 0 to High(mask) do
    for j := 0 to High(mask[i]) do
    begin
      neighbors := 0;

      for di := -1 to 1 do
        for dj := -1 to 1 do
          if not ((di = 0) and (dj = 0)) and
             (i + di >= 0) and (j + dj >= 0) and
             (i + di <= High(mask)) and (j + dj <= High(mask[i])) and
             (mask[i + di, j + dj] > 0) then
            Inc(neighbors);

      if neighbors < 2 then
        mask[i, j] := 0;
    end;

  DestroyMask := mask;
end;

{ Checks whether the projectile hits the given invader and, if so, blows the
  corresponding hole into the invader mask }
function CheckCollisionsInInvader(invader, projectile: TInvader): Boolean;
var
  x, y: Integer;
  hit: boolean = false;
  cols: Integer;
begin
  cols := High(invader.Mask[0]);
  x := (projectile.Coord.X - invader.Coord.X) div (BLOCK_SIZE_X + 1);
  y := (projectile.Coord.Y - invader.Coord.Y) div (BLOCK_SIZE_Y + 1);

  if x > cols then
  begin
    CheckCollisionsInInvader := false;
    Exit;
  end;

  hit := invader.Mask[y, cols - x] > 0;

  if hit then
    invader.Mask := DestroyMask(cols - x, y, invader.Mask);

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
      delta := projectiles[i].Coord.X - start_x;
      if (delta < 0) or (projectiles[i].Coord.X >= end_x) then break;

      col := delta div (INVADER_COL_WIDTH + X_COL_DISTANCE);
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
  end_x   := invaders[0, High(invaders[0])].Coord.X + INVADER_COLS * INVADER_COL_WIDTH + X_COL_DISTANCE * (INVADER_COLS-1);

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
      SetAutoPresent(false);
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
