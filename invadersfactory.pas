unit InvadersFactory;

interface

type
  Invaders = ( One :=1, Two, Three );
  InvaderMatrix = array of array of Byte;
  InvaderFrames = array of InvaderMatrix;

function Create(invader_type:Invaders):InvaderMatrix;
function CreateFrames(invader_type:Invaders):InvaderFrames;

implementation

const
  OneMatrix: InvaderMatrix = (
    (0,0,1,0,0,0,0,0,0,0,1,0,0),
    (0,0,0,1,0,0,0,0,0,1,0,0,0),
    (0,0,1,1,1,1,1,1,1,1,1,0,0),
    (0,1,1,0,1,1,1,1,1,0,1,1,0),
    (1,1,1,1,1,1,1,1,1,1,1,1,1),
    (1,0,1,1,1,1,1,1,1,1,1,0,1),
    (1,0,1,0,0,0,0,0,0,0,1,0,1),
    (0,0,0,1,1,0,0,0,1,1,0,0,0)
  );

  OneMatrix_2: InvaderMatrix = (
    (0,0,0,0,1,0,0,0,1,0,0,0,0),
    (1,0,0,1,0,0,0,0,0,1,0,0,1),
    (1,0,1,1,1,1,1,1,1,1,1,0,1),
    (1,1,1,0,1,1,1,1,1,0,1,1,1),
    (0,1,1,1,1,1,1,1,1,1,1,1,0),
    (0,0,1,1,1,1,1,1,1,1,1,0,0),
    (0,0,1,0,0,0,0,0,0,0,1,0,0),
    (1,1,0,0,0,0,0,0,0,0,0,1,1)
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


function Create(invader_type:Invaders):InvaderMatrix;
begin

   case invader_type of
      One: Create := OneMatrix;
      Two: Create := TwoMatrix;
      Three: Create := ThreeMatrix;
   else
      SetLength(Create,0);
   end;
end;

function CreateFrames(invader_type:Invaders):InvaderFrames;
begin
   case invader_type of
      One: 
      begin 
        SetLength(CreateFrames,2);
        CreateFrames[0] := OneMatrix;
        CreateFrames[1] := OneMatrix_2;
      end;
  else
     SetLength(CreateFrames, 0);
   end;
end;

end.
