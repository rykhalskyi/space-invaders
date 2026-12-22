
unit PiGraph;

{$mode objfpc}{$H+}

interface

uses
  SysUtils;

const
  { Borland/Turbo Pascal style 16-colour palette }
  Black        = 0;
  Blue         = 1;
  Green        = 2;
  Cyan         = 3;
  Red          = 4;
  Magenta      = 5;
  Brown        = 6;
  LightGray    = 7;
  DarkGray     = 8;
  LightBlue    = 9;
  LightGreen   = 10;
  LightCyan    = 11;
  LightRed     = 12;
  LightMagenta = 13;
  Yellow       = 14;
  White        = 15;

type
  PUInt8 = ^UInt8;

procedure InitGraph(Width, Height: Integer);
procedure CloseGraph;

procedure SetColor(Color: Integer);
procedure SetBkColor(Color: Integer);

procedure ClearDevice;
procedure PutPixel(X, Y, Color: Integer);
function GetPixel(X, Y: Integer): Integer;

procedure Line(X1, Y1, X2, Y2: Integer);
procedure Rectangle(X1, Y1, X2, Y2: Integer);
procedure Circle(X, Y, Radius: Integer);

function GetMaxX: Integer;
function GetMaxY: Integer;

procedure Delay(ms: Integer);

procedure SetAutoPresent(Auto: Boolean);
procedure Present;

procedure PumpEvents;
function GetKeyboardState: PUInt8;

implementation

const
  SDL_INIT_VIDEO = $00000020;
  SDL_WINDOW_FULLSCREEN_DESKTOP = $00001001;
  SDL_RENDERER_SOFTWARE = $00000001;

  SDL_PIXELFORMAT_ARGB8888 = $16362004;
  SDL_TEXTUREACCESS_STREAMING = 1;

type
  PSDLWindow = Pointer;
  PSDLRenderer = Pointer;
  PSDLTexture = Pointer;

  PLongWord = ^LongWord;
  
function SDL_Init(Flags: LongWord): Integer;
  cdecl; external 'SDL2';

procedure SDL_Quit;
  cdecl; external 'SDL2';

function SDL_CreateWindow(Title: PChar; X, Y, W, H: Integer;
  Flags: LongWord): PSDLWindow;
  cdecl; external 'SDL2';

procedure SDL_DestroyWindow(Window: PSDLWindow);
  cdecl; external 'SDL2';

function SDL_CreateRenderer(Window: PSDLWindow; Index: Integer;
  Flags: LongWord): PSDLRenderer;
  cdecl; external 'SDL2';

procedure SDL_DestroyRenderer(Renderer: PSDLRenderer);
  cdecl; external 'SDL2';

function SDL_CreateTexture(Renderer: PSDLRenderer; Format: LongWord;
  Access, W, H: Integer): PSDLTexture;
  cdecl; external 'SDL2';

procedure SDL_DestroyTexture(Texture: PSDLTexture);
  cdecl; external 'SDL2';

function SDL_UpdateTexture(Texture: PSDLTexture; Rect: Pointer;
  Pixels: Pointer; Pitch: Integer): Integer;
  cdecl; external 'SDL2';

function SDL_RenderClear(Renderer: PSDLRenderer): Integer;
  cdecl; external 'SDL2';

function SDL_RenderCopy(Renderer: PSDLRenderer; Texture: PSDLTexture;
  SrcRect, DstRect: Pointer): Integer;
  cdecl; external 'SDL2';

procedure SDL_RenderPresent(Renderer: PSDLRenderer);
  cdecl; external 'SDL2';

function SDL_GetError: PChar;
  cdecl; external 'SDL2';

procedure SDL_Delay(ms: LongWord); cdecl; external 'SDL2';

function SDL_GetKeyboardState(numkeys: Pointer): PUInt8; cdecl; external 'SDL2';

procedure SDL_PumpEvents; cdecl; external 'SDL2';

var
  Window: PSDLWindow = nil;
  Renderer: PSDLRenderer = nil;
  Texture: PSDLTexture = nil;

  FB: array of LongWord;

  ScreenWidth: Integer = 0;
  ScreenHeight: Integer = 0;

  CurrentColor: Integer = White;
  BackgroundColor: Integer = Black;

  AutoPresent: Boolean = True;

const
  Palette: array[0..15] of LongWord = (
    $FF000000,  { Black }
    $FF0000AA,  { Blue }
    $FF00AA00,  { Green }
    $FF00AAAA,  { Cyan }
    $FFAA0000,  { Red }
    $FFAA00AA,  { Magenta }
    $FFAA5500,  { Brown }
    $FFAAAAAA,  { LightGray }
    $FF555555,  { DarkGray }
    $FF5555FF,  { LightBlue }
    $FF55FF55,  { LightGreen }
    $FF55FFFF,  { LightCyan }
    $FFFF5555,  { LightRed }
    $FFFF55FF,  { LightMagenta }
    $FFFFFF55,  { Yellow }
    $FFFFFFFF   { White }
  );

function MakeColor(Color: Integer): LongWord;
begin
  if (Color < 0) or (Color > 15) then
    Color := White;

  Result := Palette[Color];
end;

procedure Present;
begin
  if (Renderer = nil) or (Texture = nil) or (FB = nil) then
    Exit;

  SDL_UpdateTexture(Texture, nil, @FB[0], ScreenWidth * 4);
  SDL_RenderClear(Renderer);
  SDL_RenderCopy(Renderer, Texture, nil, nil);
  SDL_RenderPresent(Renderer);
end;

procedure InitGraph(Width, Height: Integer);
begin
  CloseGraph;

  if (Width <= 0) or (Height <= 0) then
    raise Exception.Create('Invalid screen dimensions');

  ScreenWidth := Width;
  ScreenHeight := Height;

  if SDL_Init(SDL_INIT_VIDEO) <> 0 then
    raise Exception.Create('SDL_Init failed: ' + StrPas(SDL_GetError));

  Window := SDL_CreateWindow(
    'PiGraph',
    0, 0,
    Width, Height,
    SDL_WINDOW_FULLSCREEN_DESKTOP
  );

  if Window = nil then
  begin
    SDL_Quit;
    raise Exception.Create('SDL_CreateWindow failed: ' +
      StrPas(SDL_GetError));
  end;

  Renderer := SDL_CreateRenderer(Window, -1, SDL_RENDERER_SOFTWARE);

  if Renderer = nil then
  begin
    CloseGraph;
    raise Exception.Create('SDL_CreateRenderer failed: ' +
      StrPas(SDL_GetError));
  end;

  Texture := SDL_CreateTexture(
    Renderer,
    SDL_PIXELFORMAT_ARGB8888,
    SDL_TEXTUREACCESS_STREAMING,
    Width,
    Height
  );

  if Texture = nil then
  begin
    CloseGraph;
    raise Exception.Create('SDL_CreateTexture failed: ' +
      StrPas(SDL_GetError));
  end;

  SetLength(FB, Width * Height);

  CurrentColor := White;
  BackgroundColor := Black;

  ClearDevice;
end;

procedure CloseGraph;
begin
  FB := nil;

  if Texture <> nil then
  begin
    SDL_DestroyTexture(Texture);
    Texture := nil;
  end;

  if Renderer <> nil then
  begin
    SDL_DestroyRenderer(Renderer);
    Renderer := nil;
  end;

  if Window <> nil then
  begin
    SDL_DestroyWindow(Window);
    Window := nil;
  end;

  SDL_Quit;

  ScreenWidth := 0;
  ScreenHeight := 0;
end;

procedure SetColor(Color: Integer);
begin
  if (Color >= 0) and (Color <= 15) then
    CurrentColor := Color;
end;

procedure SetBkColor(Color: Integer);
begin
  if (Color >= 0) and (Color <= 15) then
    BackgroundColor := Color;
end;

procedure ClearDevice;
var
  I: Integer;
  C: LongWord;
begin
  C := MakeColor(BackgroundColor);

  for I := 0 to High(FB) do
    FB[I] := C;

  if AutoPresent then Present;
end;

procedure PutPixel(X, Y, Color: Integer);
begin
  if (X < 0) or (X >= ScreenWidth) or
     (Y < 0) or (Y >= ScreenHeight) then
    Exit;

  FB[Y * ScreenWidth + X] := MakeColor(Color);
  if AutoPresent then Present;
end;

function GetPixel(X, Y: Integer): Integer;
var
  C: LongWord;
  I: Integer;
begin
  Result := -1;

  if (X < 0) or (X >= ScreenWidth) or
     (Y < 0) or (Y >= ScreenHeight) then
    Exit;

  C := FB[Y * ScreenWidth + X];

  for I := 0 to 15 do
    if Palette[I] = C then
    begin
      Result := I;
      Exit;
    end;
end;

procedure Line(X1, Y1, X2, Y2: Integer);
var
  DX, DY, SX, SY, Err, E2: Integer;
  C: LongWord;
begin
  DX := Abs(X2 - X1);
  DY := Abs(Y2 - Y1);

  if X1 < X2 then SX := 1 else SX := -1;
  if Y1 < Y2 then SY := 1 else SY := -1;

  Err := DX - DY;
  C := MakeColor(CurrentColor);

  while True do
  begin
    if (X1 >= 0) and (X1 < ScreenWidth) and
       (Y1 >= 0) and (Y1 < ScreenHeight) then
      FB[Y1 * ScreenWidth + X1] := C;

    if (X1 = X2) and (Y1 = Y2) then
      Break;

    E2 := 2 * Err;

    if E2 > -DY then
    begin
      Err := Err - DY;
      Inc(X1, SX);
    end;

    if E2 < DX then
    begin
      Err := Err + DX;
      Inc(Y1, SY);
    end;
  end;
end;

procedure Rectangle(X1, Y1, X2, Y2: Integer);
var
  BorderColor, FillColor: LongWord;
  X, Y, T: Integer;
begin
  BorderColor := MakeColor(CurrentColor);
  FillColor := MakeColor(BackgroundColor);

  // Normalize coordinates
  if X1 > X2 then
  begin
    T := X1; X1 := X2; X2 := T;
  end;

  if Y1 > Y2 then
  begin
    T := Y1; Y1 := Y2; Y2 := T;
  end;

  // Clip rectangle to screen
  if X1 < 0 then X1 := 0;
  if Y1 < 0 then Y1 := 0;
  if X2 >= ScreenWidth then X2 := ScreenWidth - 1;
  if Y2 >= ScreenHeight then Y2 := ScreenHeight - 1;

  // Rectangle is entirely off-screen (or screen is empty): nothing to draw
  if (X1 > X2) or (Y1 > Y2) then
    Exit;

  // Fill rectangle
  for Y := Y1 to Y2 do
    for X := X1 to X2 do
      FB[Y * ScreenWidth + X] := FillColor;

  // Draw borders (top and bottom)
  for X := X1 to X2 do
  begin
    FB[Y1 * ScreenWidth + X] := BorderColor;
    FB[Y2 * ScreenWidth + X] := BorderColor;
  end;

  // Draw borders (left and right)
  for Y := Y1 to Y2 do
  begin
    FB[Y * ScreenWidth + X1] := BorderColor;
    FB[Y * ScreenWidth + X2] := BorderColor;
  end;

  if AutoPresent then Present;
end;


procedure Circle(X, Y, Radius: Integer);
var
  DX, DY, D: Integer;
  C: LongWord;

  procedure Pixel(PX, PY: Integer);
  begin
    if (PX >= 0) and (PX < ScreenWidth) and
       (PY >= 0) and (PY < ScreenHeight) then
      FB[PY * ScreenWidth + PX] := C;
  end;

begin
  if Radius < 0 then
    Exit;

  DX := Radius;
  DY := 0;
  D := 1 - Radius;
  C := MakeColor(CurrentColor);

  while DX >= DY do
  begin
    Pixel(X + DX, Y + DY);
    Pixel(X + DY, Y + DX);
    Pixel(X - DY, Y + DX);
    Pixel(X - DX, Y + DY);
    Pixel(X - DX, Y - DY);
    Pixel(X - DY, Y - DX);
    Pixel(X + DY, Y - DX);
    Pixel(X + DX, Y - DY);

    Inc(DY);

    if D < 0 then
      D := D + 2 * DY + 1
    else
    begin
      Dec(DX);
      D := D + 2 * (DY - DX) + 1;
    end;
  end;
end;

function GetMaxX: Integer;
begin
  Result := ScreenWidth - 1;
end;

function GetMaxY: Integer;
begin
  Result := ScreenHeight - 1;
end;

procedure Delay(ms: Integer);
begin
  if ms > 0 then
    SDL_Delay(LongWord(ms));
end;

procedure SetAutoPresent(Auto: Boolean);
begin
  AutoPresent := Auto;
end;

procedure PumpEvents;
begin
   SDL_PumpEvents;
end;

function GetKeyboardState: PUInt8;
begin
  GetKeyboardState := SDL_GetKeyboardState(nil);
end;

end.

