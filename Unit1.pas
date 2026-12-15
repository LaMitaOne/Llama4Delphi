unit Unit1;

(*==============================================================================*
 *  Unit1 - Yutani Llama4Delphi Demo (VCL)
 *  Author : Lara Miriam Tamy Reschke / LamitaOne
 *------------------------------------------------------------------------------
 *  Minimal interactive test bed for Yutani.AI.Llama.pas: pick any *.gguf
 *  chat model, chat with it, watch the tokens stream in live.
 *
 *  Layout (top to bottom):
 *    - top control bar  : model picker, GPU toggle, threads, context size,
 *                         status line (model name, load time, LastError),
 *    - system prompt bar: one-line system prompt edit,
 *    - output memo      : read-only, tokens stream in as they arrive,
 *    - prompt bar       : user prompt (Enter = Send), Send / Stop / Clear,
 *                         and a status line showing live tokens/sec.
 *
 *  Threading: TYutaniLlama marshals OnToken / OnComplete / OnError into
 *  the main thread via TThread.Queue, so the handlers below can touch VCL
 *  controls directly - no extra synchronization needed here.
 *
 *  The llama.cpp runtime DLLs are expected in .\llama\ next to this EXE
 *  (llama.dll, ggml.dll, ggml-base.dll, ggml-cpu.dll, ggml-vulkan.dll, ...).
 *==============================================================================*)

interface

uses
  Winapi.Windows, System.SysUtils, System.Classes, Vcl.Controls, Vcl.Forms,
  Vcl.Dialogs, Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.Samples.Spin, Yutani.AI.Llama;

type
  TForm1 = class(TForm)
    pnlTop: TPanel;
    btnLoad: TButton;
    dlgOpen: TOpenDialog;
    chkGPU: TCheckBox;
    lblThreads: TLabel;
    seThreads: TSpinEdit;
    lblCtx: TLabel;
    seCtx: TSpinEdit;
    lblStatus: TLabel;
    pnlSystem: TPanel;
    lblSystem: TLabel;
    edSystem: TEdit;
    memoOut: TMemo;
    pnlBottom: TPanel;
    lblPrompt: TLabel;
    edPrompt: TEdit;
    btnSend: TButton;
    btnStop: TButton;
    btnClear: TButton;
    lblSpeed: TLabel;
    procedure FormCreate(Sender: TObject);
    procedure btnLoadClick(Sender: TObject);
    procedure btnSendClick(Sender: TObject);
    procedure btnStopClick(Sender: TObject);
    procedure btnClearClick(Sender: TObject);
    procedure edPromptKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
    procedure FormDestroy(Sender: TObject);
  private
    FLlama: TYutaniLlama;
    procedure AppendMemo(const AText: string);
    procedure SetGeneratingUI(AOn: Boolean);
    // TYutaniLlama events (already marshaled to the main thread)
    procedure HandleToken(Sender: TObject; const ATokenText: string);
    procedure HandleComplete(Sender: TObject; const AFullText: string;
      ATokenCount: Integer; ATokensPerSec: Double);
    procedure HandleError(Sender: TObject; const AErrorMsg: string);
  end;

var
  Form1: TForm1;

implementation

{$R *.dfm}

const
  // Edit-control messages for the streaming appends. Declared locally to
  // keep the demo's uses list to the units it really needs.
  DEMO_EM_SETSEL = $00B1;
  DEMO_EM_REPLACESEL = $00C2;
  DEMO_EM_SCROLLCARET = $00B7;

{ Size of APath in MB (for the "model loaded" line). }
function FileSizeAsMB(const APath: string): Double;
var
  SR: TSearchRec;
begin
  Result := 0;
  if FindFirst(APath, faAnyFile, SR) = 0 then
  try
    Result := SR.Size / (1024 * 1024);
  finally
    FindClose(SR);
  end;
end;

{ Appends AText at the caret via EM_REPLACESEL: O(1) per call regardless
  of how much text the memo already holds, keeps embedded line breaks of
  multi-token pieces intact, and scrolls the caret into view. }
procedure TForm1.AppendMemo(const AText: string);
begin
  with memoOut do
  begin
    SendMessage(Handle, DEMO_EM_SETSEL, GetTextLen, GetTextLen);
    SendMessage(Handle, DEMO_EM_REPLACESEL, 0, LPARAM(PChar(AText)));
    SendMessage(Handle, DEMO_EM_SCROLLCARET, 0, 0);
  end;
end;

procedure TForm1.SetGeneratingUI(AOn: Boolean);
begin
  btnSend.Enabled := not AOn;
  btnStop.Enabled := AOn;
  btnLoad.Enabled := not AOn;
  btnClear.Enabled := not AOn;
  edPrompt.Enabled := not AOn;
  if AOn then
    lblSpeed.Caption := 'Generating... (press Stop to cancel early)';
end;

procedure TForm1.FormCreate(Sender: TObject);
begin
  SetGeneratingUI(False);
  lblSpeed.Caption := 'No model loaded';
  if LlamaLibraryAvailable then
    lblStatus.Caption := Format('llama.dll ready (%s) - load a .gguf model to start',
      [LlamaVersionString])
  else
    lblStatus.Caption := 'llama.dll not found: ' + LlamaLibraryStatus;
end;

procedure TForm1.btnLoadClick(Sender: TObject);
var
  T0: UInt64;
  LoadMs: Integer;
  GpuTxt: string;
begin
  if (FLlama <> nil) and FLlama.IsGenerating then
  begin
    ShowMessage('A generation is running - press Stop first.');
    Exit;
  end;
  if not dlgOpen.Execute then
    Exit;

  btnLoad.Enabled := False;
  Screen.Cursor := crHourGlass;
  lblStatus.Caption := 'Loading model, please wait...';
  try
    Application.ProcessMessages;
    T0 := GetTickCount64;
    FreeAndNil(FLlama);
    FLlama := TYutaniLlama.Create(dlgOpen.FileName, chkGPU.Checked,
      seCtx.Value, seThreads.Value);
    LoadMs := Integer(GetTickCount64 - T0);

    if FLlama.Available then
    begin
      // Wire the events BEFORE any generation can start (GenerateAsync is
      // only reachable through btnSend, which is still disabled here).
      FLlama.OnToken := HandleToken;
      FLlama.OnComplete := HandleComplete;
      FLlama.OnError := HandleError;
      if chkGPU.Checked then
        GpuTxt := 'on'
      else
        GpuTxt := 'off';
      lblStatus.Caption := Format('Loaded "%s" in %d ms - context %d tokens, ' +
        '%d threads, GPU %s', [ExtractFileName(dlgOpen.FileName), LoadMs,
        FLlama.EffectiveContextSize, seThreads.Value, GpuTxt]);
      lblSpeed.Caption := 'Ready - type a prompt and press Enter';
      memoOut.Lines.Add(Format('Model "%s" loaded (%.1f MB).', [ExtractFileName(dlgOpen.FileName),
        FileSizeAsMB(dlgOpen.FileName)]));
    end
    else
    begin
      lblStatus.Caption := 'Model load FAILED: ' + FLlama.LastError;
      ShowMessage('Model load failed:' + sLineBreak + FLlama.LastError);
      FreeAndNil(FLlama);
      lblSpeed.Caption := 'No model loaded';
    end;
  finally
    Screen.Cursor := crDefault;
    btnLoad.Enabled := True;
  end;
end;

procedure TForm1.btnSendClick(Sender: TObject);
var
  Prompt: string;
begin
  if FLlama = nil then
  begin
    ShowMessage('Load a .gguf model first.');
    Exit;
  end;
  if not FLlama.Available then
  begin
    ShowMessage('The model is not available:' + sLineBreak + FLlama.LastError);
    Exit;
  end;
  if FLlama.IsGenerating then
    Exit;
  Prompt := Trim(edPrompt.Text);
  if Prompt = '' then
    Exit;

  // The system prompt edit is the source of truth; the wrapper resets the
  // conversation automatically whenever it changes.
  FLlama.SystemPrompt := edSystem.Text;
  AppendMemo(sLineBreak + '>>> ' + Prompt + sLineBreak);
  edPrompt.Clear;
  SetGeneratingUI(True);
  FLlama.GenerateAsync(Prompt, edSystem.Text);
end;

procedure TForm1.btnStopClick(Sender: TObject);
begin
  if FLlama <> nil then
    FLlama.Cancel;
end;

procedure TForm1.btnClearClick(Sender: TObject);
begin
  memoOut.Clear;
  if FLlama <> nil then
    FLlama.ClearContext;
  lblSpeed.Caption := 'Context cleared';
end;

procedure TForm1.edPromptKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Key = VK_RETURN then
  begin
    Key := 0;                 // swallow the beep-causing default handling
    btnSendClick(btnSend);
  end;
end;

procedure TForm1.HandleToken(Sender: TObject; const ATokenText: string);
begin
  AppendMemo(ATokenText);
end;

procedure TForm1.HandleComplete(Sender: TObject; const AFullText: string;
  ATokenCount: Integer; ATokensPerSec: Double);
begin
  AppendMemo(sLineBreak + Format('[finished - %d tokens, %.1f tokens/sec]',
    [ATokenCount, ATokensPerSec]) + sLineBreak + sLineBreak);
  lblSpeed.Caption := Format('%.1f tokens/sec - %d tokens generated',
    [ATokensPerSec, ATokenCount]);
  SetGeneratingUI(False);
end;

procedure TForm1.HandleError(Sender: TObject; const AErrorMsg: string);
begin
  AppendMemo(sLineBreak + '[error: ' + AErrorMsg + ']' + sLineBreak + sLineBreak);
  lblSpeed.Caption := 'Error - see the message above';
  SetGeneratingUI(False);
end;

procedure TForm1.FormCloseQuery(Sender: TObject; var CanClose: Boolean);
begin
  // Let the wrapper finish the in-flight decode chunk during destruction;
  // cancelling here shortens the wait instead of blocking on a full turn.
  if (FLlama <> nil) and FLlama.IsGenerating then
    FLlama.Cancel;
end;

procedure TForm1.FormDestroy(Sender: TObject);
begin
  FreeAndNil(FLlama);
end;

end.
