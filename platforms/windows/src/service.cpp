// AlifboX text service. No global hooks, clipboard, file or network I/O.
#define WIN32_LEAN_AND_MEAN
#define NOMINMAX
#include <atomic>
#include <cwchar>
#include <initguid.h>
#include <inputscope.h>
#include <iterator>
#include <msctf.h>
#include <new>
#include <windows.h>

extern "C" size_t alifbox_word(const wchar_t *, size_t, int, bool, wchar_t *,
                               size_t, size_t *);
static_assert(sizeof(wchar_t) == 2);

namespace {
constexpr GUID serviceId = {0x80771df8,
                            0x44b6,
                            0x4432,
                            {0x9f, 0x52, 0x11, 0xd5, 0xbe, 0xb9, 0x3f, 0xb8}};
constexpr GUID profileId = {0xc58b6813,
                            0x8858,
                            0x4e13,
                            {0x91, 0x03, 0x67, 0x98, 0x30, 0x49, 0x3f, 0x11}};
constexpr LANGID uzbekLatin = 0x0443;
constexpr wchar_t title[] = L"AlifboX";
constexpr wchar_t registryKey[] =
    L"SOFTWARE\\Classes\\CLSID\\{80771DF8-44B6-4432-9F52-11D5BEB93FB8}";
constexpr GUID immersive = {0x13a016df,
                            0x560b,
                            0x46cd,
                            {0x94, 0x7a, 0x4c, 0x3a, 0xf1, 0xe0, 0xe3, 0x5d}};
constexpr GUID systray = {0x25504fb4,
                          0x7bab,
                          0x4bc1,
                          {0x9c, 0x69, 0xcf, 0x81, 0x89, 0x0f, 0x0e, 0xf5}};
const GUID *const categories[] = {&GUID_TFCAT_TIP_KEYBOARD, &immersive,
                                  &systray};
HMODULE module;
std::atomic<long> live{0};

template <class T> struct Ptr {
  T *p = nullptr;
  Ptr() = default;
  Ptr(const Ptr &) = delete;
  Ptr &operator=(const Ptr &) = delete;
  ~Ptr() {
    if (p)
      p->Release();
  }
  T *operator->() const { return p; }
};

struct Counted {
  std::atomic<ULONG> refs{1};
  Counted() { ++live; }
  ~Counted() { --live; }
};
#define COM_REFS()                                                             \
  ULONG STDMETHODCALLTYPE AddRef() override { return ++refs; }                 \
  ULONG STDMETHODCALLTYPE Release() override {                                 \
    auto n = --refs;                                                           \
    if (!n)                                                                    \
      delete this;                                                             \
    return n;                                                                  \
  }

bool ordinaryScope(ITfContext *context, TfEditCookie ec, ITfRange *caret) {
  Ptr<ITfReadOnlyProperty> property;
  if (context->GetAppProperty(GUID_PROP_INPUTSCOPE, &property.p) != S_OK ||
      !property.p)
    return false;
  VARIANT value;
  VariantInit(&value);
  Ptr<ITfInputScope> input;
  if (property->GetValue(ec, caret, &value) == S_OK && value.vt == VT_UNKNOWN &&
      value.punkVal)
    value.punkVal->QueryInterface(IID_PPV_ARGS(&input.p));
  VariantClear(&value);
  if (!input.p)
    return false;
  InputScope *scopes = nullptr;
  UINT n = 0;
  bool allow = input->GetInputScopes(&scopes, &n) == S_OK && scopes && n > 0;
  for (UINT i = 0; allow && i < n; ++i) {
    switch (scopes[i]) {
    case IS_DEFAULT:
    case IS_TEXT:
    case IS_CHAT:
    case IS_SEARCH:
    case IS_SEARCH_INCREMENTAL:
      break;
    default:
      allow = false;
    }
  }
  CoTaskMemFree(scopes);
  return allow;
}

bool noComposition(ITfContext *context) {
  Ptr<ITfContextComposition> cc;
  Ptr<IEnumITfCompositionView> views;
  if (FAILED(context->QueryInterface(IID_PPV_ARGS(&cc.p))) ||
      FAILED(cc->EnumCompositions(&views.p)) || !views.p)
    return false;
  Ptr<ITfCompositionView> active;
  ULONG count = 0;
  return views->Next(1, &active.p, &count) == S_FALSE && count == 0;
}

struct Edit final : ITfEditSession, Counted {
  ITfContext *context;
  bool enter; // Enter writes the word without the trailing space.
  bool changed = false;
  Edit(ITfContext *ctx, bool enter) : context(ctx), enter(enter) {
    context->AddRef();
  }
  ~Edit() { context->Release(); }
  COM_REFS()
  HRESULT STDMETHODCALLTYPE QueryInterface(REFIID id, void **out) override {
    if (!out)
      return E_POINTER;
    *out = nullptr;
    if (id != IID_IUnknown && id != __uuidof(ITfEditSession))
      return E_NOINTERFACE;
    *out = static_cast<ITfEditSession *>(this);
    AddRef();
    return S_OK;
  }
  HRESULT STDMETHODCALLTYPE DoEditSession(TfEditCookie ec) override {
    TF_STATUS status{};
    if (context->GetStatus(&status) != S_OK ||
        (status.dwDynamicFlags & (TF_SD_READONLY | TF_SD_LOADING)))
      return S_FALSE;
    TF_SELECTION selection{};
    ULONG found = 0;
    HRESULT hr =
        context->GetSelection(ec, TF_DEFAULT_SELECTION, 1, &selection, &found);
    Ptr<ITfRange> caret;
    caret.p = selection.range;
    BOOL empty = FALSE;
    if (hr != S_OK || found != 1 || !caret.p || selection.style.fInterimChar ||
        caret->IsEmpty(ec, &empty) != S_OK || !empty)
      return S_FALSE;
    // No text access until the host explicitly reports a supported scope.
    if (!ordinaryScope(context, ec, caret.p) || !noComposition(context))
      return S_FALSE;
    Ptr<ITfRange> after;
    LONG moved = 0;
    if (FAILED(caret->Clone(&after.p)) ||
        FAILED(after->ShiftEnd(ec, 1, &moved, nullptr)))
      return S_FALSE;
    int following = -1;
    if (moved != 0) {
      wchar_t ch;
      ULONG got = 0;
      if (after->GetText(ec, 0, &ch, 1, &got) != S_OK || got != 1)
        return S_FALSE;
      following = ch;
    }
    wchar_t previous[257]{}, replacement[257]{};
    if (FAILED(caret->ShiftStart(ec, -257, &moved, nullptr)) || moved == 0)
      return S_FALSE;
    ULONG length = 0;
    if (caret->GetText(ec, 0, previous, 257, &length) != S_OK || !length ||
        length > 257 || (moved != -static_cast<LONG>(length) && moved != static_cast<LONG>(length)))
      return S_FALSE;
    size_t remove = 0;
    size_t size = alifbox_word(previous, length, following, length == 257,
                               replacement, 257, &remove);
    SecureZeroMemory(previous, sizeof previous);
    if (!size || remove > length || size > 257)
      return S_FALSE;
    LONG skip = static_cast<LONG>(length - remove);
    if (skip &&
        (FAILED(caret->ShiftStart(ec, skip, &moved, nullptr)) || moved != skip))
      return S_FALSE;
    // One edit, including the space. Never replay a key after a successful
    // write. Enter is not eaten: the host gets it after this edit.
    hr = caret->SetText(ec, 0, replacement, static_cast<LONG>(size - enter));
    SecureZeroMemory(replacement, sizeof replacement);
    if (hr != S_OK)
      return S_FALSE;
    changed = true;
    if (SUCCEEDED(caret->Collapse(ec, TF_ANCHOR_END))) {
      selection.style.ase = TF_AE_NONE;
      context->SetSelection(ec, 1, &selection);
    }
    return S_OK;
  }
};

// Space or Enter ends a word. Shift+Space stays literal; Shift+Enter converts.
bool wordEnd(WPARAM key, LPARAM flags) {
  return (key == VK_RETURN ||
          (key == VK_SPACE && !(GetKeyState(VK_SHIFT) & 0x8000))) &&
         !(flags & (1L << 30)) && !(GetKeyState(VK_CONTROL) & 0x8000) &&
         !(GetKeyState(VK_MENU) & 0x8000) &&
         !(GetKeyState(VK_LWIN) & 0x8000) && !(GetKeyState(VK_RWIN) & 0x8000);
}

struct Service final : ITfTextInputProcessor, ITfKeyEventSink, Counted {
  ITfKeystrokeMgr *keys = nullptr;
  TfClientId client = 0;
  bool editing = false;
  COM_REFS()
  HRESULT STDMETHODCALLTYPE QueryInterface(REFIID id, void **out) override {
    if (!out)
      return E_POINTER;
    *out = nullptr;
    if (id == IID_IUnknown || id == __uuidof(ITfTextInputProcessor))
      *out = static_cast<ITfTextInputProcessor *>(this);
    else if (id == __uuidof(ITfKeyEventSink))
      *out = static_cast<ITfKeyEventSink *>(this);
    else
      return E_NOINTERFACE;
    AddRef();
    return S_OK;
  }
  HRESULT STDMETHODCALLTYPE Activate(ITfThreadMgr *manager,
                                     TfClientId id) override {
    if (!manager || keys)
      return E_INVALIDARG;
    Ptr<ITfThreadMgrEx> ex;
    DWORD flags = 0;
    if (FAILED(manager->QueryInterface(IID_PPV_ARGS(&ex.p))) ||
        ex->GetActiveFlags(&flags) != S_OK ||
        (flags & (TF_TMF_SECUREMODE | TF_TMF_CONSOLE)))
      return E_ACCESSDENIED;
    HRESULT hr = manager->QueryInterface(IID_PPV_ARGS(&keys));
    if (FAILED(hr))
      return hr;
    client = id;
    hr = keys->AdviseKeyEventSink(client, this, TRUE);
    if (hr != S_OK) {
      keys->Release();
      keys = nullptr;
      client = 0;
      return E_FAIL;
    }
    return S_OK;
  }
  HRESULT STDMETHODCALLTYPE Deactivate() override {
    if (keys) {
      auto *manager = keys;
      keys = nullptr;
      manager->UnadviseKeyEventSink(client);
      manager->Release();
      client = 0;
    }
    return S_OK;
  }
  HRESULT STDMETHODCALLTYPE OnSetFocus(BOOL) override { return S_OK; }
  HRESULT STDMETHODCALLTYPE OnTestKeyDown(ITfContext *ctx, WPARAM key,
                                          LPARAM flags, BOOL *eaten) override {
    if (!eaten)
      return E_POINTER;
    *eaten = ctx && keys && !editing && wordEnd(key, flags);
    return S_OK;
  }
  HRESULT STDMETHODCALLTYPE OnKeyDown(ITfContext *ctx, WPARAM key, LPARAM flags,
                                      BOOL *eaten) override {
    if (!eaten)
      return E_POINTER;
    *eaten = FALSE;
    if (!ctx || !keys || editing || !wordEnd(key, flags))
      return S_OK;
    auto *edit = new (std::nothrow) Edit(ctx, key == VK_RETURN);
    if (!edit)
      return S_OK;
    editing = true;
    HRESULT session = E_FAIL;
    ctx->RequestEditSession(client, edit, TF_ES_SYNC | TF_ES_READWRITE,
                            &session);
    *eaten = edit->changed && !edit->enter;
    editing = false;
    edit->Release();
    return S_OK;
  }
  HRESULT STDMETHODCALLTYPE OnTestKeyUp(ITfContext *, WPARAM, LPARAM,
                                        BOOL *eaten) override {
    return pass(eaten);
  }
  HRESULT STDMETHODCALLTYPE OnKeyUp(ITfContext *, WPARAM, LPARAM,
                                    BOOL *eaten) override {
    return pass(eaten);
  }
  HRESULT STDMETHODCALLTYPE OnPreservedKey(ITfContext *, REFGUID,
                                           BOOL *eaten) override {
    return pass(eaten);
  }
  static HRESULT pass(BOOL *eaten) {
    if (!eaten)
      return E_POINTER;
    *eaten = FALSE;
    return S_OK;
  }
};

struct Factory final : IClassFactory, Counted {
  COM_REFS()
  HRESULT STDMETHODCALLTYPE QueryInterface(REFIID id, void **out) override {
    if (!out)
      return E_POINTER;
    *out = nullptr;
    if (id != IID_IUnknown && id != IID_IClassFactory)
      return E_NOINTERFACE;
    *out = static_cast<IClassFactory *>(this);
    AddRef();
    return S_OK;
  }
  HRESULT STDMETHODCALLTYPE CreateInstance(IUnknown *outer, REFIID id,
                                           void **out) override {
    if (!out)
      return E_POINTER;
    *out = nullptr;
    if (outer)
      return CLASS_E_NOAGGREGATION;
    auto *service = new (std::nothrow) Service;
    if (!service)
      return E_OUTOFMEMORY;
    auto hr = service->QueryInterface(id, out);
    service->Release();
    return hr;
  }
  HRESULT STDMETHODCALLTYPE LockServer(BOOL lock) override {
    if (lock)
      ++live;
    else
      --live;
    return S_OK;
  }
};
} // namespace

BOOL WINAPI DllMain(HINSTANCE instance, DWORD reason, LPVOID) {
  if (reason == DLL_PROCESS_ATTACH)
    module = instance;
  return TRUE;
}
extern "C" HRESULT WINAPI DllGetClassObject(REFCLSID cls, REFIID iid,
                                            void **out) {
  if (!out)
    return E_POINTER;
  *out = nullptr;
  if (cls != serviceId)
    return CLASS_E_CLASSNOTAVAILABLE;
  auto *factory = new (std::nothrow) Factory;
  if (!factory)
    return E_OUTOFMEMORY;
  auto hr = factory->QueryInterface(iid, out);
  factory->Release();
  return hr;
}
extern "C" HRESULT WINAPI DllCanUnloadNow() {
  return live == 0 ? S_OK : S_FALSE;
}

namespace {
HRESULT registration(bool install) {
  Ptr<ITfCategoryMgr> cat;
  Ptr<ITfInputProcessorProfileMgr> profiles;
  HRESULT hr = CoCreateInstance(CLSID_TF_CategoryMgr, nullptr,
                                CLSCTX_INPROC_SERVER, IID_PPV_ARGS(&cat.p));
  if (FAILED(hr))
    return hr;
  hr = CoCreateInstance(CLSID_TF_InputProcessorProfiles, nullptr,
                        CLSCTX_INPROC_SERVER, IID_PPV_ARGS(&profiles.p));
  if (FAILED(hr))
    return hr;
  if (!install) {
    hr = profiles->UnregisterProfile(serviceId, uzbekLatin, profileId, 0);
    if (FAILED(hr))
      return hr;
    for (auto c : categories)
      cat->UnregisterCategory(serviceId, *c, serviceId);
    const auto status = RegDeleteTreeW(HKEY_LOCAL_MACHINE, registryKey);
    return status == ERROR_FILE_NOT_FOUND ? S_OK : HRESULT_FROM_WIN32(status);
  }
  wchar_t path[MAX_PATH]{};
  DWORD length = GetModuleFileNameW(module, path, MAX_PATH);
  if (!length || length >= MAX_PATH)
    return HRESULT_FROM_WIN32(ERROR_BAD_PATHNAME);
  HKEY key = nullptr;
  DWORD disposition = 0;
  auto err = RegCreateKeyExW(HKEY_LOCAL_MACHINE, registryKey, 0, nullptr, 0,
                             KEY_WRITE, nullptr, &key, &disposition);
  if (err != ERROR_SUCCESS)
    return HRESULT_FROM_WIN32(err);
  if (disposition != REG_CREATED_NEW_KEY) {
    RegCloseKey(key);
    return HRESULT_FROM_WIN32(ERROR_ALREADY_EXISTS);
  }
  err = RegSetKeyValueW(key, nullptr, nullptr, REG_SZ, title, sizeof title);
  if (!err)
    err = RegSetKeyValueW(key, L"InprocServer32", nullptr, REG_SZ, path,
                          (length + 1) * sizeof(wchar_t));
  if (!err)
    err = RegSetKeyValueW(key, L"InprocServer32", L"ThreadingModel", REG_SZ,
                          L"Apartment", sizeof L"Apartment");
  RegCloseKey(key);
  hr = HRESULT_FROM_WIN32(err);
  size_t registered = 0;
  if (SUCCEEDED(hr)) {
    for (auto c : categories) {
      hr = cat->RegisterCategory(serviceId, *c, serviceId);
      if (FAILED(hr))
        break;
      ++registered;
    }
  }
  if (SUCCEEDED(hr)) {
    hr = profiles->RegisterProfile(serviceId, uzbekLatin, profileId, title,
                                   static_cast<ULONG>(std::size(title) - 1),
                                   path, length, 0, nullptr, 0, TRUE, 0);
  }
  if (FAILED(hr)) {
    while (registered)
      cat->UnregisterCategory(serviceId, *categories[--registered], serviceId);
    RegDeleteTreeW(HKEY_LOCAL_MACHINE, registryKey);
  }
  return hr;
}
HRESULT configure(bool install) {
  HRESULT hr = CoInitializeEx(nullptr, COINIT_APARTMENTTHREADED);
  if (FAILED(hr) && hr != RPC_E_CHANGED_MODE)
    return hr;
  auto result = registration(install);
  if (SUCCEEDED(hr))
    CoUninitialize();
  return result;
}
} // namespace
extern "C" HRESULT WINAPI DllRegisterServer() { return configure(true); }
extern "C" HRESULT WINAPI DllUnregisterServer() { return configure(false); }
