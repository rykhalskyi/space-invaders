unit InvadersFactory;

interface

type
  Invaders = ( One :=1, Two, Three );
  InvaderMatrix = array of array of Byte;

function Create(invader_type:Invaders):InvaderMatrix;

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


end.
