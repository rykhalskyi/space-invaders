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
  result: InvaderFrames;
begin
  SetLength(result,2);
  result[0] := frame1;
  result[1] := frame2;

  SetFrames := result;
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
  result: Integer;
begin
  result := 0;
  for i:=0 to High(frames) do
  begin
    result := result + frames[i][y,x];
  end;

  MaskValue := result;
end;

function CreateMask(frames:InvaderFrames): InvaderMatrix;
var 
  result: InvaderMatrix;
  i,j: Integer;
  n,m: Integer;
begin
  if (Length(frames) = 0) or (Length(frames[0]) = 0) or (Length(frames[0][0]) = 0) then
  begin
    CreateMask := result;
    Exit;
  end;

  n := Length(frames[0]);
  m := Length(frames[0][0]);
  SetLength(result, n);
  for i:=0 to n-1 do
  begin
    SetLength(result[i], m);
    for j:=0 to m-1 do
      result[i,j] := MaskValue(i,j, frames);
  end;

  CreateMask := result;
end;

function CreateSpaceShip: TInvader;
var
  result: TInvader;
begin
  SetLength(result.Frames,1);
  result.Frames[0] := SpaceShipMatrix;
  result.Mask := CreateMask(result.Frames);

  CreateSpaceShip := result;
end;

function CreateInvader(invader_type:Invaders; color: Integer): TInvader;
var
  result: TInvader;
begin
  result.Frames := CreateFrames(invader_type);
  result.Mask := CreateMask(result.Frames);
  result.Color  := color;
  CreateInvader := result;
end;

function CreateProjectile(x,y:Integer; color:Integer): TInvader;
var 
  result: TInvader;
begin
  result.Coord.X := x;
  result.Coord.Y := y;
  result.color := color;
  SetLength(result.Frames,1);
  result.Frames[0] := ProjectileMatrix;
  result.Mask := CreateMask(result.Frames);


  CreateProjectile := result;
end;

function CreateGameOver(x,y: Integer; color: Integer): TInvader;
var 
  result:TInvader;
begin
  result.Coord.X := x;
  result.Coord.Y := y;
  result.Color := color;
  SetLength(result.Frames,1);
  result.Frames[0] := GameOverMatrix;
  result.Mask := CreateMask(result.Frames);

  CreateGameOver := result;
end;

end.
