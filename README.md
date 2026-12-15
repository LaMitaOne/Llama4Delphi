# Llama4Delphi (`Yutani.AI.Llama`) v1.0

Zero-dependency, thread-safe Win64 Delphi wrapper for **llama.cpp** (`llama.dll` + `ggml`), enabling fast local `.gguf` LLM inference directly in-process — without Python, Ollama, LM Studio, or external HTTP servers. (or in other words... now i can run a little ai for chaos on my ryzen4500u :D)
            
[![Ask DeepWiki](https://deepwiki.com/badge.svg)](https://deepwiki.com/LaMitaOne/Llama4Delphi)    

<img height="300" alt="llama" src="https://github.com/user-attachments/assets/7dc14510-8627-4958-a14b-b54de74727b2" />


Built for Delphi 11 / 12 / 13 (Win64) as part of  [Yutani.CHAOS](https://github.com/LaMitaOne/Yutani.CHAOS) — usable completely standalone in any VCL, FMX, or console application.

---

## ✨ Features

- **100% Native In-Process Inference:** Runs `.gguf` language models directly inside your Delphi process with zero server or Electron overhead.
- **Zero External Delphi Dependencies:** Uses only standard RTL/WinAPI units (`System.SysUtils`, `System.Classes`, `System.Math`, `System.SyncObjs`, `Winapi.Windows`).
- **Dynamic DLL Loading & Graceful Degradation:** Loads `llama.dll` and `ggml` backends dynamically (`LoadLibraryExW`) from the executable directory or a `.\llama\` subfolder. Never crashes if runtime binaries or a model file are missing (`Available = False` + descriptive `LastError`).
- **Vulkan GPU Acceleration + Automatic CPU Fallback:** Automatically initializes `ggml_backend_load_all` and offloads layers to Vulkan/CUDA GPUs when `UseGPU = True`, falling back seamlessly to multi-threaded AVX2/x64 CPU execution on systems without GPU support.
- **Cross-Build Win64 ABI Compatibility:** Automatically probes `llama_model_default_params` and `llama_context_default_params` struct layouts at runtime, remaining compatible across both classic and current `llama.cpp` builds without recompiling.
- **Built-In Model Chat Template Formatting:** Reads the embedded chat template directly from the `.gguf` metadata (`llama_model_chat_template` + `llama_chat_apply_template`), supporting Qwen, Gemma, Llama, Mistral, Phi, and other instruction-tuned models out of the box (with clean ChatML fallback).
- **Streaming & Synchronous APIs:**
  - `GenerateAsync(...)` with live token-by-token UI streaming (`OnToken`), completion metrics (`OnComplete` with token count & `tokens/sec`), and instant cancellation (`Cancel`).
  - `GenerateSync(...)` for blocking background worker tasks.
- **Configurable Sampling & Context Control:** Runtime properties for `Temperature`, `TopP`, `TopK`, `MaxTokens`, `ContextSize`, `Threads`, `SystemPrompt`, and `ClearContext`.
- **Delphi FPU & Thread Safety:** Protects every native `ggml` / `llama` call with `SetExceptionMask(exAllArithmeticExceptions)` to prevent floating-point exceptions inside native math kernels, synchronized via `TCriticalSection` and active-call gates.

---

## 📦 Included Binaries & Demo

- **Pre-compiled Win64 Demo (`LlamaChatDemo.exe`):** Load any `.gguf` model, toggle GPU/CPU offloading, adjust thread count & context size, and benchmark real-time token streaming immediately.
- **Bundled `llama.cpp` Win64 Runtime DLLs (`.\llama\`):** Includes `llama.dll`, `ggml.dll`, `ggml-base.dll`, `ggml-vulkan.dll`, AVX2/x64 CPU backends, and `libomp.dll` (`LICENSE-LLVM-OpenMP` included).

---

## 🧪 Tested Model

- **[Qwen2.5-0.5B-Instruct-Q4_K_M.gguf]([https://huggingface.co](https://huggingface.co/Hugggme/Qwen2.5-0.5B-Instruct-Q4_K_M-GGUF/blob/main/qwen2.5-0.5b-instruct-q4_k_m.gguf))** (~398 MB) — Loads in ~1.0 s and runs at **~16.5 tokens/sec** on an AMD Ryzen 5 4500U (Radeon Vega 6 iGPU via Vulkan).


## 📄 License

Apache-2.0 License — see `LICENSE` and `LICENSE-LLVM-OpenMP` for details.
