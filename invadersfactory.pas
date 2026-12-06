unit InvadersFactory;

interface

type
  Invaders = ( One :=1 );
  InvaderMatrix = array of array of Byte;

function Create(invader_type:Invaders):InvaderMatrix;

implementation

const
  OneMatrix: array[0..7,0..12] of Byte = (
    (0,0,1,0,0,0,0,0,0,0,1,0,0),
    (0,0,0,1,0,0,0,0,0,1,0,0,0),
    (0,0,1,1,1,1,1,1,1,1,1,0,0),
    (0,1,1,0,1,1,1,1,1,0,1,1,0),
    (1,1,1,1,1,1,1,1,1,1,1,1,1),
    (1,0,1,1,1,1,1,1,1,1,1,0,1),
    (1,0,1,0,0,0,0,0,0,0,1,0,1),
    (0,0,0,1,1,0,0,0,1,1,0,0,0)
  );

function MakeEmptyMatrix(rows, cols: Byte): InvaderMatrix;
var
   i,j:Byte;
begin
  SetLength(MakeEmptyMatrix, rows);
  for i:=0 to rows-1 do
    SetLength(MakeEmptyMatrix[i], cols);

   for i:=0 to rows-1 do
     for j:=0 to cols-1 do
       MakeEmptyMatrix[i,j] := 0;
end;

function MakeInvaderOne: InvaderMatrix;
var
  invader: InvaderMatrix;
  i,j:Integer;
begin
  invader := MakeEmptyMatrix(13,8);

  for i:=0 to 7 do
    for j:=0 to 13 do
      invader[j,i] := OneMatrix[i,j];

  MakeInvaderOne := invader;
end;

function Create(invader_type:Invaders):InvaderMatrix;
begin
   case invader_type of
      One: Create := MakeInvaderOne;
   else
      SetLength(Create,0);
   end;
end;


end.
