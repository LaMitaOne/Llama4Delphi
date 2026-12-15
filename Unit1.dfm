object Form1: TForm1
  Left = 0
  Top = 0
  Caption = 'Yutani Llama4Delphi Demo'
  ClientHeight = 541
  ClientWidth = 784
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -13
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poScreenCenter
  OnCloseQuery = FormCloseQuery
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  TextHeight = 17
  object pnlTop: TPanel
    Left = 0
    Top = 0
    Width = 784
    Height = 78
    Align = alTop
    BevelOuter = bvNone
    TabOrder = 0
    ExplicitWidth = 780
    DesignSize = (
      784
      78)
    object lblThreads: TLabel
      Left = 344
      Top = 13
      Width = 47
      Height = 17
      Caption = 'Threads'
    end
    object lblCtx: TLabel
      Left = 465
      Top = 13
      Width = 44
      Height = 17
      Caption = 'Context'
    end
    object lblStatus: TLabel
      Left = 8
      Top = 48
      Width = 768
      Height = 15
      Anchors = [akLeft, akTop, akRight]
      AutoSize = False
      Caption = 'No model loaded'
    end
    object btnLoad: TButton
      Left = 8
      Top = 8
      Width = 150
      Height = 25
      Caption = 'Load .gguf Model...'
      TabOrder = 0
      OnClick = btnLoadClick
    end
    object chkGPU: TCheckBox
      Left = 170
      Top = 12
      Width = 160
      Height = 17
      Caption = 'Use GPU (Vulkan/CUDA)'
      Checked = True
      State = cbChecked
      TabOrder = 1
    end
    object seThreads: TSpinEdit
      Left = 392
      Top = 8
      Width = 61
      Height = 27
      MaxValue = 128
      MinValue = 1
      TabOrder = 2
      Value = 4
    end
    object seCtx: TSpinEdit
      Left = 517
      Top = 8
      Width = 77
      Height = 27
      Increment = 256
      MaxValue = 65536
      MinValue = 256
      TabOrder = 3
      Value = 2048
    end
  end
  object pnlSystem: TPanel
    Left = 0
    Top = 78
    Width = 784
    Height = 40
    Align = alTop
    BevelOuter = bvNone
    TabOrder = 1
    ExplicitWidth = 780
    DesignSize = (
      784
      40)
    object lblSystem: TLabel
      Left = 8
      Top = 12
      Width = 92
      Height = 17
      Caption = 'System prompt:'
    end
    object edSystem: TEdit
      Left = 104
      Top = 8
      Width = 668
      Height = 25
      Anchors = [akLeft, akTop, akRight]
      TabOrder = 0
      Text = 'You are a helpful, concise AI assistant.'
      ExplicitWidth = 664
    end
  end
  object memoOut: TMemo
    Left = 0
    Top = 118
    Width = 784
    Height = 361
    Align = alClient
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -13
    Font.Name = 'Consolas'
    Font.Style = []
    Lines.Strings = (
      'Yutani Llama4Delphi Demo - local GGUF inference via llama.cpp.')
    ParentFont = False
    ReadOnly = True
    ScrollBars = ssVertical
    TabOrder = 2
    ExplicitWidth = 780
    ExplicitHeight = 360
  end
  object pnlBottom: TPanel
    Left = 0
    Top = 479
    Width = 784
    Height = 62
    Align = alBottom
    BevelOuter = bvNone
    TabOrder = 3
    ExplicitTop = 478
    ExplicitWidth = 780
    DesignSize = (
      784
      62)
    object lblPrompt: TLabel
      Left = 8
      Top = 12
      Width = 46
      Height = 17
      Caption = 'Prompt:'
    end
    object lblSpeed: TLabel
      Left = 8
      Top = 40
      Width = 768
      Height = 15
      Anchors = [akLeft, akTop, akRight]
      AutoSize = False
      Caption = 'No model loaded'
    end
    object edPrompt: TEdit
      Left = 60
      Top = 8
      Width = 512
      Height = 25
      Anchors = [akLeft, akTop, akRight]
      TabOrder = 0
      OnKeyDown = edPromptKeyDown
      ExplicitWidth = 508
    end
    object btnSend: TButton
      Left = 580
      Top = 7
      Width = 60
      Height = 25
      Anchors = [akTop, akRight]
      Caption = 'Send'
      TabOrder = 1
      OnClick = btnSendClick
      ExplicitLeft = 576
    end
    object btnStop: TButton
      Left = 644
      Top = 7
      Width = 60
      Height = 25
      Anchors = [akTop, akRight]
      Caption = 'Stop'
      Enabled = False
      TabOrder = 2
      OnClick = btnStopClick
      ExplicitLeft = 640
    end
    object btnClear: TButton
      Left = 708
      Top = 7
      Width = 66
      Height = 25
      Anchors = [akTop, akRight]
      Caption = 'Clear'
      TabOrder = 3
      OnClick = btnClearClick
      ExplicitLeft = 704
    end
  end
  object dlgOpen: TOpenDialog
    DefaultExt = 'gguf'
    Filter = 'GGUF Models (*.gguf)|*.gguf|All files (*.*)|*.*'
    Left = 740
    Top = 8
  end
end
