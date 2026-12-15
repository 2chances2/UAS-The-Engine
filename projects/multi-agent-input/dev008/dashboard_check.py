"""Exercise actual DEV005 Tk dashboard hidden, against a fresh private database."""
import pathlib,sys,tempfile,json,tkinter as tk
ROOT=pathlib.Path(__file__).resolve().parent
sys.path.insert(0,str(ROOT.parent/"DEV005"))
import master
original=tk.Tk
result={}
with tempfile.TemporaryDirectory(dir=ROOT) as t:
    master.ROOT=pathlib.Path(t)
    class HiddenTk(original):
        def __init__(self,*a,**k):
            super().__init__(*a,**k); self.withdraw()
        def mainloop(self,*a,**k):
            self.update_idletasks()
            children=self.winfo_children()
            buttons={x.cget("text"):x for x in children if isinstance(x,tk.Button)}
            assert set(buttons)=={"STOP","Pause","Resume"}
            assert not self.winfo_viewable()
            buttons["Pause"].invoke()
            c=master.connect(master.ROOT/"master.sqlite3")
            assert master.status(c)["mode"]=="paused"
            buttons["STOP"].invoke()
            assert master.status(c)["mode"]=="stopped"
            c.close()
            result.update({"tk":tk.TkVersion,"title":self.title(),"hidden":True,"pause":"pass","stop":"pass","resume":"present_not_invoked","actual_dashboard":True})
            # Exercise original close callback to close DB cleanly.
            self.tk.call(self.protocol("WM_DELETE_WINDOW"))
    tk.Tk=HiddenTk
    try: master.dashboard()
    finally: tk.Tk=original
(ROOT/"dashboard-receipt.json").write_text(json.dumps(result,indent=2),encoding="utf-8")
print(json.dumps(result))
