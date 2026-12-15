"""Offline smoke test with synthetic serial records and stubbed scipy export. Run from the repo root: python tests/test_host_loggers.py. No hardware measurements are made."""
from pathlib import Path
from types import ModuleType, SimpleNamespace
import tempfile, os, runpy, sys, unittest.mock as mock, csv
root=Path(__file__).resolve().parents[1] / 'software'
class SerialStub:
 def __init__(self,port,baudrate,timeout):
  assert port=='COM_TEST' and baudrate==115200
  self.reads=0;self.is_open=True
 @property
 def in_waiting(self):
  if self.reads: raise KeyboardInterrupt
  return 1
 def readline(self):
  self.reads+=1;return self.msg
 def close(self): self.is_open=False
serial=ModuleType('serial');serial.Serial=SerialStub;serial.SerialException=type('SerialException',(Exception,),{})
tools=ModuleType('serial.tools');ports=ModuleType('serial.tools.list_ports');ports.comports=lambda:[SimpleNamespace(description='Arduino',device='COM_TEST')]
tools.list_ports=ports;serial.tools=tools
scipy=ModuleType('scipy'); scipyio=ModuleType('scipy.io')
mat_calls=[]
def savemat(f,d):mat_calls.append((f,d))
scipyio.savemat=savemat;scipy.io=scipyio
with tempfile.TemporaryDirectory() as d, mock.patch.dict(sys.modules,{'serial':serial,'serial.tools':tools,'serial.tools.list_ports':ports,'scipy':scipy,'scipy.io':scipyio}),mock.patch('time.sleep',lambda *a:None):
 old=os.getcwd();os.chdir(d)
 try:
  SerialStub.msg=b'42,21.5,55.0\n'
  with mock.patch('builtins.input',return_value='COM_TEST'):
   runpy.run_path(str(root/'logger.py'),run_name='__main__')
  assert 'Moisture: 42% | Temp: 21.5 | Humidity: 55.0%' in Path('trees_log.txt').read_text()
  SerialStub.msg=b'DATA|958|100\n'
  runpy.run_path(str(root/'LTR390_Monitor.py'),run_name='__main__')
  f=next(Path(d).glob('ltr390_log_*.csv'))
  records=list(csv.DictReader(f.open()))
  assert len(records)==1 and float(records[0]['UV Index'])==10.0 and float(records[0]['Illuminance (Lux)'])==20.0
  assert len(mat_calls)==1 and mat_calls[0][1]['illuminance_lux']==[20.0]
  print('PASS: mock 115200-baud moisture and LTR390 logging, CSV outputs, MATLAB export handoff')
 finally:os.chdir(old)
