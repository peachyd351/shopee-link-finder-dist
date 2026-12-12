# Stub do build-ma.py tạo — mã thật đã biên dịch trong _slf_server.cp311-win_amd64.pyd (Nuitka, CPython 3.11 x64).
# Giữ file này để `import server` và `python server.py` vẫn chạy như trước.
import sys
import os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
try:
    import _slf_server as _m
except ImportError as _e:
    if __name__ != "__main__":
        raise
    sys.exit(f"Không nạp được mã đã biên dịch server (cần CPython 3.11 64-bit): {_e}")
if __name__ == "__main__":
    _m.main()
else:
    sys.modules[__name__] = _m
