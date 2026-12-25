unit InvadersFactory;

interface

type
  TPoint = record
      X: Integer;
      Y: Integer;
  end;

  Invaders = ( One :=1, Two, Three, Four, Five, Six );
  InvaderMatrix = array of array of Byte;
  InvaderFrames = array of InvaderMatrix;
  TInvader = record
    Frames: InvaderFrames;
    Mask:  InvaderMatrix;
    Coord: TPoint;
    Color: Integer;
  end;

function CreateSpaceShip: TInvader;
function CreateInvader(invader_type:Invaders; color:Integer): TInvader;
function CreateProjectile(x,y: Integer; color:Integer): TInvader;
function CreateGameOver(x,y: Integer; color: Integer): TInvader;

implementation

const
  OneMatrix: InvaderMatrix = (
    (0,0,1,0,0,0,0,0,1,0,0),
    (0,0,0,1,0,0,0,1,0,0,0),
    (0,0,1,1,1,1,1,1,1,0,0),
    (0,1,1,0,1,1,1,0,1,1,0),
    (1,1,1,1,1,1,1,1,1,1,1),
    (1,0,1,1,1,1,1,1,1,0,1),
    (1,0,1,0,0,0,0,0,1,0,1),
    (0,0,0,1,1,0,1,1,0,0,0)
  );

  OneMatrix_2: InvaderMatrix = (
    (0,0,0,0,1,0,1,0,0,0,0),
    (1,0,0,1,0,0,0,1,0,0,1),
    (1,0,1,1,1,1,1,1,1,0,1),
    (1,1,1,0,1,1,1,0,1,1,1),
    (0,1,1,1,1,1,1,1,1,1,0),
    (0,0,1,1,1,1,1,1,1,0,0),
    (0,0,1,0,0,0,0,0,1,0,0),
    (1,1,0,0,0,0,0,0,0,1,1)
  );

  TwoMatrix: InvaderMatrix = (
    (0,0,0,1,1,1,0,0,0),
    (0,0,1,1,1,1,1,0,0),
    (0,1,1,1,1,1,1,1,0),
    (1,1,0,1,1,1,0,1,1),
    (1,1,1,1,1,1,1,1,1),
    (0,1,0,1,1,1,0,1,0),
    (1,0,0,0,0,0,0,0,1),
    (0,1,0,0,0,0,0,1,0),
    (0,0,1,0,0,0,1,0,0)
  );

  TwoMatrix_2: InvaderMatrix = (
    (0,0,0,1,1,1,0,0,0),
    (0,0,1,1,1,1,1,0,0),
    (0,1,1,1,1,1,1,1,0),
    (1,1,0,1,1,1,0,1,1),
    (1,1,1,1,1,1,1,1,1),
    (0,1,0,1,1,1,0,1,0),
    (0,0,1,0,0,0,1,0,0),
    (0,1,0,0,0,0,0,1,0),
    (1,0,0,0,0,0,0,0,1)
  );

  ThreeMatrix: InvaderMatrix = (
    (0,0,1,1,1,1,1,0,0),
    (0,1,1,1,1,1,1,1,0),
    (1,1,1,1,1,1,1,1,1),
    (1,0,0,1,1,1,0,0,1),
    (1,1,1,1,1,1,1,1,1),
    (0,0,1,0,0,0,1,0,0),
    (0,1,0,1,1,1,0,1,0),
    (1,0,0,0,0,0,0,0,1)
  );

  ThreeMatrix_2: InvaderMatrix = (
    (0,0,1,1,1,1,1,0,0),
    (0,1,1,1,1,1,1,1,0),
    (1,1,1,1,1,1,1,1,1),
    (1,0,0,1,1,1,0,0,1),
    (1,1,1,1,1,1,1,1,1),
    (1,0,0,0,0,0,0,0,1),
    (0,1,0,1,1,1,0,1,0),
    (0,0,1,0,0,0,1,0,0)
  );

  FourMatrix: InvaderMatrix = (
    (0,0,0,1,0,0,1,0,0,0),
    (0,0,1,1,1,1,1,1,0,0),
    (0,1,1,1,1,1,1,1,1,0),
    (1,1,1,0,1,1,0,1,1,1),
    (1,0,1,1,1,1,1,1,0,1),
    (1,0,1,1,1,1,1,1,0,1),
    (0,0,0,1,0,0,1,0,0,0),
    (0,0,1,1,0,0,1,1,0,0)
  );

  FourMatrix_2: InvaderMatrix = (
    (1,0,0,1,0,0,1,0,0,1),
    (1,0,1,1,1,1,1,1,0,1),
    (1,1,1,1,1,1,1,1,1,1),
    (0,1,1,0,1,1,0,1,1,0),
    (0,0,1,1,1,1,1,1,0,0),
    (0,0,1,1,1,1,1,1,0,0),
    (0,0,1,0,0,0,0,1,0,0),
    (0,0,1,1,0,0,1,1,0,0)
  );

  FiveMatrix: InvaderMatrix = (
    (0,0,1,0,0,0,0,1,0,0),
    (1,0,0,1,0,0,1,0,0,1),
    (1,0,1,1,1,1,1,1,0,1),
    (1,1,1,0,1,1,0,1,1,1),
    (1,1,1,0,1,1,0,1,1,1),
    (0,1,1,1,1,1,1,1,1,0),
    (0,1,0,1,0,0,1,0,1,0),
    (1,1,0,0,0,0,0,0,1,1)
  );

  FiveMatrix_2: InvaderMatrix = (
    (1,0,0,0,1,1,0,0,0,1),
    (1,0,0,1,0,0,1,0,0,1),
    (1,0,1,1,1,1,1,1,0,1),
    (1,1,1,0,1,1,0,1,1,1),
    (0,1,1,0,1,1,0,1,1,0),
    (0,1,1,1,1,1,1,1,1,0),
    (0,1,0,1,0,0,1,0,1,0),
    (0,1,1,0,0,0,0,1,1,0)
  );

  SixMatrix: InvaderMatrix = (
    (0,0,0,0,1,0,0,0,0),
    (0,0,0,1,1,1,0,0,0),
    (0,0,1,1,1,1,1,0,0),
    (0,1,1,1,1,1,1,1,0),
    (1,1,0,0,1,0,0,1,1),
    (1,1,1,1,1,1,1,1,1),
    (0,0,1,1,1,1,1,0,0),
    (0,1,0,0,1,0,0,1,0),
    (1,0,0,1,0,1,0,0,1)
  );

  SixMatrix_2: InvaderMatrix = (
    (0,0,0,1,1,1,0,0,0),
    (0,0,1,1,1,1,1,0,0),
    (0,1,1,1,1,1,1,1,0),
    (0,1,0,0,1,0,0,1,0),
    (1,1,1,1,1,1,1,1,1),
    (0,1,1,1,1,1,1,1,0),
    (0,0,1,1,1,1,1,0,0),
    (1,1,0,0,1,0,0,1,1),
    (0,0,1,1,0,1,1,0,0)
  );

  SpaceShipMatrix: InvaderMatrix = (
    (0,0,0,0,1,1,0,0,0,0),
    (0,0,0,1,1,1,1,0,0,0),
    (0,0,0,1,1,1,1,0,0,0),
    (0,0,1,1,1,1,1,1,0,0),
    (0,0,0,1,1,1,1,0,0,0),
    (0,0,0,1,1,1,1,0,0,0),
    (1,1,1,1,1,1,1,1,1,1),
    (0,1,1,1,1,1,1,1,1,0),
    (1,1,1,1,1,1,1,1,1,1),
    (1,1,1,1,1,1,1,1,1,1)
  );

  ProjectileMatrix: InvaderMatrix = (
   (1),
   (1),
   (1),
   (1)
  );

  GameOverMatrix: InvaderMatrix = (
    (0,0,1,1,1,0,0,0,0,0,0,1,0,0,0,0,1,0,0,0,0,0,1,0,0,1,1,1,1,1,0,0,0,0,0,0,1,1,1,0,0,0,0,1,0,0,0,1,0,0,1,1,1,1,1,0,0,1,1,1,1,0),
    (0,1,0,0,0,1,0,0,0,0,1,0,1,0,0,0,1,1,0,0,0,1,1,0,0,1,0,0,0,0,0,0,0,0,0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,1,0,0,0,0,0,0,1,0,0,0,1),
    (1,0,0,0,0,0,0,0,0,0,1,0,1,0,0,0,1,0,1,0,1,0,1,0,0,1,0,0,0,0,0,0,0,0,1,0,0,0,0,0,1,0,0,1,0,0,0,1,0,0,1,0,0,0,0,0,0,1,0,0,0,1),
    (1,0,0,0,1,1,1,0,0,1,1,1,1,1,0,0,1,0,0,1,0,0,1,0,0,1,1,1,1,1,0,0,0,0,1,0,0,0,0,0,1,0,0,1,0,0,0,1,0,0,1,1,1,1,1,0,0,1,1,1,1,1),
    (1,0,0,0,0,0,1,0,0,1,0,0,0,1,0,0,1,0,0,0,0,0,1,0,0,1,0,0,0,0,0,0,0,0,1,0,0,0,0,0,1,0,0,0,1,0,1,0,0,0,1,0,0,0,0,0,0,1,0,1,0,0),
    (0,1,0,0,0,1,0,0,0,1,0,0,0,1,0,0,1,0,0,0,0,0,1,0,0,1,0,0,0,0,0,0,0,0,0,1,0,0,0,1,0,0,0,0,1,0,1,0,0,0,1,0,0,0,0,0,0,1,0,0,1,0),
    (0,0,1,1,1,0,0,0,0,1,0,0,0,1,0,0,1,0,0,0,0,0,1,0,0,1,1,1,1,1,0,0,0,0,0,0,1,1,1,0,0,0,0,0,0,1,0,0,0,0,1,1,1,1,1,0,0,1,0,0,0,1)
  );

function SetFrames(frame1,frame2: InvaderMatrix): InvaderFrames;
var
  res: InvaderFrames;
begin
  SetLength(res,2);
  res[0] := frame1;
  res[1] := frame2;

  SetFrames := res;
end;

function CreateFrames(invader_type:Invaders):InvaderFrames;
begin
   case invader_type of
      One:   CreateFrames := SetFrames(OneMatrix, OneMatrix_2);
      Two:   CreateFrames := SetFrames(TwoMatrix, TwoMatrix_2);
      Three: CreateFrames := SetFrames(ThreeMatrix, ThreeMatrix_2);
      Four:  CreateFrames := SetFrames(FourMatrix, FourMatrix_2);
      Five:  CreateFrames := SetFrames(FiveMatrix, FiveMatrix_2);
      Six:   CreateFrames := SetFrames(SixMatrix, SixMatrix_2);
  else
     SetLength(CreateFrames, 0);
   end;
end;

function MaskValue(y,x: Integer; frames: InvaderFrames): Integer;
var 
  i: Integer;
  res: Integer;
begin
  res := 0;
  for i:=0 to High(frames) do
  begin
    if frames[i][y,x] > 0 then
    begin
      res := 1;
      Break;
    end;
  end;

  MaskValue := res;
end;

function CreateMask(frames:InvaderFrames): InvaderMatrix;
var 
  res: InvaderMatrix;
  i,j: Integer;
  n,m: Integer;
begin
  SetLength(res, 0);
  if Length(frames) = 0 then Exit(res);
  if (Length(frames[0]) = 0) or (Length(frames[0][0]) = 0) then Exit(res);
  n := Length(frames[0]);
  m := Length(frames[0][0]);
  SetLength(res, n);
  for i:=0 to n-1 do
  begin
    SetLength(res[i], m);
    for j:=0 to m-1 do
      res[i,j] := MaskValue(i,j, frames);
  end;

  CreateMask := res;
end;

function CreateSpaceShip: TInvader;
var
  res: TInvader;
begin
  res.Color := 0;
  res.Coord.X := 0;
  res.Coord.Y := 0;
  SetLength(res.Frames,1);
  res.Frames[0] := SpaceShipMatrix;
  res.Mask := CreateMask(res.Frames);

  CreateSpaceShip := res;
end;

function CreateInvader(invader_type:Invaders; color: Integer): TInvader;
var
  res: TInvader;
begin
  res.Coord.X := 0;
  res.Coord.Y := 0;
  res.Color := color;
  res.Frames := CreateFrames(invader_type);
  if Length(res.Frames) = 0 then
  begin
    SetLength(res.Mask, 0);
    Exit(res);
  end;
  res.Mask := CreateMask(res.Frames);
  CreateInvader := res;
end;

function CreateProjectile(x,y:Integer; color:Integer): TInvader;
var 
  res: TInvader;
begin
  res.Coord.X := x;
  res.Coord.Y := y;
  res.Color := color;
  SetLength(res.Frames,1);
  res.Frames[0] := ProjectileMatrix;
  res.Mask := CreateMask(res.Frames);


  CreateProjectile := res;
end;

function CreateGameOver(x,y: Integer; color: Integer): TInvader;
var 
  res:TInvader;
begin
  res.Coord.X := x;
  res.Coord.Y := y;
  res.Color := color;
  SetLength(res.Frames,1);
  res.Frames[0] := GameOverMatrix;
  res.Mask := CreateMask(res.Frames);

  CreateGameOver := res;
end;

end.
