
program PiTest;

{$mode objfpc}{$H+}
{$linklib SDL2}

uses
  SysUtils, Math;

const
  SDL_INIT_VIDEO = $00000020;
  SDL_WINDOW_FULLSCREEN_DESKTOP = $00001001;
  SDL_WINDOWPOS_UNDEFINED = $1FFF0000;
  SDL_RENDERER_SOFTWARE = $00000001;

type
  PSDL_Window = Pointer;
  PSDL_Renderer = Pointer;

function SDL_Init(flags: LongWord): LongInt; cdecl; external 'SDL2';
procedure SDL_Quit; cdecl; external 'SDL2';

function SDL_GetError: PChar; cdecl; external 'SDL2';

function SDL_CreateWindow(title: PChar;
  x, y, w, h: LongInt;
  flags: LongWord): PSDL_Window; cdecl; external 'SDL2';

procedure SDL_DestroyWindow(window: PSDL_Window);
  cdecl; external 'SDL2';

function SDL_CreateRenderer(window: PSDL_Window;
  index: LongInt; flags: LongWord): PSDL_Renderer;
  cdecl; external 'SDL2';

procedure SDL_DestroyRenderer(renderer: PSDL_Renderer);
  cdecl; external 'SDL2';

function SDL_SetRenderDrawColor(renderer: PSDL_Renderer;
  r, g, b, a: Byte): LongInt; cdecl; external 'SDL2';

function SDL_RenderClear(renderer: PSDL_Renderer): LongInt;
  cdecl; external 'SDL2';

function SDL_RenderDrawLine(renderer: PSDL_Renderer;
  x1, y1, x2, y2: LongInt): LongInt; cdecl; external 'SDL2';

procedure SDL_RenderPresent(renderer: PSDL_Renderer);
  cdecl; external 'SDL2';

procedure SDL_Delay(ms: LongWord); cdecl; external 'SDL2';

var
  Window: PSDL_Window;
  Renderer: PSDL_Renderer;
  i: Integer;
  x1, y1, x2, y2: LongInt;
  angle: Double;

begin
  Window := nil;
  Renderer := nil;

  if SDL_Init(SDL_INIT_VIDEO) <> 0 then
  begin
    WriteLn('SDL_Init: ', SDL_GetError);
    Halt(1);
  end;

  Window := SDL_CreateWindow(
    'Free Pascal on Raspberry Pi',
    SDL_WINDOWPOS_UNDEFINED,
    SDL_WINDOWPOS_UNDEFINED,
    640, 480,
    SDL_WINDOW_FULLSCREEN_DESKTOP
  );

  if Window = nil then
  begin
    WriteLn('Window: ', SDL_GetError);
    SDL_Quit;
    Halt(1);
  end;

  Renderer := SDL_CreateRenderer(
    Window, -1, SDL_RENDERER_SOFTWARE
  );

  if Renderer = nil then
  begin
    WriteLn('Renderer: ', SDL_GetError);
    SDL_DestroyWindow(Window);
    SDL_Quit;
    Halt(1);
  end;

  { Black background }
  SDL_SetRenderDrawColor(Renderer, 0, 0, 0, 255);
  SDL_RenderClear(Renderer);

  { Red horizontal line }
  SDL_SetRenderDrawColor(Renderer, 255, 0, 0, 255);
  SDL_RenderDrawLine(Renderer, 50, 50, 590, 50);

  { Green rectangle }
  SDL_SetRenderDrawColor(Renderer, 0, 255, 0, 255);
  SDL_RenderDrawLine(Renderer, 100, 100, 300, 100);
  SDL_RenderDrawLine(Renderer, 300, 100, 300, 250);
  SDL_RenderDrawLine(Renderer, 300, 250, 100, 250);
  SDL_RenderDrawLine(Renderer, 100, 250, 100, 100);

  { Blue circle }
  SDL_SetRenderDrawColor(Renderer, 0, 100, 255, 255);

  for i := 0 to 359 do
  begin
    angle := i * Pi / 180;
    x1 := 450 + Round(80 * Cos(angle));
    y1 := 200 + Round(80 * Sin(angle));

    angle := (i + 1) * Pi / 180;
    x2 := 450 + Round(80 * Cos(angle));
    y2 := 200 + Round(80 * Sin(angle));

    SDL_RenderDrawLine(Renderer, x1, y1, x2, y2);
  end;

  SDL_RenderPresent(Renderer);

  WriteLn('Graphics displayed for 10 seconds...');
  SDL_Delay(10000);

  SDL_DestroyRenderer(Renderer);
  SDL_DestroyWindow(Window);
  SDL_Quit;
end.

