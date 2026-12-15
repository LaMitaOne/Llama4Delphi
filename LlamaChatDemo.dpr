program LlamaChatDemo;

(*==============================================================================*
 *  LlamaChatDemo - VCL test application for Yutani.AI.Llama.pas
 *------------------------------------------------------------------------------
 *  Project options (Delphi 12/13, Win64):
 *    - add this folder to the search path so Yutani.AI.Llama.pas is found,
 *    - place llama.dll + ggml*.dll in .\llama\ next to the built EXE,
 *    - pick any *.gguf chat model through the "Load .gguf Model..." button.
 *==============================================================================*)

uses
  Vcl.Forms,
  Unit1 in 'Unit1.pas' {Form1},
  Yutani.AI.Llama in 'Yutani.AI.Llama.pas';

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.Title := 'Yutani Llama4Delphi Demo';
  Application.CreateForm(TForm1, Form1);
  Application.Run;
end.
