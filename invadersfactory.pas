unit InvadersFactory;

interface

type
  Invaders = ( One :=1, Two, Three );
  InvaderMatrix = array of array of Byte;
  InvaderFrames = array of InvaderMatrix;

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


function SetFrames(frame1,frame2: InvaderMatrix): InvaderFrames;
begin
  SetLength(SetFrames,2);
  SetFrames[0] := frame1;
  SetFrames[1] := frame2;
end;

function CreateFrames(invader_type:Invaders):InvaderFrames;
begin
   case invader_type of
      One:   CreateFrames := SetFrames(OneMatrix, OneMatrix_2);
      Two:   CreateFrames := SetFrames(TwoMatrix, TwoMatrix_2);
      Three: CreateFrames := SetFrames(ThreeMatrix, ThreeMatrix_2);
  else
     SetLength(CreateFrames, 0);
   end;
end;

end.
