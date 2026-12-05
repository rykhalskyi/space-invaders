unit InvadersFactory;


interface

uses
  PiGraph;

type
  Invaders = ( One :=1 );
  InvaderMatrix = array of array of Byte;

function Create(invader_type:Invaders):InvaderMatrix;

implementation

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
begin
  invader := MakeEmptyMatrix(8,13);
  invader[0,2] := 1;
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
