# Stub do build-ma.py tạo — mã thật đã biên dịch trong _slf_facebook.cp311-win_amd64.pyd (Nuitka, CPython 3.11 x64).
# Giữ file này để `import facebook` và `python facebook.py` vẫn chạy như trước.
import sys
try:
    from . import _slf_facebook as _m
except ImportError as _e:
    if __name__ != "__main__":
        raise
    sys.exit(f"Không nạp được mã đã biên dịch facebook (cần CPython 3.11 64-bit): {_e}")
if __name__ == "__main__":
    sys.exit("Module facebook chỉ dùng để import.")
else:
    sys.modules[__name__] = _m
