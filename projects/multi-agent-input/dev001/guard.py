"""DEV001 v0.1.0-alpha.1: in-process dry-run lease guard, no input injection."""
import threading
from concurrent.futures import ThreadPoolExecutor
class Guard:
    def __init__(self):
        self.lock=threading.RLock()
        self.armed=False
        self.stopped=False
        self.leases={}
    def arm(self):
        with self.lock:
            if self.stopped: raise RuntimeError("reset required")
            self.armed=True
    def claim(self,worker,window):
        with self.lock:
            if not self.armed or self.stopped or not window or window in self.leases or worker in self.leases.values(): return False
            self.leases[window]=worker
            return True
    def allow(self,worker,window):
        with self.lock:
            return self.armed and not self.stopped and self.leases.get(window)==worker
    def human_priority(self,window):
        with self.lock: self.leases.pop(window,None)
    def stop(self):
        with self.lock:
            self.armed=False
            self.stopped=True
            self.leases.clear()
def test():
    g=Guard()
    assert not g.claim("a",1)
    g.arm()
    assert g.claim("a",1) and not g.claim("b",1) and not g.allow("a",2)
    g.human_priority(1)
    assert not g.allow("a",1)
    for n in (2,4,8):
        h=Guard(); h.arm()
        with ThreadPoolExecutor(max_workers=n) as pool:
            assert all(pool.map(lambda i:h.claim(str(i),i+1),range(n)))
            assert all(pool.map(lambda i:h.allow(str(i),i+1),range(n)))
        h.stop()
        assert not any(h.allow(str(i),i+1) for i in range(n))
        assert not h.claim("new",999)
        print(f"PASS dry-run {n} workers; stop revokes leases")
    print("PASS human preemption, unarmed denial, duplicate window denial, cross-window denial")
if __name__=="__main__": test()
