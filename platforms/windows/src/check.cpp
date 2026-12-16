#define WIN32_LEAN_AND_MEAN
#include <windows.h>
#include <msctf.h>
#include <inputscope.h>
#include <cstdio>
#include <cstring>
#include <cwchar>

#define CHECK(expr) do { if (!(expr)) { \
  std::fprintf(stderr, "FAIL line %d: %s\n", __LINE__, #expr); return 1; \
} } while (false)

template<class T> T symbol(HMODULE module, const char *name) {
  FARPROC address = GetProcAddress(module, name);
  T result;
  static_assert(sizeof(result) == sizeof(address));
  std::memcpy(&result, &address, sizeof result);
  return result;
}

int editor() {
  auto tsf = LoadLibraryExW(L"msctf.dll", nullptr, LOAD_LIBRARY_SEARCH_SYSTEM32);
  CHECK(tsf);
  auto scope = symbol<HRESULT(WINAPI *)(HWND, InputScope)>(tsf, "SetInputScope");
  CHECK(scope);
  HWND window = CreateWindowW(L"STATIC", L"AlifboX | Text above, dummy password below",
      WS_OVERLAPPEDWINDOW, CW_USEDEFAULT, CW_USEDEFAULT, 520, 180,
      nullptr, nullptr, GetModuleHandleW(nullptr), nullptr);
  CHECK(window);
  HWND fields[2]{};
  for (int i = 0; i < 2; ++i) {
    fields[i] = CreateWindowExW(WS_EX_CLIENTEDGE, L"EDIT", L"",
        WS_CHILD | WS_VISIBLE | ES_AUTOHSCROLL | (i ? ES_PASSWORD : 0),
        15, 15 + i * 50, 460, 36, window, nullptr, GetModuleHandleW(nullptr), nullptr);
    CHECK(fields[i] && SUCCEEDED(scope(fields[i], i ? IS_PASSWORD : IS_TEXT)));
  }
  ShowWindow(window, SW_SHOW);
  SetFocus(fields[0]);
  MSG msg{};
  while (IsWindow(window) && GetMessageW(&msg, nullptr, 0, 0) > 0) {
    TranslateMessage(&msg);
    DispatchMessageW(&msg);
  }
  return 0;
}

int main(int argc, char **argv) {
  CHECK(SUCCEEDED(OleInitialize(nullptr)));
  if (argc == 2 && !std::strcmp(argv[1], "--editor")) {
    int result = editor();
    OleUninitialize();
    return result;
  }
  CLSID cls{};
  CHECK(SUCCEEDED(CLSIDFromString(L"{80771DF8-44B6-4432-9F52-11D5BEB93FB8}", &cls)));
  ITfTextInputProcessor *service = nullptr;
  HMODULE dll = nullptr;
  using Unload = HRESULT(WINAPI *)();
  Unload unload = nullptr;
  if (argc == 2 && !std::strcmp(argv[1], "--registered")) {
    CHECK(CoCreateInstance(cls, nullptr, CLSCTX_INPROC_SERVER, IID_PPV_ARGS(&service)) == S_OK);
  } else {
    CHECK(argc == 1);
    wchar_t path[MAX_PATH]{};
    DWORD len = GetModuleFileNameW(nullptr, path, MAX_PATH);
    CHECK(len && len < MAX_PATH);
    auto slash = std::wcsrchr(path, L'\\');
    CHECK(slash && wcscpy_s(slash + 1, MAX_PATH - (slash + 1 - path), L"AlifboX.dll") == 0);
    dll = LoadLibraryExW(path, nullptr, LOAD_LIBRARY_SEARCH_DLL_LOAD_DIR | LOAD_LIBRARY_SEARCH_SYSTEM32);
    CHECK(dll);
    auto factoryFn = symbol<decltype(&DllGetClassObject)>(dll, "DllGetClassObject");
    unload = symbol<Unload>(dll, "DllCanUnloadNow");
    CHECK(factoryFn && unload && unload() == S_OK);
    IClassFactory *factory = nullptr;
    CHECK(factoryFn(cls, IID_PPV_ARGS(&factory)) == S_OK);
    CHECK(factory->CreateInstance(nullptr, IID_PPV_ARGS(&service)) == S_OK);
    factory->Release();
    CHECK(unload() == S_FALSE);
  }
  ITfKeyEventSink *sink = nullptr;
  CHECK(service->QueryInterface(IID_PPV_ARGS(&sink)) == S_OK);
  BOOL eaten = TRUE;
  CHECK(sink->OnTestKeyDown(nullptr, VK_SPACE, 0, &eaten) == S_OK && !eaten);
  CHECK(sink->OnKeyDown(nullptr, 'A', 0, &eaten) == S_OK && !eaten);
  sink->Release();
  service->Release();
  if (dll) {
    CHECK(unload() == S_OK);
    FreeLibrary(dll);
  }
  OleUninitialize();
  std::puts("AlifboX COM smoke test OK");
  return 0;
}
